from pydantic import BaseModel, ConfigDict, Field


class JobRoleResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    slug: str
    title: str
    description: str
    icon_key: str
    core_skills: list[str] = Field(default_factory=list)


class JobRoleDetailResponse(JobRoleResponse):
    in_demand_skills: list[str] = Field(default_factory=list)
    popular_tools: list[str] = Field(default_factory=list)
    emerging_trends: list[str] = Field(default_factory=list)
