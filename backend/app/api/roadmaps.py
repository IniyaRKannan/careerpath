from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.api.serializers import serialize_roadmap, serialize_roadmap_summary
from app.core.database import get_db
from app.core.security import get_optional_current_user
from app.models.roadmap import Milestone, Roadmap
from app.models.user import User
from app.schemas.roadmap import (
    MilestoneCreate,
    MilestoneResponse,
    MilestoneUpdate,
    RoadmapCreate,
    RoadmapResponse,
    RoadmapSummaryResponse,
    RoadmapUpdate,
)

router = APIRouter(prefix="/api", tags=["Roadmaps & Milestones"])


def _check_roadmap_access(roadmap: Roadmap, current_user: User | None) -> None:
    if roadmap.user_id is not None:
        if current_user is None or current_user.id != roadmap.user_id:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Not authorized to access this roadmap.",
            )


def _get_roadmap_or_404(
    roadmap_id: str,
    db: Session,
    current_user: User | None,
) -> Roadmap:
    roadmap = db.query(Roadmap).filter(Roadmap.id == roadmap_id).first()
    if roadmap is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Roadmap not found.",
        )
    _check_roadmap_access(roadmap, current_user)
    return roadmap


@router.get("/roadmaps", response_model=list[RoadmapSummaryResponse])
def list_roadmaps(
    db: Session = Depends(get_db),
    current_user: User | None = Depends(get_optional_current_user),
) -> list[RoadmapSummaryResponse]:
    query = db.query(Roadmap)
    if current_user is not None:
        query = query.filter(Roadmap.user_id == current_user.id)
    else:
        query = query.filter(Roadmap.user_id.is_(None))
    roadmaps = query.order_by(Roadmap.updated_at.desc()).all()
    return [serialize_roadmap_summary(r) for r in roadmaps]


@router.post(
    "/roadmaps",
    response_model=RoadmapResponse,
    status_code=status.HTTP_201_CREATED,
)
def create_roadmap(
    payload: RoadmapCreate,
    db: Session = Depends(get_db),
    current_user: User | None = Depends(get_optional_current_user),
) -> RoadmapResponse:
    roadmap = Roadmap(
        user_id=current_user.id if current_user is not None else None,
        title=payload.title.strip(),
        job_role_id=payload.job_role_id,
        resume_id=payload.resume_id,
    )
    db.add(roadmap)
    db.flush()

    for idx, item in enumerate(payload.milestones):
        is_completed = item.is_completed or item.status == "completed"
        status_value = "completed" if is_completed else item.status
        db.add(
            Milestone(
                roadmap_id=roadmap.id,
                phase_number=item.phase_number,
                phase_title=item.phase_title.strip(),
                title=item.title.strip(),
                description=item.description.strip(),
                estimated_duration=item.estimated_duration.strip(),
                status=status_value,
                is_completed=is_completed,
                sort_order=item.sort_order if item.sort_order else idx,
                completed_at=datetime.now(timezone.utc) if is_completed else None,
            )
        )

    db.commit()
    db.refresh(roadmap)
    return serialize_roadmap(roadmap)


@router.get("/roadmaps/{roadmap_id}", response_model=RoadmapResponse)
def get_roadmap(
    roadmap_id: str,
    db: Session = Depends(get_db),
    current_user: User | None = Depends(get_optional_current_user),
) -> RoadmapResponse:
    roadmap = _get_roadmap_or_404(roadmap_id, db, current_user)
    return serialize_roadmap(roadmap)


@router.patch("/roadmaps/{roadmap_id}", response_model=RoadmapResponse)
def update_roadmap(
    roadmap_id: str,
    payload: RoadmapUpdate,
    db: Session = Depends(get_db),
    current_user: User | None = Depends(get_optional_current_user),
) -> RoadmapResponse:
    roadmap = _get_roadmap_or_404(roadmap_id, db, current_user)
    roadmap.title = payload.title.strip()
    db.add(roadmap)
    db.commit()
    db.refresh(roadmap)
    return serialize_roadmap(roadmap)


