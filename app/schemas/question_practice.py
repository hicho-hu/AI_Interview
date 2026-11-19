from typing import Literal, Optional

from pydantic import Field, model_validator

from app.schemas.contracts import DTO, Text

DIMENSIONS = ("技术准确性", "分析思路", "专业深度", "实践应用", "边界与权衡", "表达结构")


class PracticeRules(DTO):
    enabled: bool = True
    free_question_limit: int = Field(3, ge=0, le=10000)
    interview_reward: int = Field(1, ge=0, le=100)
    max_rounds: int = Field(3, ge=1, le=3)
    vip_all_questions: bool = True
    voice_enabled: bool = True


class PracticeRulesUpdate(PracticeRules):
    reason: Text = Field(min_length=5, max_length=500)


class PracticeStart(DTO):
    question_id: Text = Field(max_length=36)
    company_id: Text = Field(max_length=36)
    position_code: Text = Field(max_length=40)
    restart: bool = False


class PracticeAnswer(DTO):
    round_no: int = Field(ge=1, le=3)
    text: Text = Field(max_length=100000)
    mode: Literal["TEXT", "VOICE"] = "TEXT"
    asset_id: Optional[str] = Field(None, max_length=36)
    end_session: bool = False

    @model_validator(mode="after")
    def audio(self):
        if self.mode == "VOICE" and not self.asset_id:
            raise ValueError("语音回答必须关联本会话录音")
        return self


class PracticeTranscription(DTO):
    round_no: int = Field(ge=1, le=3)
    asset_id: Text = Field(max_length=36)


class PracticeFollowup(DTO):
    question: Text = Field(max_length=1000)
    answer_evidence: Text = Field(max_length=500)


class PracticeDimension(DTO):
    name: Literal["技术准确性", "分析思路", "专业深度", "实践应用", "边界与权衡", "表达结构"]
    score: Optional[float] = Field(ge=0, le=100)
    feedback: Text = Field(max_length=2000)
    evidence: list[str] = Field(max_length=10)


class PracticeReport(DTO):
    dimensions: list[PracticeDimension] = Field(min_length=6, max_length=6)
    strengths: list[str] = Field(max_length=10)
    weaknesses: list[str] = Field(max_length=10)
    suggestions: list[str] = Field(min_length=1, max_length=10)
    reference_approach: Text = Field(max_length=3000)

    @model_validator(mode="after")
    def unique_dimensions(self):
        if {dimension.name for dimension in self.dimensions} != set(DIMENSIONS):
            raise ValueError("必须包含六个不重复的评分维度")
        return self


class PracticeReferenceAnswer(DTO):
    round_no: int = Field(ge=1, le=3)
    answer: Text = Field(max_length=6000)
    key_points: list[Text] = Field(min_length=1, max_length=8)
    common_mistakes: list[Text] = Field(max_length=6)


class PracticeExplanation(DTO):
    overview: Text = Field(max_length=1000)
    items: list[PracticeReferenceAnswer] = Field(min_length=1, max_length=3)
