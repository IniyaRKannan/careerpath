"""Seed PostgreSQL job_roles and embed data/industry_docs/ into ChromaDB.

Run from backend/:
    python -m scripts.seed
"""

from pathlib import Path
import sys

BACKEND_DIR = Path(__file__).resolve().parents[1]
if str(BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(BACKEND_DIR))

from app.core.config import settings
from app.core.database import SessionLocal, init_db
from app.models.job_role import JobRole
from app.rag.vector_store import get_collection, index_industry_document

SEED_ROLES: list[dict] = [
    {
        "slug": "ai-engineer",
        "title": "AI Engineer",
        "description": (
            "Build and deploy intelligent systems powered by LLMs, RAG "
            "pipelines, and generative AI."
        ),
        "icon_key": "psychology",
        "doc_file": "ai_engineer.md",
        "core_skills": ["Python", "LLMs", "RAG", "Prompt Engineering", "FastAPI", "ChromaDB", "Docker", "SQL"],
        "in_demand_skills": ["Python", "RAG Pipelines", "LLM Evaluation", "FastAPI"],
        "popular_tools": ["ChromaDB", "PyTorch", "Docker", "Git"],
        "emerging_trends": ["AI Agents", "Multimodal RAG", "SLMs"],
    },
    {
        "slug": "data-scientist",
        "title": "Data Scientist",
        "description": (
            "Extract insights from complex datasets using statistical modeling "
            "and predictive analytics."
        ),
        "icon_key": "science",
        "doc_file": "data_scientist.md",
        "core_skills": ["Python", "SQL", "Statistics", "Pandas", "Scikit-learn", "Machine Learning", "Data Visualization"],
        "in_demand_skills": ["Python", "SQL", "Statistics", "Machine Learning"],
        "popular_tools": ["Pandas", "Scikit-learn", "Jupyter", "Power BI"],
        "emerging_trends": ["Explainable AI", "LLM-Assisted EDA", "Feature Stores"],
    },
    {
        "slug": "data-analyst",
        "title": "Data Analyst",
        "description": (
            "Transform raw data into clear dashboards, reports, and actionable "
            "business decisions."
        ),
        "icon_key": "bar_chart",
        "doc_file": "data_analyst.md",
        "core_skills": ["SQL", "Excel", "Power BI", "Tableau", "Python", "Statistics", "Data Storytelling"],
        "in_demand_skills": ["SQL", "Power BI", "Excel", "Statistics"],
        "popular_tools": ["Power BI", "Tableau", "PostgreSQL", "Pandas"],
        "emerging_trends": ["Analytics Engineering", "Semantic Layers", "AI-Assisted BI"],
    },
    {
        "slug": "machine-learning-engineer",
        "title": "Machine Learning Engineer",
        "description": (
            "Design, train, and scale production machine learning models and "
            "automated data pipelines."
        ),
        "icon_key": "hub",
        "doc_file": "machine_learning_engineer.md",
        "core_skills": ["Python", "Machine Learning", "Deep Learning", "PyTorch", "Docker", "Kubernetes", "MLOps", "Data Structures"],
        "in_demand_skills": ["Python", "PyTorch", "MLOps", "Docker"],
        "popular_tools": ["PyTorch", "MLflow", "Docker", "Kubernetes"],
        "emerging_trends": ["Model Quantization", "Inference Optimization", "Continuous Eval"],
    },
    {
        "slug": "software-developer",
        "title": "Software Developer",
        "description": (
            "Build reliable, maintainable applications across desktop, mobile, "
            "and web platforms."
        ),
        "icon_key": "code",
        "doc_file": "software_developer.md",
        "core_skills": ["Python", "Java", "Data Structures", "Algorithms", "SQL", "Git", "System Design", "REST APIs"],
        "in_demand_skills": ["Data Structures", "SQL", "REST APIs", "System Design"],
        "popular_tools": ["Git", "Docker", "PostgreSQL", "GitHub Actions"],
        "emerging_trends": ["AI-Assisted Coding", "Typed APIs", "Cloud-Native Apps"],
    },
    {
        "slug": "backend-developer",
        "title": "Backend Developer",
        "description": (
            "Architect APIs, databases, and server-side services that power "
            "scalable applications."
        ),
        "icon_key": "dns",
        "doc_file": "backend_developer.md",
        "core_skills": ["Python", "FastAPI", "SQL", "PostgreSQL", "REST APIs", "Docker", "Redis", "System Design"],
        "in_demand_skills": ["Python", "PostgreSQL", "REST APIs", "System Design"],
        "popular_tools": ["FastAPI", "SQLAlchemy", "Docker", "Redis"],
        "emerging_trends": ["Async APIs", "OpenTelemetry", "AI Backend Services"],
    },
    {
        "slug": "frontend-developer",
        "title": "Frontend Developer",
        "description": (
            "Craft responsive, accessible, and interactive user interfaces for "
            "modern web applications."
        ),
        "icon_key": "web",
        "doc_file": "frontend_developer.md",
        "core_skills": ["HTML", "CSS", "JavaScript", "TypeScript", "React", "Flutter", "REST APIs", "Git"],
        "in_demand_skills": ["TypeScript", "React", "Responsive Design", "Accessibility"],
        "popular_tools": ["React", "Next.js", "Flutter", "Figma"],
        "emerging_trends": ["Streaming UI", "Design Tokens", "Cross-Platform Web"],
    },
    {
        "slug": "cloud-engineer",
        "title": "Cloud Engineer",
        "description": (
            "Design, automate, and manage resilient cloud infrastructure and "
            "deployment pipelines."
        ),
        "icon_key": "cloud",
        "doc_file": "cloud_engineer.md",
        "core_skills": ["AWS", "Linux", "Docker", "Kubernetes", "Terraform", "CI/CD", "Networking", "Python"],
        "in_demand_skills": ["Cloud Computing", "Docker", "Kubernetes", "Terraform"],
        "popular_tools": ["AWS", "Terraform", "Kubernetes", "GitHub Actions"],
        "emerging_trends": ["Platform Engineering", "FinOps", "Zero-Trust Security"],
    },
]


