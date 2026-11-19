from typing import Optional

from pydantic import Field, model_validator

from app.schemas.contracts import DTO


class ExperienceRatings(DTO):
    question_quality: int = Field(ge=1, le=5, strict=True)
    followup_experience: int = Field(ge=1, le=5, strict=True)
    pacing: int = Field(ge=1, le=5, strict=True)
    interaction: int = Field(ge=1, le=5, strict=True)
    overall: int = Field(ge=1, le=5, strict=True)


class ExperienceInput(DTO):
    interview_id: Optional[str] = Field(None, max_length=36)
    practice_session_id: Optional[str] = Field(None, max_length=36)
    ratings: ExperienceRatings
    comment: str = Field("", max_length=1000)

    @model_validator(mode="after")
    def resource(self):
        if bool(self.interview_id) == bool(self.practice_session_id):
            raise ValueError("须且只能关联一次模拟面试或单题实操")
        return self
