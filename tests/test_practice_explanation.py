from sqlalchemy import func, select

from app.db.models import Task
from app.providers.ai import MockProvider
from tests.conftest import data, login
from tests.test_question_practice import seed, start


def test_explanation_is_background_cached_owner_scoped_and_covers_each_question(client):
    headers, uid = login(client)
    other, _ = login(client, "other")
    company, questions = seed(client, 1)
    session = data(start(client, headers, company, questions[0], "start"))
    path = f"/api/v1/question-practice/sessions/{session['id']}"
    endpoint = path + "/explanation"
    assert client.get(endpoint, headers=headers).status_code == 409
    data(client.post(path + "/answers", headers={**headers,"Idempotency-Key":"answer"},
                     json={"round_no":1,"text":"先提交MySQL事务，再删除Redis缓存，通过可靠补偿和并发压测验证一致性。"}))
    data(client.post(path + "/finish", headers={**headers,"Idempotency-Key":"end"}))
    completed = data(client.get(path, headers=headers))
    assert completed["status"] == "COMPLETED"
    rt = client.app.state.runtime
    rt.settings.task_mode = "worker"

    class ExplanationProvider(MockProvider):
        calls = 0

        def invoke(self, operation, payload, schema):
            if operation == "practice_explanation":
                self.calls += 1
                assert all(set(item) == {"round_no","question"} for item in payload["questions"])
            return super().invoke(operation, payload, schema)

    rt.provider = provider = ExplanationProvider()
    assert client.get(endpoint, headers=other).status_code == 404
    assert client.post(endpoint, headers={**other,"Idempotency-Key":"other"}).status_code == 404
    assert data(client.get(endpoint, headers=headers))["status"] == "NOT_REQUESTED"
    requested = data(client.post(endpoint, headers={**headers,"Idempotency-Key":"explain"}))
    assert requested["status"] == "PENDING" and provider.calls == 0
    repeated = data(client.post(endpoint, headers={**headers,"Idempotency-Key":"again"}))
    assert repeated["task_id"] == requested["task_id"]
    rt.drain()
    rt.drain()
    result = data(client.get(endpoint, headers=headers))
    assert result["status"] == "READY" and provider.calls == 1
    assert [item["question"] for item in result["explanation"]["items"]] == [turn["question"] for turn in completed["rounds"]]
    assert "官方标准答案" in result["explanation"]["disclaimer"]
    data(client.post(endpoint, headers={**headers,"Idempotency-Key":"cached"}))
    assert provider.calls == 1
    assert data(client.get(path, headers=headers))["report"] == completed["report"]
    with rt.db.session() as db:
        assert db.scalar(select(func.count()).select_from(Task).where(Task.user_id == uid,Task.event_type=="GENERATE_PRACTICE_EXPLANATION")) == 1