def seed_job_roles() -> dict[str, JobRole]:
    db = SessionLocal()
    roles_by_slug: dict[str, JobRole] = {}
    try:
        for entry in SEED_ROLES:
            role = db.query(JobRole).filter(JobRole.slug == entry["slug"]).first()
            if role is None:
                role = JobRole(
                    slug=entry["slug"],
                    title=entry["title"],
                    description=entry["description"],
                    icon_key=entry["icon_key"],
                    core_skills=entry["core_skills"],
                    in_demand_skills=entry["in_demand_skills"],
                    popular_tools=entry["popular_tools"],
                    emerging_trends=entry["emerging_trends"],
                )
                db.add(role)
            else:
                role.title = entry["title"]
                role.description = entry["description"]
                role.icon_key = entry["icon_key"]
                role.core_skills = entry["core_skills"]
                role.in_demand_skills = entry["in_demand_skills"]
                role.popular_tools = entry["popular_tools"]
                role.emerging_trends = entry["emerging_trends"]
            db.flush()
            roles_by_slug[role.slug] = role
        db.commit()
        print(f"Seeded {len(roles_by_slug)} job roles into PostgreSQL.")
        return roles_by_slug
    finally:
        db.close()


def _infer_role_from_filename(
    file_path: Path,
    roles_by_slug: dict[str, JobRole],
) -> tuple[str, str]:
    normalized = file_path.stem.lower().replace("_", "-")
    if normalized in roles_by_slug:
        role = roles_by_slug[normalized]
        return role.slug, role.title
    for slug, role in roles_by_slug.items():
        if slug in normalized or normalized in slug:
            return role.slug, role.title
    title = file_path.stem.replace("_", " ").replace("-", " ").title()
    return normalized, title


def seed_chroma_docs(roles_by_slug: dict[str, JobRole]) -> None:
    docs_dir = settings.industry_docs_dir
    docs_dir.mkdir(parents=True, exist_ok=True)

    doc_files = sorted(
        path
        for path in docs_dir.iterdir()
        if path.is_file() and path.suffix.lower() in {".md", ".txt"}
    )
    if not doc_files:
        print(f"No .md or .txt documents found in {docs_dir}.")
        return

    total_chunks = 0
    for doc_path in doc_files:
        role_slug, role_title = _infer_role_from_filename(doc_path, roles_by_slug)
        count = index_industry_document(
            file_path=doc_path,
            role_slug=role_slug,
            role_title=role_title,
        )
        total_chunks += count
        print(f"  Indexed {doc_path.name} -> {role_slug} ({count} chunks)")

    collection = get_collection()
    print(
        f"ChromaDB seeding complete: {total_chunks} chunks upserted "
        f"(collection total: {collection.count()})."
    )


def main() -> None:
    print("Initializing database tables...")
    init_db()
    roles_by_slug = seed_job_roles()
    print(f"Embedding industry docs from: {settings.industry_docs_dir}")
    seed_chroma_docs(roles_by_slug)


if __name__ == "__main__":
    main()
