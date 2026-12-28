from pathlib import Path
import re
from typing import Any

import chromadb

from app.core.config import settings
from app.rag.embeddings import embed_query, embed_texts

COLLECTION_NAME = "industry_role_docs"


def _get_client() -> chromadb.PersistentClient:
    persist_dir = settings.chroma_persist_path
    persist_dir.mkdir(parents=True, exist_ok=True)
    return chromadb.PersistentClient(path=str(persist_dir))


def get_collection():
    client = _get_client()
    return client.get_or_create_collection(
        name=COLLECTION_NAME,
        metadata={"hnsw:space": "cosine"},
    )


def chunk_text(
    text: str,
    chunk_words: int = 450,
    overlap_words: int = 75,
) -> list[str]:
    words = text.split()
    if not words:
        return []
    if len(words) <= chunk_words:
        return [" ".join(words)]

    chunks: list[str] = []
    step = max(chunk_words - overlap_words, 1)
    start = 0
    while start < len(words):
        end = start + chunk_words
        chunks.append(" ".join(words[start:end]))
        if end >= len(words):
            break
        start += step
    return chunks


def _extract_section_title(chunk: str, fallback: str) -> str:
    match = re.search(r"^#{1,3}\s+(.+)$", chunk, re.MULTILINE)
    if match:
        return match.group(1).strip()[:120]
    return fallback


def index_industry_document(
    file_path: Path,
    role_slug: str,
    role_title: str,
) -> int:
    """Chunk, embed, and upsert a single industry doc into ChromaDB."""
    raw_text = file_path.read_text(encoding="utf-8", errors="ignore").strip()
    if not raw_text:
        return 0

    chunks = chunk_text(raw_text)
    ids = [
        f"{role_slug}__{file_path.stem}__chunk_{idx}"
        for idx in range(len(chunks))
    ]
    metadatas = [
        {
            "role_slug": role_slug,
            "role_title": role_title,
            "source_file": file_path.name,
            "section": _extract_section_title(chunk, role_title),
            "chunk_index": idx,
        }
        for idx, chunk in enumerate(chunks)
    ]
    embeddings = embed_texts(chunks)

    collection = get_collection()
    collection.upsert(
        ids=ids,
        documents=chunks,
        metadatas=metadatas,
        embeddings=embeddings,
    )
    return len(chunks)


def query_role_requirements(
    query_text: str,
    role_slug: str,
    top_k: int = 6,
) -> list[dict[str, Any]]:
    """Retrieve the most relevant industry requirement chunks for a role."""
    collection = get_collection()
    total_docs = collection.count()
    if total_docs == 0:
        return []

    query_embedding = embed_query(query_text)

    results = collection.query(
        query_embeddings=[query_embedding],
        n_results=min(top_k, total_docs),
        where={"role_slug": role_slug},
        include=["documents", "metadatas", "distances"],
    )

    documents = (results.get("documents") or [[]])[0]
    metadatas = (results.get("metadatas") or [[]])[0]
    distances = (results.get("distances") or [[]])[0]

    # Fallback to unfiltered semantic search if this role has no indexed chunks.
    if not documents:
        results = collection.query(
            query_embeddings=[query_embedding],
            n_results=min(top_k, total_docs),
            include=["documents", "metadatas", "distances"],
        )
        documents = (results.get("documents") or [[]])[0]
        metadatas = (results.get("metadatas") or [[]])[0]
        distances = (results.get("distances") or [[]])[0]

    items: list[dict[str, Any]] = []
    for doc, meta, dist in zip(documents, metadatas, distances):
        items.append(
            {
                "document": doc,
                "metadata": meta or {},
                "distance": float(dist) if dist is not None else None,
            }
        )
    return items
