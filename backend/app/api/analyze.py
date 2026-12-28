from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import func, or_
from sqlalchemy.orm import Session

from app.api.serializers import compute_roadmap_progress, serialize_roadmap
from app.core.database import get_db
from app.core.security import get_optional_current_user
from app.models.analysis import SkillAnalysis
from app.models.job_role import JobRole
from app.models.resume import Resume
from app.models.roadmap import Milestone, Roadmap
from app.models.user import User
from app.rag.rag_pipeline import run_rag_analysis
from app.schemas.analyze import (
    AnalyzeRequest,
    AnalyzeResponse,
    DashboardResponse,
    IndustryInsightsSchema,
    SkillGapItemSchema,
)
from app.schemas.resume import ResumeOverviewSchema, SkillCategorySchema
from app.services.skill_extractor import (
    extract_resume_overview,
    extract_skills_by_category,
)

router = APIRouter(prefix="/api", tags=["Analysis & Dashboard"])


def _resolve_target_role(payload: AnalyzeRequest, db: Session) -> JobRole:
    role: JobRole | None = None
    if payload.target_role_id:
        role = db.query(JobRole).filter(JobRole.id == payload.target_role_id).first()
    elif payload.target_role:
        ref = payload.target_role.strip()
        role = (
            db.query(JobRole)
            .filter(
                or_(
                    JobRole.id == ref,
                    func.lower(JobRole.slug) == ref.lower(),
                    func.lower(JobRole.title) == ref.lower(),
                )
            )
            .first()
        )

    if role is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Target job role not found. Call GET /api/roles to see valid roles.",
        )
    return role


@router.post("/analyze", response_model=AnalyzeResponse)
def analyze_resume_and_generate_roadmap(
    payload: AnalyzeRequest,
    db: Session = Depends(get_db),
    current_user: User | None = Depends(get_optional_current_user),
) -> AnalyzeResponse:
    role = _resolve_target_role(payload, db)

    resume: Resume | None = None
    if payload.resume_id:
        resume = db.query(Resume).filter(Resume.id == payload.resume_id).first()
        if resume is None:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Resume not found.",
            )
        if resume.user_id is not None and (
            current_user is None or current_user.id != resume.user_id
        ):
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Not authorized to analyze this resume.",
            )
        resume_text = resume.raw_text
        fallback_overview = resume.overview or extract_resume_overview(resume_text)
        fallback_categories = resume.extracted_skills or []
        base_skills = list(payload.skills) if payload.skills is not None else list(resume.flat_skills or [])
    elif payload.resume_text and payload.resume_text.strip():
        resume_text = payload.resume_text.strip()
        fallback_categories, auto_skills = extract_skills_by_category(resume_text)
        fallback_overview = extract_resume_overview(resume_text)
        base_skills = list(payload.skills) if payload.skills is not None else auto_skills

        resume = Resume(
            user_id=current_user.id if current_user is not None else None,
            filename="submitted_text.txt",
            storage_path="",
            content_type="text/plain",
            file_size_bytes=len(resume_text.encode("utf-8")),
            raw_text=resume_text,
            overview=fallback_overview,
            extracted_skills=fallback_categories,
            flat_skills=base_skills,
        )
        db.add(resume)
        db.flush()
    else:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Provide either resume_id or resume_text.",
        )

    rag_result = run_rag_analysis(
        role=role,
        resume_text=resume_text,
        extracted_skills=base_skills,
        fallback_overview=fallback_overview,
        fallback_categories=fallback_categories,
    )

    # Update stored resume summary/skills with enriched RAG output.
    resume.overview = rag_result["overview"]
    resume.extracted_skills = rag_result["skill_categories"]
    db.add(resume)

    analysis = SkillAnalysis(
        user_id=current_user.id if current_user is not None else None,
        resume_id=resume.id,
        job_role_id=role.id,
        match_score=rag_result["match_score"],
        matched_skills=rag_result["matched_skills"],
        improve_skills=rag_result["improve_skills"],
        missing_skills=rag_result["missing_skills"],
        skill_items=rag_result["skill_items"],
        industry_insights=rag_result["industry_insights"],
        retrieved_context=rag_result["retrieved_context"],
    )
    db.add(analysis)
    db.flush()

    roadmap = Roadmap(
        user_id=current_user.id if current_user is not None else None,
        analysis_id=analysis.id,
        job_role_id=role.id,
        resume_id=resume.id,
        title=f"{role.title} Learning Roadmap",
    )
    db.add(roadmap)
    db.flush()

    for phase in rag_result["roadmap_phases"]:
        phase_number = phase["phase_number"]
        phase_title = phase["title"]
        for m_idx, milestone in enumerate(phase["milestones"]):
            is_completed = milestone["status"] == "completed"
            db.add(
                Milestone(
                    roadmap_id=roadmap.id,
                    phase_number=phase_number,
                    phase_title=phase_title,
                    title=milestone["title"],
                    description=milestone["description"],
                    estimated_duration=milestone["estimated_duration"],
                    status=milestone["status"],
                    is_completed=is_completed,
                    sort_order=milestone.get("sort_order", m_idx),
                )
            )

    if current_user is not None:
        current_user.target_role_id = role.id
        db.add(current_user)

    db.commit()
    db.refresh(roadmap)

    return AnalyzeResponse(
        analysis_id=analysis.id,
        roadmap_id=roadmap.id,
        resume_id=resume.id,
        resume_filename=resume.filename,
        target_role=role.title,
        target_role_id=role.id,
        match_score=analysis.match_score,
        matched_skills=analysis.matched_skills,
        improve_skills=analysis.improve_skills,
        missing_skills=analysis.missing_skills,
        overview=ResumeOverviewSchema(**rag_result["overview"]),
        skill_categories=[
            SkillCategorySchema(**cat) for cat in rag_result["skill_categories"]
        ],
        skill_items=[SkillGapItemSchema(**item) for item in analysis.skill_items],
        industry_insights=IndustryInsightsSchema(**analysis.industry_insights),
        retrieved_sources=[
            f"{ctx['source_file']} ({ctx['section']})"
            for ctx in rag_result["retrieved_context"]
        ],
        roadmap=serialize_roadmap(roadmap),
    )


