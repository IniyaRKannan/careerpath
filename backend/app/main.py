from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api import analyze, auth, resumes, roadmaps, roles
from app.core.database import init_db


@asynccontextmanager
async def lifespan(_app: FastAPI):
    init_db()
    yield


app = FastAPI(
    title="CareerPath AI API",
    description=(
        "RAG-powered career guidance backend for resume analysis, "
        "skill-gap identification, and personalized learning roadmaps."
    ),
    version="1.0.0",
    lifespan=lifespan,
)

# Allow Flutter Web (random localhost/127.0.0.1 ports) and local dev clients.
app.add_middleware(
    CORSMiddleware,
    allow_origin_regex=r"^https?://(localhost|127\.0\.0\.1)(:\d+)?$",
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/api/health", tags=["Health"])
def health_check() -> dict[str, str]:
    return {"status": "ok"}


app.include_router(auth.router)
app.include_router(roles.router)
app.include_router(resumes.router)
app.include_router(analyze.router)
app.include_router(roadmaps.router)
