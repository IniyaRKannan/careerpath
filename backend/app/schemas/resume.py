from datetime import datetime

from pydantic import BaseModel, Field


class ResumeOverviewSchema(BaseModel):
    education: str = "Not detected in resume"
    experience: str = "Not detected in resume"
    projects: str = "Not detected in resume"


class SkillCategorySchema(BaseModel):
    name: str
    icon_key: str = "code"
    skills: list[str] = Field(default_factory=list)


class ResumeUploadResponse(BaseModel):
    id: str
    filename: str
    file_size_bytes: int
    content_type: str
    overview: ResumeOverviewSchema
    skill_categories: list[SkillCategorySchema] = Field(default_factory=list)
    skills: list[str] = Field(default_factory=list)
    created_at: datetime
