"""Transient speech-boundary checks never submit or score an answer."""

from typing import Annotated, Optional

from pydantic import Field, StrictBool

from app.schemas.contracts import DTO


class TurnBoundaryInput(DTO):
    transcript: str = Field(max_length=6000)
    silence_ms: int = Field(ge=0, le=180000)
    revision: int = Field(ge=0, le=1_000_000_000)
    proactive: bool = False
    supplement_to_turn_id: Optional[str] = Field(None, max_length=36)
    asset_id: Optional[str] = Field(None, max_length=36, description="实时识别中断时自动上传的本轮录音快照；仅转写判断，不提交回答")


class TurnBoundaryDecision(DTO):
    complete: StrictBool
    confidence: float = Field(ge=0, le=1, allow_inf_nan=False)
    ending: str = Field(max_length=120)


class PreviewCandidate(DTO):
    direction: str = Field(min_length=1, max_length=120)
    evidence: str = Field(min_length=1, max_length=120)


class AnswerPreview(DTO):
    keywords: list[Annotated[str, Field(min_length=1, max_length=50)]] = Field(max_length=8)
    candidates: list[PreviewCandidate] = Field(max_length=3)
