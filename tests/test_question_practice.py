from concurrent.futures import ThreadPoolExecutor
from datetime import timedelta

from sqlalchemy import func, select

from app.core.errors import BusinessError
from app.core.security import utcnow
from app.db import question_bank_repository as catalog
from app.db import question_practice_repository as repo
from app.db.models import Interview, Turn
from app.modules.membership.service import MembershipService
from app.modules.question_bank import QuestionBankService
from app.modules.question_practice.entitlements import PracticeEntitlements
from app.modules.question_practice.service import QuestionPracticeService
from app.providers.ai import MockProvider
from app.schemas.question_practice import DIMENSIONS, PracticeStart
from tests.conftest import data, interview, login
from tests.test_admin import admin_login
from tests.test_media_identity import SpeechFixture, upload, wav_bytes
from tests.test_question_bank import source_payload


def seed(client, count=5):
    rt = client.app.state.runtime
    with rt.db.session() as db:
        service = QuestionBankService(db)
        source = service.add_source(
            source_payload(include_json={"company_labels": ["阿里"], "position_codes": ["PYTHON_BACKEND"]})
        )
        service._github_license = lambda _: "MIT"
        service._github_records = lambda _: (
            [
                {
                    "path": "questions.md",
                    "url": "https://github.com/example/questions.md",
                    "text": "\n".join(
                        f"### Q{i}: Redis 缓存治理第{i}个场景，如何控制风险与验证结果？" for i in range(count)
                    ),
                }
            ],
            {},
        )
        assert service.crawl_source(source, "MANUAL")["created_count"] == count
        db.execute(service.items.update().values(review_status="APPROVED"))
        questions = service.list_items()
        questions.sort(key=lambda question: (question["created_at"], question["id"]))
        company = db.scalar(
            select(repo.table("interview_companies").c.id).where(
                repo.table("interview_companies").c.code == "ALIBABA"
            )
        )
    return company, questions


def start(client, headers, company, question, key):
    return client.post(
        "/api/v1/question-practice/sessions",
        headers={**headers, "Idempotency-Key": key},
        json={"company_id": company, "question_id": question["id"], "position_code": "PYTHON_BACKEND"},
    )


def quota(client, headers):
    return data(client.get("/api/v1/question-practice/entitlements", headers=headers))


def test_nonvip_three_distinct_questions_once_and_completed_interview_reward_is_idempotent(client):
    headers, uid = login(client)
    company, questions = seed(client)
    for i in range(3):
        data(start(client, headers, company, questions[i], f"start-{i}"))
    first = data(start(client, headers, company, questions[0], "start-again"))
    assert first["question_id"] == questions[0]["id"]
    denied = start(client, headers, company, questions[3], "no-more")
    assert denied.status_code == 403 and denied.json()["code"] == "QUESTION_VIP_REQUIRED"
    assert quota(client, headers)["unlocked_count"] == 3
    row = interview(client, headers)
    rt = client.app.state.runtime
    with rt.db.session() as db:
        record = db.get(Interview, row["id"])
        turn = db.scalar(select(Turn).where(Turn.interview_id == record.id).limit(1))
        turn.transcript_encrypted = rt.security.encrypt("有效回答")
        turn.status = "COMPLETED"
        db.flush()
        entitlements = PracticeEntitlements(rt, db, uid)
        entitlements.reward_interview(record)
        assert entitlements.view()["reward_unlocks"] == 0
        record.status = "COMPLETED"
        for _ in range(2):
            entitlements.reward_interview(record)
    assert quota(client, headers)["reward_unlocks"] == 1
    data(start(client, headers, company, questions[3], "reward-unlock"))
    assert quota(client, headers)["remaining_unlocks"] == 0