@router.delete("/roadmaps/{roadmap_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_roadmap(
    roadmap_id: str,
    db: Session = Depends(get_db),
    current_user: User | None = Depends(get_optional_current_user),
) -> None:
    roadmap = _get_roadmap_or_404(roadmap_id, db, current_user)
    db.delete(roadmap)
    db.commit()


@router.post(
    "/roadmaps/{roadmap_id}/milestones",
    response_model=MilestoneResponse,
    status_code=status.HTTP_201_CREATED,
)
def add_milestone(
    roadmap_id: str,
    payload: MilestoneCreate,
    db: Session = Depends(get_db),
    current_user: User | None = Depends(get_optional_current_user),
) -> MilestoneResponse:
    roadmap = _get_roadmap_or_404(roadmap_id, db, current_user)
    is_completed = payload.is_completed or payload.status == "completed"
    status_value = "completed" if is_completed else payload.status

    milestone = Milestone(
        roadmap_id=roadmap.id,
        phase_number=payload.phase_number,
        phase_title=payload.phase_title.strip(),
        title=payload.title.strip(),
        description=payload.description.strip(),
        estimated_duration=payload.estimated_duration.strip(),
        status=status_value,
        is_completed=is_completed,
        sort_order=payload.sort_order,
        completed_at=datetime.now(timezone.utc) if is_completed else None,
    )
    db.add(milestone)
    db.commit()
    db.refresh(milestone)
    return MilestoneResponse.model_validate(milestone)


@router.patch("/milestones/{milestone_id}", response_model=MilestoneResponse)
def update_milestone(
    milestone_id: str,
    payload: MilestoneUpdate,
    db: Session = Depends(get_db),
    current_user: User | None = Depends(get_optional_current_user),
) -> MilestoneResponse:
    milestone = db.query(Milestone).filter(Milestone.id == milestone_id).first()
    if milestone is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Milestone not found.",
        )
    _check_roadmap_access(milestone.roadmap, current_user)

    if payload.phase_number is not None:
        milestone.phase_number = payload.phase_number
    if payload.phase_title is not None:
        milestone.phase_title = payload.phase_title.strip()
    if payload.title is not None:
        milestone.title = payload.title.strip()
    if payload.description is not None:
        milestone.description = payload.description.strip()
    if payload.estimated_duration is not None:
        milestone.estimated_duration = payload.estimated_duration.strip()
    if payload.sort_order is not None:
        milestone.sort_order = payload.sort_order

    if payload.status is not None:
        milestone.status = payload.status
        milestone.is_completed = payload.status == "completed"
        milestone.completed_at = (
            datetime.now(timezone.utc) if milestone.is_completed else None
        )
    elif payload.is_completed is not None:
        milestone.is_completed = payload.is_completed
        milestone.status = "completed" if payload.is_completed else "not_started"
        milestone.completed_at = (
            datetime.now(timezone.utc) if payload.is_completed else None
        )

    db.add(milestone)
    db.commit()
    db.refresh(milestone)
    return MilestoneResponse.model_validate(milestone)


@router.post("/milestones/{milestone_id}/complete", response_model=MilestoneResponse)
def mark_milestone_completed(
    milestone_id: str,
    db: Session = Depends(get_db),
    current_user: User | None = Depends(get_optional_current_user),
) -> MilestoneResponse:
    milestone = db.query(Milestone).filter(Milestone.id == milestone_id).first()
    if milestone is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Milestone not found.",
        )
    _check_roadmap_access(milestone.roadmap, current_user)

    milestone.status = "completed"
    milestone.is_completed = True
    milestone.completed_at = datetime.now(timezone.utc)
    db.add(milestone)
    db.commit()
    db.refresh(milestone)
    return MilestoneResponse.model_validate(milestone)


@router.delete("/milestones/{milestone_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_milestone(
    milestone_id: str,
    db: Session = Depends(get_db),
    current_user: User | None = Depends(get_optional_current_user),
) -> None:
    milestone = db.query(Milestone).filter(Milestone.id == milestone_id).first()
    if milestone is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Milestone not found.",
        )
    _check_roadmap_access(milestone.roadmap, current_user)
    db.delete(milestone)
    db.commit()
