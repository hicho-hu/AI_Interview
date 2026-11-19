"""Durable local delivery and cloud-owned optimistic ingestion."""

import hashlib
import hmac
import json
from datetime import timedelta

from app.core.errors import BusinessError, require
from app.core.security import new_id, utcnow
from app.db import question_sync_repository as repo
from app.modules.question_language import is_chinese_question
from app.providers.question_sync import endpoint_url, send_batch
from app.schemas.question_sync import SyncBatch, digest, entity_key

MAX_BATCH_BYTES = 2_000_000


def authenticate(settings, client_id, authorization):
    expected = settings.question_sync_receive_keys.get(client_id, "")
    supplied = authorization[7:] if authorization.startswith("Bearer ") else ""
    require(
        len(expected) >= 32 and hmac.compare_digest(expected.encode(), supplied.encode()),
        "SYNC_UNAUTHORIZED",
        "题库同步凭证无效",
        401,
    )


def fingerprint(db, record, row):
    current = repo.current_record(db, record, row)
    projections = (
        {key: row[key] for key in ("position_codes_json", "job_families_json", "company_labels_json")}
        if record["kind"] == "QUESTION"
        else {}
    )
    return digest({"record": current, "projections": projections})


class QuestionSyncReceiver:
    def __init__(self, db, settings, client_id):
        self.db, self.settings, self.client_id = db, settings, client_id

    def status(self):
        return repo.receiver_summary(self.db, self.client_id)

    def receive(self, batch):
        payload = batch.model_dump()
        request_hash = digest(payload)
        existing = repo.find(
            self.db, "question_sync_receipts", client_id=self.client_id, batch_id=batch.batch_id
        )
        if existing:
            require(
                existing["request_hash"] == request_hash,
                "SYNC_BATCH_CONFLICT",
                "同一批次号不能用于不同内容",
                409,
            )
            return existing["response_json"]
        receipt = repo.insert(
            self.db,
            "question_sync_receipts",
            client_id=self.client_id,
            batch_id=batch.batch_id,
            request_hash=request_hash,
            response_json={},
        )
        results = []
        for record in payload["records"]:
            status = self.apply(record)
            results.append(
                {"entity_key": entity_key(record), "payload_hash": digest(record), "status": status}
            )
        result = {"batch_id": batch.batch_id, "request_hash": request_hash, "results": results}
        repo.update(self.db, "question_sync_receipts", receipt["id"], response_json=result)
        return result

    def apply(self, record):
        key, data = entity_key(record), record["data"]
        if not repo.dependencies(self.db, record):
            return "CONFLICT"
        existing = repo.locate(self.db, record)
        managed = repo.find(self.db, "question_sync_entities", lock=True, entity_key=key)
        if existing:
            if not managed:
                return "PRESERVED"
            if (
                managed["client_id"] != self.client_id
                or fingerprint(self.db, record, existing) != managed["remote_hash"]
            ):
                return "CONFLICT"
        elif managed:
            # A cloud-side physical deletion is also a manual decision; never resurrect it.
            return "CONFLICT"
        if record["kind"] == "QUESTION":
            from app.modules.question_bank import ALLOWED_LICENSES

            source = repo.source(self.db, data["source_url_hash"])
            if (
                not data["commercial_allowed"]
                or not source["commercial_allowed"]
                or source["permission_status"] not in {"AUTHORIZED", "OPEN_LICENSE"}
                or (
                    source["permission_status"] == "OPEN_LICENSE"
                    and source["license_type"] not in ALLOWED_LICENSES
                )
            ):
                return "CONFLICT"
            data = dict(data)
            if not is_chinese_question(data["question_text"]) or data["language"].lower().startswith("en"):
                data["status"] = "RESTRICTED"
            if (
                not existing
                and not self.settings.question_sync_auto_approve
                and data["review_status"] == "APPROVED"
            ):
                data["review_status"] = "PENDING"
            elif existing and not self.settings.question_sync_auto_approve:
                data["review_status"] = existing["review_status"]
            record = {"kind": "QUESTION", "data": data}
        row = repo.apply_record(self.db, record, existing)
        baseline = fingerprint(self.db, record, row)
        if managed:
            repo.update(self.db, "question_sync_entities", managed["id"], remote_hash=baseline)
        else:
            repo.insert(
                self.db,
                "question_sync_entities",
                entity_key=key,
                client_id=self.client_id,
                remote_hash=baseline,
            )
        return "APPLIED"


