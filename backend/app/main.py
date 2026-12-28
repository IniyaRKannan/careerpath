
from fastapi import FastAPI, UploadFile, File, HTTPException

app = FastAPI(
    title="CareerPath AI",
    description="AI-powered career guidance and skill gap analysis platform",
    version="1.0.0"
)

@app.get("/")
def home():
    return {
        "message": "Welcome to CareerPath AI Backend!",
        "status": "Running successfully"
    }


@app.post("/upload-resume")
async def upload_resume(file: UploadFile = File(...)):

    allowed_extensions = [".pdf", ".docx"]

    filename = file.filename or ""
    extension = filename.lower().rsplit(".", 1)[-1] if "." in filename else ""

    if f".{extension}" not in allowed_extensions:
        raise HTTPException(
            status_code=400,
            detail="Only PDF and DOCX files are allowed."
        )

    content = await file.read()

    if not content:
        raise HTTPException(
            status_code=400,
            detail="The uploaded file is empty."
        )

    return {
        "message": "Resume received successfully!",
        "filename": filename,
        "file_size": len(content),
        "status": "Upload successful"
    }
