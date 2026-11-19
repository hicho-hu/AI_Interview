import json
from types import SimpleNamespace

import pytest
from sqlalchemy import func, select

from app.core.config import Settings
from app.core.errors import BusinessError
from app.db.models import Task
from app.providers.ai import MockProvider
from app.providers.compatible import CompatibleProvider
from app.providers.report_evidence import prepare_followup_evidence, resolve_followup_evidence
from app.schemas.question_practice import DIMENSIONS, PracticeFollowup, PracticeReport
from tests.conftest import data, login
from tests.test_admin import admin_login
from tests.test_question_practice import seed, start


def test_last_answer_queues_one_report_and_feedback_can_save_before_worker_runs(client):
    class CountingProvider(MockProvider):
        report_calls = 0

        def invoke(self, operation, payload, schema):
            if operation == "practice_report":
                self.report_calls += 1
            return super().invoke(operation, payload, schema)

    headers, uid = login(client)
    admin, _ = admin_login(client)
    data(client.put("/api/v1/admin/question-bank/practice-rules", headers=admin, json={"max_rounds":1,"reason":"验证后台复盘不阻塞作答与体验评价"}))
    company, questions = seed(client, 1)
    session = data(start(client, headers, company, questions[0], "start"))
    rt = client.app.state.runtime
    provider = CountingProvider()
    rt.provider = provider
    rt.settings.task_mode = "worker"
    answer_headers = {**headers,"Idempotency-Key":"answer"}
    answer_body = {"round_no":1,"text":"我会先分析缓存一致性约束，再设计回源和失败补偿，并通过并发压测验证。"}
    queued = data(client.post(f"/api/v1/question-practice/sessions/{session['id']}/answers",headers=answer_headers,json=answer_body))
    assert queued["status"] == "FINISHING" and provider.report_calls == 0
    data(client.post(f"/api/v1/question-practice/sessions/{session['id']}/answers",headers=answer_headers,json=answer_body))
    with rt.db.session() as db:
        assert db.scalar(select(func.count()).select_from(Task).where(Task.event_type=="GENERATE_PRACTICE_REPORT",Task.user_id==uid)) == 1
    feedback = data(client.post("/api/v1/experience-feedback",headers={**headers,"Idempotency-Key":"rate"},json={"practice_session_id":session['id'],"ratings":{"question_quality":4,"followup_experience":4,"pacing":5,"interaction":4,"overall":5},"comment":"回答已提交，报告生成时仍可正常反馈。"}))
    assert feedback["feedback"]["practice_session_id"] == session["id"] and provider.report_calls == 0
    rt.drain()
    rt.drain()
    completed = data(client.get(f"/api/v1/question-practice/sessions/{session['id']}",headers=headers))
    assert completed["status"] == "COMPLETED" and provider.report_calls == 1
    assert completed["rounds"][0]["answer"] == answer_body["text"]


def test_practice_provider_uses_short_evidence_ids_bounded_output_and_six_numeric_scores():
    settings = Settings(_env_file=None, provider_mode="compatible",provider_model="fixture-model")
    provider = CompatibleProvider(settings, None)
    answer = "Qwen3的位置编码采用RoPE，用于表达Token的相对位置信息。"
    captured = {}

    def request(path, **kwargs):
        captured.update(kwargs)
        body = kwargs["json"]
        payload = json.loads(body["messages"][1]["content"])
        segment = payload["turns"][0]["answer_segments"][0]
        assert "answer" not in payload["turns"][0]
        assert body["response_format"]["json_schema"]["schema"]["$defs"]["PracticeDimension"]["properties"]["score"]["type"] == "number"
        report = {"dimensions":[{"name":name,"score":35,"feedback":"本次仅说明概念，尚未展开实现及验证。","evidence":[segment["evidence_id"]]} for name in DIMENSIONS],"strengths":["提到了相关概念"],"weaknesses":["缺少实现细节"],"suggestions":["补充具体公式和示例"],"reference_approach":"概念、公式、实现、边界及验证。"}
        return SimpleNamespace(json=lambda:{"choices":[{"message":{"content":json.dumps(report,ensure_ascii=False)}}],"usage":{"prompt_tokens":50,"completion_tokens":50}})

    provider.request = request
    result = provider.invoke("practice_report",{"question":"讲解Qwen3的位置编码机制","turns":[{"turn_id":"R1","question":"讲解机制","answer":answer}],"require_all_dimension_scores":True},PracticeReport.model_json_schema())
    assert captured["timeout"] == settings.practice_report_timeout_seconds
    assert captured["json"]["max_tokens"] == settings.practice_report_max_tokens
    assert all(dimension["evidence"] == [answer] and isinstance(dimension["score"],int) for dimension in result["data"]["dimensions"])


def test_ending_saves_100000_char_answer_without_followup_and_can_be_rated(client):
    headers, _ = login(client)
    company, questions = seed(client, 1)
    session = data(start(client, headers, company, questions[0], "start"))
    rt = client.app.state.runtime
    rt.settings.task_mode = "worker"

    class NoInlineAI(MockProvider):
        def invoke(self, operation, payload, schema):
            pytest.fail("结束作答应先保存并入队，不能调用追问或阻塞生成复盘")

    rt.provider = NoInlineAI()
    path = f"/api/v1/question-practice/sessions/{session['id']}/answers"
    body = {"round_no": 1, "text": "答" * 100001, "end_session": True}
    assert client.post(path, headers={**headers,"Idempotency-Key":"long"}, json=body).status_code == 422
    body["text"] = "答" * 100000
    ended = data(client.post(path, headers={**headers,"Idempotency-Key":"end"}, json=body))
    assert ended["status"] == "FINISHING" and len(ended["rounds"]) == 1
    assert ended["rounds"][0]["answer"] == body["text"]
    replay = data(client.post(path, headers={**headers,"Idempotency-Key":"end"}, json=body))
    assert replay["report_task"]["id"] == ended["report_task"]["id"]
    saved = data(client.post("/api/v1/experience-feedback", headers={**headers,"Idempotency-Key":"feedback"}, json={
        "practice_session_id":session["id"], "ratings":dict.fromkeys(("question_quality","followup_experience","pacing","interaction","overall"),5)}))
    assert saved["feedback"]["comment"] == "" and saved["feedback"]["practice_session_id"] == session["id"]


def test_followup_binds_only_last_answer_evidence_and_does_not_mutate_input():
    payload = {"turns":[{"round_no":1,"answer":"第一轮的具体回答。"},{"round_no":2,"answer":"本轮补充版本号和失败补偿。"}]}
    request, schema, catalog = prepare_followup_evidence(payload, PracticeFollowup.model_json_schema())
    assert payload["turns"][1]["answer"] == "本轮补充版本号和失败补偿。"
    assert "answer" not in request["turns"][1]
    assert schema["properties"]["answer_evidence"]["enum"] == ["T2E1"]
    assert resolve_followup_evidence({"question":"如何验证？","answer_evidence":"T2E1"}, catalog)["answer_evidence"] == payload["turns"][1]["answer"]
    for wrong in ("T1E1", "改写后的版本号与补偿", None, []):
        with pytest.raises(BusinessError):
            resolve_followup_evidence({"question":"如何验证？","answer_evidence":wrong}, catalog)
