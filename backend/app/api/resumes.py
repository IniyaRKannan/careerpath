from fastapi import APIRouter, Depends, File, HTTPException, UploadFile, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import get_optional_current_user
from app.models.resume import Resume
from app.models.user import User
from app.schemas.resume import (
    ResumeOverviewSchema,
    ResumeUploadResponse,
    SkillCategorySchema,
)
from app.services.resume_parser import save_and_extract_resume
from app.services.skill_extractor import (
    extract_resume_overview,
    extract_skills_by_category,
)

router = APIRouter(prefix="/api/resumes", tags=["Resumes"])


def _to_response(resume: Resume) -> ResumeUploadResponse:
    return ResumeUploadResponse(
        id=resume.id,
        filename=resume.filename,
        file_size_bytes=resume.file_size_bytes,
        content_type=resume.content_type,
        overview=ResumeOverviewSchema(**(resume.overview or {})),
        skill_categories=[
            SkillCategorySchema(**cat) for cat in (resume.extracted_skills or [])
        ],
        skills=list(resume.flat_skills or []),
        created_at=resume.created_at,
    )


@router.post(
    "/upload",
    response_model=ResumeUploadResponse,
    status_code=status.HTTP_201_CREATED,
)
async def upload_resume(
    file: UploadFile = File(...),
    db: Session = Depends(get_db),
    current_user: User | None = Depends(get_optional_current_user),
) -> ResumeUploadResponse:
    extracted = await save_and_extract_resume(file)
    skill_categories, flat_skills = extract_skills_by_category(extracted["raw_text"])
    overview = extract_resume_overview(extracted["raw_text"])

    resume = Resume(
        user_id=current_user.id if current_user is not None else None,
        filename=extracted["filename"],
        storage_path=extracted["storage_path"],
        content_type=extracted["content_type"],
        file_size_bytes=extracted["file_size_bytes"],
        raw_text=extracted["raw_text"],
        overview=overview,
        extracted_skills=skill_categories,
        flat_skills=flat_skills,
    )
    db.add(resume)

    if current_user is not None and flat_skills:
        merged = list(current_user.current_skills or [])
        seen = {s.lower() for s in merged}
        for skill in flat_skills:
            if skill.lower() not in seen:
                seen.add(skill.lower())
                merged.append(skill)
        current_user.current_skills = merged
        db.add(current_user)

    db.commit()
    db.refresh(resume)
    return _to_response(resume)


@router.get("/{resume_id}", response_model=ResumeUploadResponse)
def get_resume(
    resume_id: str,
    db: Session = Depends(get_db),
    current_user: User | None = Depends(get_optional_current_user),
) -> ResumeUploadResponse:
    resume = db.query(Resume).filter(Resume.id == resume_id).first()
    if resume is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Resume not found.",
        )
    if resume.user_id is not None:
        if current_user is None or current_user.id != resume.user_id:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Not authorized to access this resume.",
            )
    return _to_response(resume)
