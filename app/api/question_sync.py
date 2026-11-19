from fastapi import APIRouter, Header, Request
from pydantic import ValidationError

from app.api.dependencies import ok
from app.core.errors import BusinessError, require
from app.modules.question_sync import MAX_BATCH_BYTES, QuestionSyncReceiver, authenticate
from app.schemas.question_sync import SyncBatch

router = APIRouter(prefix="/question-sync", tags=["题库同步接收"])


@router.get("/status")
def receiver_status(
    request: Request, authorization: str = Header(""), x_question_sync_client: str = Header("")
):
    rt = request.app.state.runtime
    authenticate(rt.settings, x_question_sync_client, authorization)
    with rt.db.session() as db:
        return ok(request, QuestionSyncReceiver(db, rt.settings, x_question_sync_client).status())


@router.post("/batches")
async def receive_batch(
    request: Request, authorization: str = Header(""), x_question_sync_client: str = Header("")
):
    rt = request.app.state.runtime
    authenticate(rt.settings, x_question_sync_client, authorization)
    body = bytearray()
    async for chunk in request.stream():
        body.extend(chunk)
        require(len(body) <= MAX_BATCH_BYTES, "SYNC_BATCH_TOO_LARGE", "同步批次超过大小限制", 413)
    try:
        batch = SyncBatch.model_validate_json(bytes(body))
    except ValidationError:
        raise BusinessError("SYNC_PAYLOAD_INVALID", "题库同步数据格式不符合协议", 422) from None
    # Keep HTTP parsing asynchronous; transactions and ingestion run in a worker thread.
    from starlette.concurrency import run_in_threadpool

    def ingest():
        with rt.db.session() as db:
            return QuestionSyncReceiver(db, rt.settings, x_question_sync_client).receive(batch)

    return ok(request, await run_in_threadpool(ingest))
