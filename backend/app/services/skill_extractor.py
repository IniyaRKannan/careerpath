import re

SKILL_TAXONOMY: dict[str, tuple[str, list[str]]] = {
    "Programming Languages": (
        "code",
        [
            "Python",
            "JavaScript",
            "TypeScript",
            "Java",
            "C++",
            "C#",
            "C",
            "Go",
            "Rust",
            "Dart",
            "Kotlin",
            "Swift",
            "R",
            "PHP",
            "Ruby",
            "Scala",
            "HTML",
            "CSS",
            "Bash",
        ],
    ),
    "Data & Databases": (
        "analytics",
        [
            "SQL",
            "PostgreSQL",
            "MySQL",
            "MongoDB",
            "Redis",
            "SQLite",
            "Pandas",
            "NumPy",
            "Statistics",
            "Excel",
            "Apache Spark",
            "ETL",
            "Data Warehousing",
            "Snowflake",
            "BigQuery",
        ],
    ),
    "AI & Machine Learning": (
        "hub",
        [
            "Machine Learning",
            "Deep Learning",
            "NLP",
            "LLMs",
            "RAG",
            "LangChain",
            "PyTorch",
            "TensorFlow",
            "Scikit-learn",
            "Hugging Face",
            "Transformers",
            "ChromaDB",
            "FAISS",
            "Pinecone",
            "Prompt Engineering",
            "MLOps",
            "Computer Vision",
        ],
    ),
    "Web & Backend Frameworks": (
        "dns",
        [
            "FastAPI",
            "Django",
            "Flask",
            "Node.js",
            "Express",
            "React",
            "Next.js",
            "Vue",
            "Angular",
            "Flutter",
            "REST APIs",
            "GraphQL",
            "SQLAlchemy",
            "Spring Boot",
            "Tailwind CSS",
        ],
    ),
    "Cloud, DevOps & Tools": (
        "cloud",
        [
            "AWS",
            "Azure",
            "GCP",
            "Docker",
            "Kubernetes",
            "Terraform",
            "CI/CD",
            "Git",
            "GitHub",
            "GitHub Actions",
            "Linux",
            "Nginx",
            "Prometheus",
            "Grafana",
            "Cloud Computing",
            "System Design",
            "Data Structures",
            "Algorithms",
        ],
    ),
    "Visualization & BI Tools": (
        "bar_chart",
        [
            "Power BI",
            "Tableau",
            "Matplotlib",
            "Seaborn",
            "Plotly",
            "Looker",
        ],
    ),
}

_EDUCATION_PATTERN = re.compile(
    r"(b\.?\s?s\.?|b\.?\s?tech|b\.?\s?e\.?|bachelor|m\.?\s?s\.?|m\.?\s?tech|master|ph\.?\s?d|diploma)"
    r"[^\n]{0,90}",
    re.IGNORECASE,
)

_EXPERIENCE_PATTERN = re.compile(
    r"(\d+\+?\s*(?:years?|yrs?|months?)\s+(?:of\s+)?(?:experience|intern(?:ship)?))"
    r"|([^\n]*(?:intern|engineer|developer|analyst|scientist)\b[^\n]{0,70})",
    re.IGNORECASE,
)


def _skill_regex(skill: str) -> re.Pattern[str]:
    escaped = re.escape(skill)
    if skill in {"C++", "C#", "C", "R"}:
        return re.compile(rf"(?<![A-Za-z0-9]){escaped}(?![A-Za-z0-9+#])", re.IGNORECASE)
    return re.compile(rf"\b{escaped}\b", re.IGNORECASE)


def extract_skills_by_category(text: str) -> tuple[list[dict], list[str]]:
    categories: list[dict] = []
    flat_skills: list[str] = []
    seen: set[str] = set()

    for category_name, (icon_key, skill_list) in SKILL_TAXONOMY.items():
        found: list[str] = []
        for skill in skill_list:
            if _skill_regex(skill).search(text):
                found.append(skill)
                key = skill.lower()
                if key not in seen:
                    seen.add(key)
                    flat_skills.append(skill)
        if found:
            categories.append(
                {
                    "name": category_name,
                    "icon_key": icon_key,
                    "skills": found,
                }
            )

    return categories, flat_skills


def extract_resume_overview(text: str) -> dict[str, str]:
    lines = [line.strip() for line in text.splitlines() if line.strip()]

    edu_match = _EDUCATION_PATTERN.search(text)
    education = edu_match.group(0).strip() if edu_match else "Not detected in resume"

    experience = "Not detected in resume"
    exp_match = _EXPERIENCE_PATTERN.search(text)
    if exp_match:
        experience = (exp_match.group(1) or exp_match.group(2) or "").strip()
        if len(experience) > 90:
            experience = experience[:87].rstrip() + "..."

    project_count = 0
    in_projects = False
    for line in lines:
        lower = line.lower()
        if re.match(r"^(selected\s+|key\s+|academic\s+|personal\s+)?projects?\s*:?$", lower):
            in_projects = True
            continue
        if in_projects and re.match(
            r"^(education|experience|skills|certifications|awards|summary|contact|languages)\s*:?$",
            lower,
        ):
            in_projects = False
            continue
        if in_projects and (line.startswith(("-", "•", "*")) or len(line) > 15):
            if line.startswith(("-", "•", "*")) or re.search(r"\b(github|built|developed|app|system|platform)\b", lower):
                project_count += 1

    if project_count > 0:
        capped = min(project_count, 10)
        suffix = "s" if capped != 1 else ""
        projects = f"{capped} Academic / Personal Project{suffix} detected"
    elif "project" in text.lower():
        projects = "Projects section detected"
    else:
        projects = "Not detected in resume"

    return {
        "education": education[:120],
        "experience": experience[:120],
        "projects": projects,
    }
