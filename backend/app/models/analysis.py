from datetime import datetime, timezone
import uuid

from sqlalchemy import DateTime, Float, ForeignKey, String
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base, JSONType


def _utcnow() -> datetime:
    return datetime.now(timezone.utc)


class SkillAnalysis(Base):
    __tablename__ = "skill_analyses"

    id: Mapped[str] = mapped_column(
        String(36), primary_key=True, default=lambda: str(uuid.uuid4())
    )
    user_id: Mapped[str | None] = mapped_column(
        String(36),
        ForeignKey("users.id", ondelete="SET NULL"),
        nullable=True,
        index=True,
    )
    resume_id: Mapped[str] = mapped_column(
        String(36),
        ForeignKey("resumes.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    job_role_id: Mapped[str] = mapped_column(
        String(36),
        ForeignKey("job_roles.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    match_score: Mapped[float] = mapped_column(Float, nullable=False, default=0.0)
    matched_skills: Mapped[list[str]] = mapped_column(
        JSONType, nullable=False, default=list
    )
    improve_skills: Mapped[list[str]] = mapped_column(
        JSONType, nullable=False, default=list
    )
    missing_skills: Mapped[list[str]] = mapped_column(
        JSONType, nullable=False, default=list
    )
    skill_items: Mapped[list[dict]] = mapped_column(
        JSONType, nullable=False, default=list
    )
    industry_insights: Mapped[dict] = mapped_column(
        JSONType, nullable=False, default=dict
    )
    retrieved_context: Mapped[list[dict]] = mapped_column(
        JSONType, nullable=False, default=list
    )
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=_utcnow, nullable=False
    )

    user = relationship("User", back_populates="analyses")
    resume = relationship("Resume", back_populates="analyses")
    job_role = relationship("JobRole", back_populates="analyses")
    roadmap = relationship("Roadmap", back_populates="analysis", uselist=False)