class ScoringProvider(MockProvider):
    def invoke(self, operation, payload, schema):
        result = super().invoke(operation, payload, schema)
        if operation == "practice_report":
            result["data"] = {
                "dimensions": [
                    {
                        "name": name,
                        "score": 80,
                        "feedback": "说明了缓存方案与验证过程",
                        "evidence": [payload["turns"][0]["answer"][:12]],
                    }
                    for name in DIMENSIONS
                ],
                "strengths": ["有具体技术方案"],
                "weaknesses": ["需补充边界条件"],
                "suggestions": ["补充失败降级与验证指标"],
                "reference_approach": "原理、方案、权衡、验证",
            }
        return result


def test_three_round_practice_persists_owner_history_report_and_evidence(client):
    headers, uid = login(client)
    other, _ = login(client, "other")
    company, questions = seed(client, 1)
    rt = client.app.state.runtime
    rt.provider = ScoringProvider()
    session = data(start(client, headers, company, questions[0], "start"))
    sid = session["id"]
    assert client.get(f"/api/v1/question-practice/sessions/{sid}", headers=other).status_code == 404
    answer = "我会先使用Redis缓存热点查询，并通过压测验证命中率、延迟和失败降级的效果。"
    for number in range(1, 4):
        response = client.post(
            f"/api/v1/question-practice/sessions/{sid}/answers",
            headers={**headers, "Idempotency-Key": f"answer-{number}"},
            json={"round_no": number, "text": answer},
        )
        session = data(response)
        if number < 3:
            assert len(session["rounds"]) == number + 1 and session["report"] is None
            assert session["rounds"][-1]["answer_evidence"] in answer
    queued = session
    assert queued["status"] == "FINISHING" and queued["report_task"]
    session = data(client.get(f"/api/v1/question-practice/sessions/{sid}", headers=headers))
    assert session["status"] == "COMPLETED" and len(session["rounds"]) == 3
    assert session["report"]["overall_score"] == 80
    assert len(session["report"]["dimensions"]) == 6
    retry = data(
        client.post(
            f"/api/v1/question-practice/sessions/{sid}/answers",
            headers={**headers, "Idempotency-Key": "answer-3"},
            json={"round_no": 3, "text": answer},
        )
    )
    assert retry["report_task"]["id"] == queued["report_task"]["id"]
    assert (
        client.post(
            f"/api/v1/question-practice/sessions/{sid}/answers",
            headers={**headers, "Idempotency-Key": "fourth"},
            json={"round_no": 3, "text": answer},
        ).status_code
        == 409
    )
    history = data(client.get("/api/v1/question-practice/sessions", headers=headers))
    assert history["total"] == 1 and history["items"][0]["report"] == session["report"]
    with rt.db.session() as db:
        stored = repo.owned_session(db, sid, uid)
        assert answer not in stored["content_encrypted"]


def test_admin_rules_are_enforced_and_existing_session_keeps_round_snapshot(client):
    headers, uid = login(client)
    admin, _ = admin_login(client)
    company, questions = seed(client, 2)
    old = data(start(client, headers, company, questions[0], "old"))
    rules = {
        "free_question_limit": 1,
        "interview_reward": 2,
        "max_rounds": 1,
        "voice_enabled": False,
        "reason": "调整真题权益及轮次规则",
    }
    assert (
        client.put(
            "/api/v1/admin/question-bank/practice-rules",
            headers={**headers, "Idempotency-Key": "forbidden"},
            json=rules,
        ).status_code
        == 401
    )
    result = data(client.put("/api/v1/admin/question-bank/practice-rules", headers=admin, json=rules))
    assert result["version"] == 2
    assert (
        data(client.get(f"/api/v1/question-practice/sessions/{old['id']}", headers=headers))["max_rounds"]
        == 3
    )
    assert start(client, headers, company, questions[1], "denied").status_code == 403
    grant = data(
        client.post(
            f"/api/v1/admin/users/{uid}/entitlements",
            headers=admin,
            json={"mode": "VIP", "quantity": 30, "reason": "发放VIP会员体验权益"},
        )
    )
    assert grant["membership"]["level"] == "VIP"
    assert quota(client, headers)["unlimited"]
    new = data(start(client, headers, company, questions[1], "vip"))
    assert new["max_rounds"] == 1 and not new["voice_enabled"]
    assert quota(client, headers)["unlocked_count"] == 1
    finished = data(
        client.post(
            f"/api/v1/question-practice/sessions/{new['id']}/answers",
            headers={**headers, "Idempotency-Key": "once"},
            json={"round_no": 1, "text": "先明确缓存一致性要求，再设计失效和回源策略。"},
        )
    )
    assert finished["status"] == "FINISHING"
    assert data(client.get(f"/api/v1/question-practice/sessions/{new['id']}", headers=headers))["status"] == "COMPLETED"


