import io
import zipfile

import pytest
from docx import Document
from docx.opc.constants import RELATIONSHIP_TYPE as REL
from sqlalchemy import func, select

from app.core.errors import BusinessError
from app.db.models import MediaAsset, ResumeAsset, Task
from app.modules.job_profile.resume_facts import recent_employment, resume_facts
from app.providers.storage import extract_resume
from tests.conftest import data, login
from tests.test_media_identity import upload

MIME = "application/vnd.openxmlformats-officedocument.wordprocessingml.document"


def document_bytes(*paragraphs, link=None):
    document = Document()
    for text in paragraphs:
        document.add_paragraph(text)
    if link:
        document.part.relate_to(link, REL.HYPERLINK, is_external=True)
    buffer = io.BytesIO()
    document.save(buffer)
    return buffer.getvalue()


def test_resume_ready_without_worker_or_model_and_name_dedup(client, monkeypatch):
    headers, uid = login(client)
    rt = client.app.state.runtime
    rt.settings.task_mode = "outbox"
    monkeypatch.setattr(rt, "ai", lambda *a, **k: pytest.fail("resume upload must not call AI"))
    blob = document_bytes("工作经历", "2024.01-至今 测试科技有限公司", "负责 Python API 开发和索引优化。")
    ticket = upload(client, headers, blob, {"filename": "Resume.docx", "content_type": MIME}, resume=True)
    resume = data(client.get("/api/v1/resumes/" + ticket["resume_id"], headers=headers))
    assert resume["parse_status"] == "READY"
    assert resume["summary"]["parse_source"] == "local"
    assert resume["filename"] == "Resume.docx"
    assert resume["available"] and resume["download_url"]
    assert all(e in extract_resume(blob, MIME) for e in resume["summary"]["evidence"])
    duplicate = data(
        client.post(
            "/api/v1/resumes/upload-url",
            headers=headers,
            json={"filename": "Ｒesume.docx", "size": len(blob), "content_type": MIME},
        )
    )
    assert duplicate["reused"] and duplicate["resume_id"] == ticket["resume_id"]
    assert data(client.get("/api/v1/resumes", headers=headers))["total"] == 1
    with rt.db.session() as db:
        assert db.scalar(select(func.count()).select_from(ResumeAsset).where(ResumeAsset.user_id == uid)) == 1
        assert db.get(Task, resume["task_id"]).status == "SUCCEEDED"
    other, _ = login(client, "other-resume-owner")
    assert data(client.get("/api/v1/resumes", headers=other))["total"] == 0
    assert client.get("/api/v1/resumes/" + resume["id"], headers=other).status_code == 404
    assert client.delete("/api/v1/resumes/" + resume["id"], headers=other).status_code == 404


def test_resume_failure_preserves_upload_and_old_failure_can_retry(client):
    headers, _ = login(client)
    ticket = upload(
        client, headers, document_bytes(), {"filename": "scan.docx", "content_type": MIME}, resume=True
    )
    path = "/api/v1/resumes/" + ticket["resume_id"]
    failed = data(client.get(path, headers=headers))
    assert failed["parse_status"] == "FAILED"
    assert failed["error_code"] == "RESUME_TEXT_UNAVAILABLE"
    assert "可复制文字" in failed["error_message"]
    assert failed["download_url"]  # Original survives parsing errors.
    assert data(client.get("/api/v1/resumes", headers=headers))["total"] == 0
    rt = client.app.state.runtime
    with rt.db.session() as db:
        row = db.get(ResumeAsset, failed["id"])
        asset = db.get(MediaAsset, row.asset_id)
        rt.storage.put(asset.object_key, document_bytes("负责 Python 服务与 MySQL 数据库开发"), MIME)
        db.get(Task, row.task_id).error_code = "AI_OUTPUT_INVALID"
    data(client.post("/api/v1/tasks/" + failed["task_id"] + "/retry", headers=headers))
    ready = data(client.get(path, headers=headers))
    assert ready["parse_status"] == "READY" and ready["error_code"] is None


def test_resume_pending_upload_reuses_ticket_and_delete_removes_legacy_duplicates(client):
    headers, uid = login(client)
    payload = {"filename": "same.docx", "size": 50, "content_type": MIME}
    first = data(client.post("/api/v1/resumes/upload-url", headers=headers, json=payload))
    second = data(client.post("/api/v1/resumes/upload-url", headers=headers, json=payload))
    assert first["resume_id"] == second["resume_id"]
    retried = data(client.post("/api/v1/resumes/upload-url", headers=headers, json={**payload, "size": 51}))
    assert retried["resume_id"] == first["resume_id"]
    assert data(client.get("/api/v1/resumes", headers=headers))["total"] == 0
    with client.app.state.runtime.db.session() as db:
        asset = db.get(MediaAsset, first["asset_id"])
        duplicate = MediaAsset(
            user_id=uid,
            filename="SAME.docx",
            mime_type=MIME,
            media_type="RESUME",
            size_bytes=50,
            object_key="test/legacy-copy",
            expires_at=asset.expires_at,
        )
        db.add(duplicate)
        db.flush()
        asset.status = duplicate.status = "READY"
        db.get(ResumeAsset, first["resume_id"]).parse_status = "READY"
        db.add(ResumeAsset(user_id=uid, asset_id=duplicate.id, parse_status="READY"))
    listed = data(client.get("/api/v1/resumes", headers=headers))
    assert listed["total"] == 1 and listed["items"][0]["filename"] in ("same.docx", "SAME.docx")
    data(client.delete("/api/v1/resumes/" + first["resume_id"], headers=headers))
    assert data(client.get("/api/v1/resumes", headers=headers))["total"] == 0
    assert client.get("/api/v1/resumes/" + first["resume_id"], headers=headers).status_code == 404


