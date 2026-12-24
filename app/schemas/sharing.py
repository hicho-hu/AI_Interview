from __future__ import annotations

from typing import Literal, Optional

from pydantic import Field

from app.schemas.contracts import DTO

Scene = Literal["INVITE", "REPORT", "CHALLENGE", "BANK", "ACHIEVEMENT", "HELP"]


class ShareCreate(DTO):
    scene: Scene
    interview_id: Optional[str] = Field(None, max_length=36)
    turn_id: Optional[str] = Field(None, max_length=36)
    question_id: Optional[str] = Field(None, max_length=36)
    company_id: Optional[str] = Field(None, max_length=36)
    position_code: Optional[str] = Field(None, max_length=40)
    show_score: bool = False
    show_nickname: bool = False
    show_dimensions: bool = False


class ShareVisit(DTO):
    visitor_id: str = Field(pattern=r"^[A-Za-z0-9_-]{24,80}$")


class ShareClaim(ShareVisit):
    visit_id: str = Field(max_length=36)


class ShareReply(ShareVisit):
    content: str = Field(min_length=5, max_length=2000)
