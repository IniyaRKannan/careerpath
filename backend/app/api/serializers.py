from collections import defaultdict

from app.models.roadmap import Milestone, Roadmap
from app.schemas.roadmap import (
    MilestoneResponse,
    RoadmapPhaseSchema,
    RoadmapResponse,
    RoadmapSummaryResponse,
)

_PHASE_ICON_KEYS = {
    1: "code",
    2: "storage",
    3: "cloud_queue",
    4: "workspace_premium",
}


def compute_roadmap_progress(
    milestones: list[Milestone],
) -> tuple[int, int, float, Milestone | None, str | None]:
    total = len(milestones)
    completed = sum(1 for m in milestones if m.is_completed or m.status == "completed")
    progress = round(completed / total, 4) if total > 0 else 0.0

    next_milestone = next(
        (m for m in milestones if m.status == "in_progress" and not m.is_completed),
        None,
    )
    if next_milestone is None:
        next_milestone = next(
            (m for m in milestones if not m.is_completed and m.status != "completed"),
            None,
        )

    current_phase = (
        f"Phase {next_milestone.phase_number} – {next_milestone.phase_title}"
        if next_milestone is not None
        else (
            f"Phase {milestones[-1].phase_number} – {milestones[-1].phase_title}"
            if milestones
            else None
        )
    )
    return completed, total, progress, next_milestone, current_phase


def serialize_roadmap(roadmap: Roadmap) -> RoadmapResponse:
    sorted_milestones = sorted(
        roadmap.milestones,
        key=lambda m: (m.phase_number, m.sort_order, m.created_at),
    )
    completed, total, progress, next_milestone, current_phase = (
        compute_roadmap_progress(sorted_milestones)
    )

    grouped: dict[int, tuple[str, list[MilestoneResponse]]] = {}
    phase_buckets: dict[int, list[MilestoneResponse]] = defaultdict(list)
    phase_titles: dict[int, str] = {}

    for m in sorted_milestones:
        phase_titles.setdefault(m.phase_number, m.phase_title)
        phase_buckets[m.phase_number].append(MilestoneResponse.model_validate(m))

    for phase_num in sorted(phase_buckets.keys()):
        grouped[phase_num] = (phase_titles[phase_num], phase_buckets[phase_num])

    phases = [
        RoadmapPhaseSchema(
            phase_number=phase_num,
            title=title,
            icon_key=_PHASE_ICON_KEYS.get(phase_num, "code"),
            milestones=items,
        )
        for phase_num, (title, items) in grouped.items()
    ]

    return RoadmapResponse(
        id=roadmap.id,
        title=roadmap.title,
        analysis_id=roadmap.analysis_id,
        job_role_id=roadmap.job_role_id,
        resume_id=roadmap.resume_id,
        target_role=roadmap.job_role.title if roadmap.job_role else None,
        resume_filename=roadmap.resume.filename if roadmap.resume else None,
        completed_count=completed,
        total_count=total,
        progress=progress,
        current_phase=current_phase,
        next_recommended=(
            MilestoneResponse.model_validate(next_milestone)
            if next_milestone is not None
            else None
        ),
        phases=phases,
        created_at=roadmap.created_at,
        updated_at=roadmap.updated_at,
    )


def serialize_roadmap_summary(roadmap: Roadmap) -> RoadmapSummaryResponse:
    completed, total, progress, _, _ = compute_roadmap_progress(roadmap.milestones)
    return RoadmapSummaryResponse(
        id=roadmap.id,
        title=roadmap.title,
        target_role=roadmap.job_role.title if roadmap.job_role else None,
        resume_filename=roadmap.resume.filename if roadmap.resume else None,
        completed_count=completed,
        total_count=total,
        progress=progress,
        created_at=roadmap.created_at,
        updated_at=roadmap.updated_at,
    )