@router.get("/dashboard/{roadmap_id}", response_model=DashboardResponse)
def get_dashboard(
    roadmap_id: str,
    db: Session = Depends(get_db),
    current_user: User | None = Depends(get_optional_current_user),
) -> DashboardResponse:
    roadmap = db.query(Roadmap).filter(Roadmap.id == roadmap_id).first()
    if roadmap is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Roadmap not found.",
        )
    if roadmap.user_id is not None and (
        current_user is None or current_user.id != roadmap.user_id
    ):
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Not authorized to access this dashboard.",
        )

    analysis = roadmap.analysis
    sorted_milestones = sorted(
        roadmap.milestones,
        key=lambda m: (m.phase_number, m.sort_order, m.created_at),
    )
    completed, total, progress, next_milestone, current_phase = (
        compute_roadmap_progress(sorted_milestones)
    )

    matched = list(analysis.matched_skills) if analysis else []
    improve = list(analysis.improve_skills) if analysis else []
    missing = list(analysis.missing_skills) if analysis else []
    insights_dict = (
        analysis.industry_insights
        if analysis and analysis.industry_insights
        else {
            "in_demand_skills": list(roadmap.job_role.in_demand_skills) if roadmap.job_role else [],
            "popular_tools": list(roadmap.job_role.popular_tools) if roadmap.job_role else [],
            "emerging_trends": list(roadmap.job_role.emerging_trends) if roadmap.job_role else [],
        }
    )

    return DashboardResponse(
        roadmap_id=roadmap.id,
        target_role=roadmap.job_role.title if roadmap.job_role else roadmap.title,
        resume_filename=roadmap.resume.filename if roadmap.resume else "",
        overall_skill_match=analysis.match_score if analysis else 0.0,
        skills_identified_count=len(matched) + len(improve),
        skills_to_improve_count=len(improve),
        missing_skills_count=len(missing),
        matched_skills=matched,
        improve_skills=improve,
        missing_skills=missing,
        current_phase=current_phase,
        completed_topics=completed,
        total_topics=total,
        roadmap_completion=progress,
        next_recommended_title=next_milestone.title if next_milestone else None,
        industry_insights=IndustryInsightsSchema(**insights_dict),
    )