def test_vip_order_snapshot_repeat_payment_refund_and_expiry(client):
    headers, uid = login(client)
    admin, _ = admin_login(client)
    product = data(
        client.post(
            "/api/v1/admin/products",
            headers=admin,
            json={
                "code": "VIP_MONTH",
                "name": "VIP月卡",
                "kind": "MONTH",
                "amount_minor": 9900,
                "original_minor": 9900,
                "interview_credits": {"TEXT": 0, "VOICE": 0, "VIDEO": 0},
                "vip_days": 30,
                "validity_days": 30,
                "reason": "发布VIP月卡权益商品",
            },
        )
    )
    data(
        client.post(
            f"/api/v1/admin/products/{product['id']}/publish",
            headers=admin,
            json={"reason": "发布VIP月卡权益商品"},
        )
    )
    order = data(
        client.post(
            "/api/v1/billing/orders",
            headers={**headers, "Idempotency-Key": "order"},
            json={"product_code": "VIP_MONTH"},
        )
    )
    assert order["credits"] == 0 and order["vip_days"] == 30
    for key in ("pay", "pay-again"):
        data(
            client.post(
                f"/api/v1/billing/orders/{order['id']}/dev-pay", headers={**headers, "Idempotency-Key": key}
            )
        )
    rt = client.app.state.runtime
    with rt.db.session() as db:
        grants = repo.table("membership_grants")
        assert db.scalar(select(func.count()).select_from(grants).where(grants.c.user_id == uid)) == 1
        MembershipService(rt, db, uid).grant(5, "additional-admin")
    data(
        client.post(
            f"/api/v1/billing/orders/{order['id']}/refund", headers={**headers, "Idempotency-Key": "refund"}
        )
    )
    assert quota(client, headers)["membership"]["level"] == "VIP"
    with rt.db.session() as db:
        db.execute(
            grants.update()
            .where(grants.c.source_key == "additional-admin")
            .values(created_at=utcnow() - timedelta(days=10))
        )
    assert not quota(client, headers)["membership"]["active"]


def test_concurrent_question_unlocks_cannot_overspend(client):
    _, uid = login(client)
    company, questions = seed(client, 5)
    rt = client.app.state.runtime

    def create(index):
        try:
            with rt.db.session() as db:
                return QuestionPracticeService(rt, db, uid).start(
                    PracticeStart(
                        question_id=questions[index]["id"], company_id=company, position_code="PYTHON_BACKEND"
                    ),
                    f"parallel-{index}",
                )
        except BusinessError as exc:
            return exc.code

    with ThreadPoolExecutor(max_workers=5) as pool:
        results = list(pool.map(create, range(5)))
    assert sum(isinstance(result, dict) for result in results) == 3
    assert results.count("QUESTION_VIP_REQUIRED") == 2