def test_docx_accepts_normal_hyperlinks_and_rejects_unsafe_resources():
    assert "GitHub" in extract_resume(
        document_bytes("GitHub 项目经历", link="https://github.com/example"), MIME
    )
    with pytest.raises(BusinessError, match="不安全链接"):
        extract_resume(document_bytes("工作经历", link="file:///etc/passwd"), MIME)
    with pytest.raises(BusinessError) as invalid:
        extract_resume(b"PK\x03\x04invalid", MIME)
    assert invalid.value.code == "RESUME_INVALID_DOCUMENT"
    # External image relationships remain blocked.
    blob = document_bytes("工作经历", link="https://example.com/image")
    source, target = io.BytesIO(blob), io.BytesIO()
    with zipfile.ZipFile(source) as archive, zipfile.ZipFile(target, "w") as out:
        for name in archive.namelist():
            content = archive.read(name)
            if name.endswith(".rels"):
                content = content.replace(b"/hyperlink", b"/image")
            out.writestr(name, content)
    with pytest.raises(BusinessError) as unsafe:
        extract_resume(target.getvalue(), MIME)
    assert unsafe.value.code == "RESUME_UNSAFE"


def test_resume_facts_preserve_evidence_and_recent_two_companies():
    text = "工作经历\n2020.01-2021.12 甲有限公司\n负责 API\n2024.01-至今 丙有限公司\n负责数据库\n2022.01-2023.12 乙有限公司\n负责性能优化\n项目经历\n订单系统"
    facts = resume_facts(text)
    assert [item["company"] for item in recent_employment(facts)] == ["丙有限公司", "乙有限公司"]
    assert all(
        evidence in text for company in facts["employment_history"] for evidence in company["evidence"]
    )
    assert facts["projects"] == ["订单系统"]


def test_pdf_recovers_offset_errors_but_rejects_scripts_and_scanned_pages():
    from pypdf import PdfWriter
    from pypdf.generic import DecodedStreamObject, DictionaryObject, NameObject

    writer = PdfWriter()
    page = writer.add_blank_page(width=600, height=800)
    font = DictionaryObject(
        {
            NameObject("/Type"): NameObject("/Font"),
            NameObject("/Subtype"): NameObject("/Type1"),
            NameObject("/BaseFont"): NameObject("/Helvetica"),
        }
    )
    page[NameObject("/Resources")] = DictionaryObject(
        {NameObject("/Font"): DictionaryObject({NameObject("/F1"): writer._add_object(font)})}
    )
    stream = DecodedStreamObject()
    stream.set_data(b"BT /F1 12 Tf 30 750 Td (Python API and MySQL experience) Tj ET")
    page[NameObject("/Contents")] = writer._add_object(stream)
    output = io.BytesIO()
    writer.write(output)
    # Incorrect offsets are common in PDF exports; recover text instead of rejecting the file.
    damaged = output.getvalue().replace(b"\n", b"\n%export-offset\n", 1)
    assert damaged.startswith(b"%PDF-")
    assert "Python API" in extract_resume(damaged, "application/pdf")
    writer.add_js("app.alert('blocked');")
    output = io.BytesIO()
    writer.write(output)
    with pytest.raises(BusinessError) as scripted:
        extract_resume(output.getvalue(), "application/pdf")
    assert scripted.value.code == "RESUME_UNSAFE"
    blank = PdfWriter()
    blank.add_blank_page(width=600, height=800)
    output = io.BytesIO()
    blank.write(output)
    with pytest.raises(BusinessError) as scanned:
        extract_resume(output.getvalue(), "application/pdf")
    assert scanned.value.code == "RESUME_TEXT_UNAVAILABLE"


def test_concurrent_uploads_share_one_filename_record(client):
    from concurrent.futures import ThreadPoolExecutor

    if client.app.state.runtime.db.engine.dialect.name != "mysql":
        pytest.skip("并发去重使用主数据库 MySQL 行锁验证")
    headers, _ = login(client)
    payload = {"filename": "concurrent.docx", "size": 50, "content_type": MIME}
    with ThreadPoolExecutor(max_workers=2) as pool:
        futures = [
            pool.submit(client.post, "/api/v1/resumes/upload-url", headers=headers, json=payload)
            for _ in range(2)
        ]
        tickets = [data(future.result()) for future in futures]
    assert tickets[0]["resume_id"] == tickets[1]["resume_id"]


def test_expired_file_does_not_block_reupload_by_filename(client):
    from datetime import timedelta

    from app.core.security import utcnow

    headers, _ = login(client)
    blob = document_bytes("负责 Python API 与数据库开发")
    payload = {"filename": "expired.docx", "content_type": MIME}
    first = upload(client, headers, blob, payload, resume=True)
    with client.app.state.runtime.db.session() as db:
        db.get(MediaAsset, first["asset_id"]).expires_at = utcnow() - timedelta(seconds=1)
    assert data(client.get("/api/v1/resumes", headers=headers))["total"] == 0
    second = upload(client, headers, blob, payload, resume=True)
    assert second["resume_id"] != first["resume_id"]
    assert data(client.get("/api/v1/resumes", headers=headers))["total"] == 1
