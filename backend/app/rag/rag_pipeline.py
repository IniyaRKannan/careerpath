import json
import re
from typing import Any

from fastapi import HTTPException, status
from google import genai
from google.genai import types

from app.core.config import settings
from app.models.job_role import JobRole
from app.rag.vector_store import query_role_requirements


def _strip_json_fences(raw_text: str) -> str:
    text = raw_text.strip()
    match = re.match(r"^```(?:json)?\s*(.*?)\s*```$", text, re.DOTALL | re.IGNORECASE)
    if match:
        return match.group(1).strip()
    return text


def _clamp_level(value: Any, default: float = 0.0) -> float:
    try:
        num = float(value)
    except (TypeError, ValueError):
        return default
    return round(max(0.0, min(1.0, num)), 2)


def _build_prompt(
    role: JobRole,
    resume_text: str,
    extracted_skills: list[str],
    context_chunks: list[dict[str, Any]],
) -> str:
    if context_chunks:
        context_block = "\n\n---\n\n".join(
            f"[Source: {chunk['metadata'].get('source_file', 'industry_doc')} | "
            f"Section: {chunk['metadata'].get('section', role.title)}]\n{chunk['document']}"
            for chunk in context_chunks
        )
    else:
        context_block = (
            f"Role Title: {role.title}\n"
            f"Description: {role.description}\n"
            f"Core Skills: {', '.join(role.core_skills or [])}\n"
            f"In-Demand Skills: {', '.join(role.in_demand_skills or [])}\n"
            f"Popular Tools: {', '.join(role.popular_tools or [])}\n"
            f"Emerging Trends: {', '.join(role.emerging_trends or [])}"
        )

    skills_str = ", ".join(extracted_skills) if extracted_skills else "None pre-extracted"

    return f"""
You are CareerPath AI, an expert technical career advisor.
Compare the candidate's resume against the retrieved industry requirements for the target role "{role.title}".

RETRIEVED INDUSTRY REQUIREMENTS (ChromaDB RAG Context):
{context_block}

PRE-EXTRACTED CANDIDATE SKILLS:
{skills_str}

CANDIDATE RESUME TEXT:
{resume_text[:12000]}

Return a single valid JSON object matching this EXACT schema (no markdown, no commentary outside JSON):
{{
  "match_score": 0.62,
  "overview": {{
    "education": "Concise degree/school summary from the resume",
    "experience": "Concise experience summary from the resume",
    "projects": "Concise count/summary of projects from the resume"
  }},
  "skill_categories": [
    {{
      "name": "Programming Languages",
      "icon_key": "code",
      "skills": ["Python", "SQL"]
    }}
  ],
  "matched_skills": ["Skills the candidate clearly demonstrates at or near target proficiency"],
  "improve_skills": ["Skills the candidate mentions or partially has that need deeper proficiency"],
  "missing_skills": ["Important target-role skills absent from the candidate's resume"],
  "skill_items": [
    {{
      "name": "Python",
      "category": "have",
      "current_level": 0.85,
      "required_level": 0.85,
      "note": "Brief evidence-based explanation"
    }}
  ],
  "industry_insights": {{
    "in_demand_skills": ["4 concise in-demand skills for this role"],
    "popular_tools": ["4 concise tools/frameworks for this role"],
    "emerging_trends": ["3 concise emerging trends for this role"]
  }},
  "roadmap_phases": [
    {{
      "phase_number": 1,
      "title": "Programming Foundations",
      "icon_key": "code",
      "milestones": [
        {{
          "title": "Short actionable topic title",
          "description": "1-2 sentence practical description tailored to the candidate's gaps",
          "estimated_duration": "Est. 2 weeks",
          "status": "in_progress"
        }}
      ]
    }}
  ]
}}

Rules:
- All levels (`match_score`, `current_level`, `required_level`) must be floats between 0.0 and 1.0.
- `skill_items[].category` must be strictly one of: "have", "improve", "missing".
- `skill_categories[].icon_key` must be one of: "code", "analytics", "hub", "bar_chart", "dns", "cloud".
- Provide 4 `roadmap_phases` numbered 1 to 4, with 3 to 4 personalized `milestones` each.
- Mark only the single first recommended milestone as "in_progress" and all others as "not_started".
- `roadmap_phases[].icon_key` must be one of: "code", "storage", "cloud_queue", "workspace_premium".
- Prioritize the candidate's actual `improve_skills` and `missing_skills` in the roadmap.
- Base all statements strictly on the resume text and retrieved industry context.
""".strip()


