from typing import Literal, Optional

from pydantic import Field

from app.schemas.contracts import DTO


class RealtimeMetric(DTO):
    sample_id: str = Field(min_length=1, max_length=96)
    response_id: Optional[str] = Field(None, max_length=96)
    turn_id: Optional[str] = Field(None, max_length=36)
    client: Literal["WEB", "WECHAT"]
    event: Literal["TURN_SWITCH", "MODEL_WAIT", "PLAYBACK_STALL", "RECONNECT", "VIDEO_DEGRADED", "BOUNDARY_FEEDBACK"]
    duration_ms: Optional[int] = Field(None, ge=0, le=600000)
    outcome: Literal["OK", "TIMEOUT", "ERROR", "CANCELLED", "INCORRECT"] = "OK"


class RealtimeMetricBatch(DTO):
    samples: list[RealtimeMetric] = Field(min_length=1, max_length=20)