def test_practice_audio_upload_asr_and_cross_session_ownership(client):
    headers, _ = login(client)
    other, _ = login(client, "other")
    company, questions = seed(client, 2)
    session = data(start(client, headers, company, questions[0], "voice"))
    second = data(start(client, headers, company, questions[1], "second"))
    client.app.state.runtime.provider = SpeechFixture()
    ticket = upload(
        client,
        headers,
        wav_bytes(),
        {
            "filename": "answer.wav",
            "content_type": "audio/wav",
            "media_type": "PRACTICE_AUDIO",
            "practice_session_id": session["id"],
            "duration_ms": 1000,
        },
    )
    body = {"asset_id": ticket["asset_id"], "round_no": 1}
    url = f"/api/v1/question-practice/sessions/{session['id']}/transcriptions"
    assert client.post(url, headers={**other, "Idempotency-Key": "other"}, json=body).status_code == 404
    assert (
        client.post(
            f"/api/v1/question-practice/sessions/{second['id']}/transcriptions",
            headers={**headers, "Idempotency-Key": "wrong-session"},
            json=body,
        ).status_code
        == 409
    )
    transcript = data(client.post(url, headers={**headers, "Idempotency-Key": "asr"}, json=body))
    assert transcript["text"]
    result = data(
        client.post(
            f"/api/v1/question-practice/sessions/{session['id']}/answers",
            headers={**headers, "Idempotency-Key": "answer-voice"},
            json={**body, "mode": "VOICE", "text": transcript["text"]},
        )
    )
    assert result["rounds"][0]["mode"] == "VOICE" and result["rounds"][0]["answer"] == transcript["text"]


def test_invalid_ai_evidence_preserves_answer_and_allows_report_retry(client):
    from tests.test_billing_tasks import exhaust
    class BadEvidence(ScoringProvider):
        def invoke(self, operation, payload, schema):
            result = super().invoke(operation, payload, schema)
            if operation == "practice_report":
                result["data"]["dimensions"][0]["evidence"] = ["用户根本没有说过的话"]
            return result

    headers, _ = login(client)
    admin, _ = admin_login(client)
    data(
        client.put(
            "/api/v1/admin/question-bank/practice-rules",
            headers=admin,
            json={"max_rounds": 1, "reason": "测试单轮报告证据校验"},
        )
    )
    company, questions = seed(client, 1)
    session = data(start(client, headers, company, questions[0], "start"))
    client.app.state.runtime.provider = BadEvidence()
    response = client.post(
        f"/api/v1/question-practice/sessions/{session['id']}/answers",
        headers={**headers, "Idempotency-Key": "bad"},
        json={"round_no": 1, "text": "先明确一致性要求，再设计缓存失效策略。"},
    )
    queued = data(response)
    assert queued["status"] == "FINISHING"
    exhaust(client.app.state.runtime, queued["report_task"]["id"])
    stored = data(client.get(f"/api/v1/question-practice/sessions/{session['id']}", headers=headers))
    assert stored["report"] is None and stored["rounds"][0]["answer"] == "先明确一致性要求，再设计缓存失效策略。"
    assert stored["status"] == "REPORT_FAILED" and stored["report_task"]["error_code"] == "AI_OUTPUT_INVALID"
    client.app.state.runtime.provider = ScoringProvider()
    data(client.post(f"/api/v1/question-practice/sessions/{session['id']}/report/retry", headers={**headers, "Idempotency-Key": "retry-report"}))
    assert data(client.get(f"/api/v1/question-practice/sessions/{session['id']}", headers=headers))["status"] == "COMPLETED"


