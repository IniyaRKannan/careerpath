from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import or_
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.models.job_role import JobRole
from app.schemas.role import JobRoleDetailResponse, JobRoleResponse

router = APIRouter(prefix="/api/roles", tags=["Target Job Roles"])


@router.get("", response_model=list[JobRoleResponse])
def list_roles(
    q: str | None = Query(default=None, description="Optional search query"),
    db: Session = Depends(get_db),
) -> list[JobRoleResponse]:
    query = db.query(JobRole)
    if q and q.strip():
        pattern = f"%{q.strip()}%"
        query = query.filter(
            or_(
                JobRole.title.ilike(pattern),
                JobRole.description.ilike(pattern),
            )
        )
    roles = query.order_by(JobRole.title.asc()).all()
    return [JobRoleResponse.model_validate(role) for role in roles]


@router.get("/{role_ref}", response_model=JobRoleDetailResponse)
def get_role(
    role_ref: str,
    db: Session = Depends(get_db),
) -> JobRoleDetailResponse:
    role = (
        db.query(JobRole)
        .filter(
            or_(
                JobRole.id == role_ref,
                JobRole.slug == role_ref.lower(),
            )
        )
        .first()
    )
    if role is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Job role not found.",
        )
    return JobRoleDetailResponse.model_validate(role)
