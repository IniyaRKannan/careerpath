from datetime import datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field

MilestoneStatus = Literal["not_started", "in_progress", "completed"]


class MilestoneCreate(BaseModel):
    phase_number: int = Field(default=1, ge=1, le=10)
    phase_title: str = Field(default="Core Foundations", max_length=160)
    title: str = Field(..., min_length=1, max_length=255)
    description: str = ""
    estimated_duration: str = Field(default="Est. 2 weeks", max_length=80)
    status: MilestoneStatus = "not_started"
    is_completed: bool = False
    sort_order: int = 0


class MilestoneUpdate(BaseModel):
    phase_number: int | None = Field(default=None, ge=1, le=10)
    phase_title: str | None = Field(default=None, max_length=160)
    title: str | None = Field(default=None, min_length=1, max_length=255)
    description: str | None = None
    estimated_duration: str | None = Field(default=None, max_length=80)
    status: MilestoneStatus | None = None
    is_completed: bool | None = None
    sort_order: int | None = None


class MilestoneResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    roadmap_id: str
    phase_number: int
    phase_title: str
    title: str
    description: str
    estimated_duration: str
    status: str
    is_completed: bool
    sort_order: int
    completed_at: datetime | None = None


class RoadmapPhaseSchema(BaseModel):
    phase_number: int
    title: str
    icon_key: str = "code"
    milestones: list[MilestoneResponse] = Field(default_factory=list)


class RoadmapCreate(BaseModel):
    title: str = Field(..., min_length=1, max_length=255)
    job_role_id: str | None = None
    resume_id: str | None = None
    milestones: list[MilestoneCreate] = Field(default_factory=list)


class RoadmapUpdate(BaseModel):
    title: str = Field(..., min_length=1, max_length=255)


class RoadmapSummaryResponse(BaseModel):
    id: str
    title: str
    target_role: str | None = None
    resume_filename: str | None = None
    completed_count: int = 0
    total_count: int = 0
    progress: float = 0.0
    created_at: datetime
    updated_at: datetime


class RoadmapResponse(BaseModel):
    id: str
    title: str
    analysis_id: str | None = None
    job_role_id: str | None = None
    resume_id: str | None = None
    target_role: str | None = None
    resume_filename: str | None = None
    completed_count: int = 0
    total_count: int = 0
    progress: float = 0.0
    current_phase: str | None = None
    next_recommended: MilestoneResponse | None = None
    phases: list[RoadmapPhaseSchema] = Field(default_factory=list)
    created_at: datetime
    updated_at: datetime