def test_position_required_and_nonvip_responses_mask_other_companies_and_later_questions(client):
    headers, uid = login(client)
    company, questions = seed(client, 5)
    rt = client.app.state.runtime
    with rt.db.session() as db:
        tencent = catalog.get_company(db, "TENCENT")
        catalog.bind_question(db, questions[0]["id"], [tencent], "https://example.com/report")
    path = f"/api/v1/question-practice/companies/{company}/questions"
    assert client.get(path, headers=headers).status_code == 422
    listed = data(client.get(path + "?position_code=PYTHON_BACKEND&page_size=2&page=2", headers=headers))
    assert listed["trial_company_id"] == company
    assert listed["items"][0]["question_text"] == questions[2]["question_text"]
    assert not listed["items"][0]["masked"] and listed["items"][1]["masked"]
    assert questions[3]["question_text"] not in str(listed)
    for alias in ("question-practice", "question-bank"):
        masked = data(
            client.get(
                f"/api/v1/{alias}/companies/{tencent['id']}/questions?position_code=PYTHON_BACKEND",
                headers=headers,
            )
        )
        assert all(item["masked"] and item["source_url"] is None for item in masked["items"])
        assert questions[0]["question_text"] not in str(masked)
    assert start(client, headers, tencent["id"], questions[0], "blocked-direct").status_code == 403
    with rt.db.session() as db:
        MembershipService(rt, db, uid).grant(30, "test-mask-vip")
    visible = data(
        client.get(
            f"/api/v1/question-practice/companies/{tencent['id']}/questions?position_code=PYTHON_BACKEND",
            headers=headers,
        )
    )
    assert (
        not visible["items"][0]["masked"]
        and visible["items"][0]["question_text"] == questions[0]["question_text"]
    )
    mismatched = client.post(
        "/api/v1/question-practice/sessions",
        headers={**headers, "Idempotency-Key": "wrong-position"},
        json={"company_id": company, "question_id": questions[0]["id"], "position_code": "FRONTEND"},
    )
    assert mismatched.status_code == 404


def test_again_creates_fresh_three_round_session_and_preserves_previous_report(client):
    headers, _ = login(client)
    company, questions = seed(client, 1)
    first = data(start(client, headers, company, questions[0], "first"))
    data(
        client.post(
            f"/api/v1/question-practice/sessions/{first['id']}/answers",
            headers={**headers, "Idempotency-Key": "answer"},
            json={"round_no": 1, "text": "我会先分析缓存一致性要求，再设计回源与失败补偿机制。"},
        )
    )
    completed = data(
        client.post(
            f"/api/v1/question-practice/sessions/{first['id']}/finish",
            headers={**headers, "Idempotency-Key": "finish"},
        )
    )
    assert completed["status"] == "FINISHING"
    completed = data(client.get(f"/api/v1/question-practice/sessions/{first['id']}", headers=headers))
    body = {
        "company_id": company,
        "question_id": questions[0]["id"],
        "position_code": "PYTHON_BACKEND",
        "restart": True,
    }
    second = data(
        client.post(
            "/api/v1/question-practice/sessions", headers={**headers, "Idempotency-Key": "again"}, json=body
        )
    )
    assert second["id"] != first["id"] and second["status"] == "IN_PROGRESS"
    assert second["max_rounds"] == 3 and len(second["rounds"]) == 1 and second["rounds"][0]["answer"] is None
    assert second["report"] is None and second["rounds"][0]["question"] == first["rounds"][0]["question"]
    assert quota(client, headers)["unlocked_count"] == 1
    assert (
        data(client.get(f"/api/v1/question-practice/sessions/{first['id']}", headers=headers))["report"]
        == completed["report"]
    )
    retry = data(
        client.post(
            "/api/v1/question-practice/sessions", headers={**headers, "Idempotency-Key": "again"}, json=body
        )
    )
    assert retry["id"] == second["id"]


def test_initial_vip_product_is_published_and_repeat_setup_preserves_configuration(client):
    from scripts.setup_vip_product import setup_vip_product

    headers, _ = login(client)
    admin_login(client)
    rt = client.app.state.runtime
    with rt.db.session() as db:
        first = setup_vip_product(rt, db)
        again = setup_vip_product(rt, db, 100, 10)
        assert first["created"] and not again["created"] and first["id"] == again["id"]
    product = next(
        item
        for item in data(client.get("/api/v1/billing/products", headers=headers))["items"]
        if item["code"] == "VIP_MONTHLY"
    )
    assert product["vip_days"] == 30 and product["amount_minor"] == 5990
