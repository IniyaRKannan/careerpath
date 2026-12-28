from typing import Literal

from pydantic import BaseModel, Field

from app.schemas.resume import ResumeOverviewSchema, SkillCategorySchema
from app.schemas.roadmap import RoadmapResponse


class AnalyzeRequest(BaseModel):
    resume_id: str | None = None
    resume_text: str | None = None
    target_role_id: str | None = None
    target_role: str | None = None
    skills: list[str] | None = None


class SkillGapItemSchema(BaseModel):
    name: str
    category: Literal["have", "improve", "missing"]
    current_level: float = Field(..., ge=0.0, le=1.0)
    required_level: float = Field(..., ge=0.0, le=1.0)
    note: str = ""


class IndustryInsightsSchema(BaseModel):
    in_demand_skills: list[str] = Field(default_factory=list)
    popular_tools: list[str] = Field(default_factory=list)
    emerging_trends: list[str] = Field(default_factory=list)


class AnalyzeResponse(BaseModel):
    analysis_id: str
    roadmap_id: str
    resume_id: str
    resume_filename: str
    target_role: str
    target_role_id: str
    match_score: float = Field(..., ge=0.0, le=1.0)
    matched_skills: list[str] = Field(default_factory=list)
    improve_skills: list[str] = Field(default_factory=list)
    missing_skills: list[str] = Field(default_factory=list)
    overview: ResumeOverviewSchema
    skill_categories: list[SkillCategorySchema] = Field(default_factory=list)
    skill_items: list[SkillGapItemSchema] = Field(default_factory=list)
    industry_insights: IndustryInsightsSchema
    retrieved_sources: list[str] = Field(default_factory=list)
    roadmap: RoadmapResponse


class DashboardResponse(BaseModel):
    roadmap_id: str
    target_role: str
    resume_filename: str
    overall_skill_match: float
    skills_identified_count: int
    skills_to_improve_count: int
    missing_skills_count: int
    matched_skills: list[str] = Field(default_factory=list)
    improve_skills: list[str] = Field(default_factory=list)
    missing_skills: list[str] = Field(default_factory=list)
    current_phase: str | None = None
    completed_topics: int = 0
    total_topics: int = 0
    roadmap_completion: float = 0.0
    next_recommended_title: str | None = None
    industry_insights: IndustryInsightsSchema