class QuestionSyncSender:
    def __init__(self, runtime):
        self.rt, self.settings = runtime, runtime.settings

    def configure(self):
        settings = self.settings
        require(
            len(settings.question_sync_token) >= 32,
            "SYNC_NOT_CONFIGURED",
            "请配置独立同步凭证（至少32字符）",
            422,
        )
        endpoint = endpoint_url(settings.question_sync_url, settings.environment)
        key = hashlib.sha256((endpoint + "|" + settings.question_sync_client_id).encode()).hexdigest()
        with self.rt.db.session() as db:
            target = repo.find(db, "question_sync_targets", destination_hash=key)
            if not target:
                target = repo.insert(
                    db,
                    "question_sync_targets",
                    endpoint_url=endpoint,
                    destination_hash=key,
                    client_id=settings.question_sync_client_id,
                    enabled=True,
                    status="IDLE",
                    summary_json={},
                    next_attempt_at=utcnow(),
                )
        return dict(target)

    def status(self):
        if not self.settings.question_sync_url or not self.settings.question_sync_token:
            return {"enabled": False, "status": "NOT_CONFIGURED"}
        target = self.configure()
        with self.rt.db.session() as db:
            current = repo.snapshots(db)
            states = repo.states(db, target["id"])
            pending = sum(states.get(entity_key(r), {}).get("payload_hash") != digest(r) for r in current)
            return {
                "enabled": self.settings.question_sync_enabled,
                "endpoint": target["endpoint_url"],
                "status": target["status"],
                "last_error": target["last_error"],
                "next_attempt_at": target["next_attempt_at"],
                "catalog_entities": len(current),
                "catalog_questions": sum(r["kind"] == "QUESTION" for r in current),
                "confirmed_questions": sum(
                    key.startswith("QUESTION:") and row["status"] != "CONFLICT" for key, row in states.items()
                ),
                "pending_entities": pending,
                "confirmed_entities": sum(r["status"] != "CONFLICT" for r in states.values()),
                "conflict_entities": sum(r["status"] == "CONFLICT" for r in states.values()),
                "last_batch": target["summary_json"],
            }

    def run_once(self, force=False):
        if not self.settings.question_sync_enabled:
            return {"status": "DISABLED"}
        target = self.configure()
        now, token = utcnow(), new_id()
        with self.rt.db.session() as db:
            current = repo.locked_target(db, target["id"])
            if not current or (current["lease_until"] and current["lease_until"] > now):
                return {"status": "ALREADY_RUNNING"}
            if not current["enabled"]:
                return {"status": "DISABLED"}
            if not force and current["next_attempt_at"] and current["next_attempt_at"] > now:
                return {"status": "NOT_DUE"}
            batch = repo.pending_batch(db, target["id"])
            if not batch:
                states = repo.states(db, target["id"])
                records = []
                for record in repo.snapshots(db):
                    if states.get(entity_key(record), {}).get("payload_hash") != digest(record):
                        if (
                            records
                            and len(json.dumps([*records, record], ensure_ascii=False).encode())
                            > MAX_BATCH_BYTES - 1000
                        ):
                            break
                        records.append(record)
                        if len(records) >= self.settings.question_sync_batch_size:
                            break
                if not records:
                    repo.update(
                        db,
                        "question_sync_targets",
                        target["id"],
                        status="IDLE",
                        last_error=None,
                        next_attempt_at=now + timedelta(seconds=self.settings.question_sync_interval_seconds),
                    )
                    return {"status": "UP_TO_DATE"}
                payload = SyncBatch(batch_id=new_id(), records=records).model_dump()
                batch = repo.insert(
                    db,
                    "question_sync_batches",
                    id=payload["batch_id"],
                    target_id=target["id"],
                    payload_json=payload,
                    request_hash=digest(payload),
                    status="PENDING",
                    retry_count=0,
                )
            repo.update(
                db,
                "question_sync_targets",
                target["id"],
                status="SENDING",
                lease_token=token,
                lease_until=now + timedelta(minutes=2),
            )
        try:
            receipt = send_batch(self.settings, target["endpoint_url"], batch["payload_json"])
            require(
                receipt["batch_id"] == batch["id"] and receipt["request_hash"] == batch["request_hash"],
                "SYNC_RECEIPT_MISMATCH",
                "回执批次或内容校验不一致",
                503,
            )
            expected = {entity_key(r): digest(r) for r in batch["payload_json"]["records"]}
            received = {r["entity_key"]: r["payload_hash"] for r in receipt["results"]}
            require(
                expected == received and len(receipt["results"]) == len(expected),
                "SYNC_RECEIPT_MISMATCH",
                "回执实体确认不完整",
                503,
            )
        except Exception as exc:
            code = exc.code if isinstance(exc, BusinessError) else "SYNC_TRANSPORT_FAILED"
            with self.rt.db.session() as db:
                current = repo.locked_target(db, target["id"])
                if current and current["lease_token"] == token:
                    retries = batch["retry_count"] + 1
                    repo.update(db, "question_sync_batches", batch["id"], retry_count=retries)
                    repo.update(
                        db,
                        "question_sync_targets",
                        target["id"],
                        status="RETRYING",
                        last_error=code,
                        lease_token=None,
                        lease_until=None,
                        next_attempt_at=utcnow() + timedelta(seconds=min(3600, 30 * 2 ** min(retries, 7))),
                    )
            return {"status": "RETRYING", "batch_id": batch["id"], "error_code": code}
        with self.rt.db.session() as db:
            current = repo.locked_target(db, target["id"])
            if not current or current["lease_token"] != token:
                return {"status": "LEASE_LOST"}
            for result in receipt["results"]:
                old = repo.find(
                    db, "question_sync_states", target_id=target["id"], entity_key=result["entity_key"]
                )
                if old:
                    repo.update(
                        db,
                        "question_sync_states",
                        old["id"],
                        payload_hash=result["payload_hash"],
                        status=result["status"],
                    )
                else:
                    repo.insert(db, "question_sync_states", target_id=target["id"], **result)
            repo.update(db, "question_sync_batches", batch["id"], status="ACKED", receipt_json=receipt)
            summary = {
                "batch_id": batch["id"],
                "entities": len(receipt["results"]),
                **{
                    status.lower(): sum(r["status"] == status for r in receipt["results"])
                    for status in ("APPLIED", "PRESERVED", "CONFLICT")
                },
            }
            repo.update(
                db,
                "question_sync_targets",
                target["id"],
                status="IDLE",
                lease_token=None,
                lease_until=None,
                last_error=None,
                summary_json=summary,
                next_attempt_at=utcnow() + timedelta(seconds=1),
            )
        return {"status": "ACKED", **summary}
