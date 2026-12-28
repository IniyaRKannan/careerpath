from datetime import datetime, timezone
import uuid

from sqlalchemy import DateTime, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base, JSONType


def _utcnow() -> datetime:
    return datetime.now(timezone.utc)


class JobRole(Base):
    __tablename__ = "job_roles"

    id: Mapped[str] = mapped_column(
        String(36), primary_key=True, default=lambda: str(uuid.uuid4())
    )
    slug: Mapped[str] = mapped_column(
        String(120), unique=True, index=True, nullable=False
    )
    title: Mapped[str] = mapped_column(String(160), unique=True, nullable=False)
    description: Mapped[str] = mapped_column(Text, nullable=False)
    icon_key: Mapped[str] = mapped_column(
        String(64), nullable=False, default="work"
    )
    core_skills: Mapped[list[str]] = mapped_column(
        JSONType, nullable=False, default=list
    )
    in_demand_skills: Mapped[list[str]] = mapped_column(
        JSONType, nullable=False, default=list
    )
    popular_tools: Mapped[list[str]] = mapped_column(
        JSONType, nullable=False, default=list
    )
    emerging_trends: Mapped[list[str]] = mapped_column(
        JSONType, nullable=False, default=list
    )
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=_utcnow, nullable=False
    )

    users = relationship("User", back_populates="target_role")
    analyses = relationship("SkillAnalysis", back_populates="job_role")
    roadmaps = relationship("Roadmap", back_populates="job_role")