def _normalize_result(
    parsed: dict[str, Any],
    role: JobRole,
    fallback_overview: dict[str, str],
    fallback_categories: list[dict],
) -> dict[str, Any]:
    matched = [str(s).strip() for s in parsed.get("matched_skills", []) if str(s).strip()]
    improve = [str(s).strip() for s in parsed.get("improve_skills", []) if str(s).strip()]
    missing = [str(s).strip() for s in parsed.get("missing_skills", []) if str(s).strip()]

    raw_items = parsed.get("skill_items", [])
    skill_items: list[dict[str, Any]] = []
    for item in raw_items:
        if not isinstance(item, dict) or not item.get("name"):
            continue
        category = str(item.get("category", "missing")).lower()
        if category not in {"have", "improve", "missing"}:
            category = "missing"
        skill_items.append(
            {
                "name": str(item["name"]).strip(),
                "category": category,
                "current_level": _clamp_level(item.get("current_level"), 0.0),
                "required_level": _clamp_level(item.get("required_level"), 0.75),
                "note": str(item.get("note", "")).strip(),
            }
        )

    # Ensure matched/improve/missing lists stay populated if Gemini returned only skill_items.
    if not matched and skill_items:
        matched = [i["name"] for i in skill_items if i["category"] == "have"]
    if not improve and skill_items:
        improve = [i["name"] for i in skill_items if i["category"] == "improve"]
    if not missing and skill_items:
        missing = [i["name"] for i in skill_items if i["category"] == "missing"]

    overview = parsed.get("overview") if isinstance(parsed.get("overview"), dict) else {}
    normalized_overview = {
        "education": str(overview.get("education") or fallback_overview.get("education", "Not detected in resume")),
        "experience": str(overview.get("experience") or fallback_overview.get("experience", "Not detected in resume")),
        "projects": str(overview.get("projects") or fallback_overview.get("projects", "Not detected in resume")),
    }

    raw_categories = parsed.get("skill_categories")
    skill_categories: list[dict[str, Any]] = []
    if isinstance(raw_categories, list):
        for cat in raw_categories:
            if not isinstance(cat, dict) or not cat.get("name"):
                continue
            skills = [str(s).strip() for s in cat.get("skills", []) if str(s).strip()]
            if skills:
                skill_categories.append(
                    {
                        "name": str(cat["name"]).strip(),
                        "icon_key": str(cat.get("icon_key", "code")).strip(),
                        "skills": skills,
                    }
                )
    if not skill_categories:
        skill_categories = fallback_categories

    raw_insights = parsed.get("industry_insights") if isinstance(parsed.get("industry_insights"), dict) else {}
    industry_insights = {
        "in_demand_skills": [str(s) for s in (raw_insights.get("in_demand_skills") or role.in_demand_skills or role.core_skills[:4])],
        "popular_tools": [str(s) for s in (raw_insights.get("popular_tools") or role.popular_tools or [])],
        "emerging_trends": [str(s) for s in (raw_insights.get("emerging_trends") or role.emerging_trends or [])],
    }

    raw_phases = parsed.get("roadmap_phases")
    phases: list[dict[str, Any]] = []
    if isinstance(raw_phases, list):
        for p_idx, phase in enumerate(raw_phases, start=1):
            if not isinstance(phase, dict):
                continue
            phase_number = int(phase.get("phase_number") or p_idx)
            phase_title = str(phase.get("title") or f"Phase {phase_number}").strip()
            icon_key = str(phase.get("icon_key") or "code").strip()
            milestones: list[dict[str, Any]] = []
            for m_idx, milestone in enumerate(phase.get("milestones", [])):
                if not isinstance(milestone, dict) or not milestone.get("title"):
                    continue
                m_status = str(milestone.get("status", "not_started")).lower()
                if m_status not in {"not_started", "in_progress", "completed"}:
                    m_status = "not_started"
                milestones.append(
                    {
                        "title": str(milestone["title"]).strip(),
                        "description": str(milestone.get("description", "")).strip(),
                        "estimated_duration": str(
                            milestone.get("estimated_duration") or "Est. 2 weeks"
                        ).strip(),
                        "status": m_status,
                        "sort_order": m_idx,
                    }
                )
            if milestones:
                phases.append(
                    {
                        "phase_number": phase_number,
                        "title": phase_title,
                        "icon_key": icon_key,
                        "milestones": milestones,
                    }
                )

    return {
        "match_score": _clamp_level(parsed.get("match_score"), 0.5),
        "overview": normalized_overview,
        "skill_categories": skill_categories,
        "matched_skills": matched,
        "improve_skills": improve,
        "missing_skills": missing,
        "skill_items": skill_items,
        "industry_insights": industry_insights,
        "roadmap_phases": phases,
    }


def run_rag_analysis(
    role: JobRole,
    resume_text: str,
    extracted_skills: list[str],
    fallback_overview: dict[str, str],
    fallback_categories: list[dict],
) -> dict[str, Any]:
    """Retrieve target role requirements from ChromaDB and analyze via Gemini."""
    if not settings.GEMINI_API_KEY or settings.GEMINI_API_KEY == "your-gemini-api-key-here":
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail=(
                "GEMINI_API_KEY is not configured in backend/.env. "
                "Add a valid Gemini API key and restart the backend server."
            ),
        )

    query_text = (
        f"Required skills, tools, frameworks, and career roadmap for {role.title}. "
        f"Candidate skills: {', '.join(extracted_skills)}."
    )
    try:
        context_chunks = query_role_requirements(
            query_text=query_text,
            role_slug=role.slug,
            top_k=6,
        )
    except Exception:
        # Proceed with seeded PostgreSQL role metadata if ChromaDB has not been seeded yet.
        context_chunks = []

    prompt = _build_prompt(
        role=role,
        resume_text=resume_text,
        extracted_skills=extracted_skills,
        context_chunks=context_chunks,
    )

    try:
        client = genai.Client(api_key=settings.GEMINI_API_KEY)
        response = client.models.generate_content(
            model=settings.GEMINI_MODEL,
            contents=prompt,
            config=types.GenerateContentConfig(
                response_mime_type="application/json",
                temperature=0.2,
            ),
        )
        raw_output = response.text or ""
    except Exception as exc:
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail=f"Gemini API request failed: {exc}",
        ) from exc

    try:
        parsed = json.loads(_strip_json_fences(raw_output))
        if not isinstance(parsed, dict):
            raise ValueError("Model response was not a JSON object.")
    except (json.JSONDecodeError, ValueError) as exc:
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail=f"Gemini returned invalid structured JSON: {exc}",
        ) from exc

    result = _normalize_result(
        parsed=parsed,
        role=role,
        fallback_overview=fallback_overview,
        fallback_categories=fallback_categories,
    )
    result["retrieved_context"] = [
        {
            "source_file": c["metadata"].get("source_file", "industry_doc"),
            "section": c["metadata"].get("section", role.title),
            "distance": c.get("distance"),
        }
        for c in context_chunks
    ]
    return result
