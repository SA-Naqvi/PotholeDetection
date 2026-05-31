"""FastAPI application entry point for the mobile backend."""
from __future__ import annotations

import logging
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from .config import settings
from .files import store
from .models import registry
from .routers import health, infer

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(name)s %(message)s",
)


@asynccontextmanager
async def lifespan(app: FastAPI):
    registry.load_all()
    yield
    store.gc()


app = FastAPI(
    title="Pothole Detection — Mobile API",
    version="1.0.0",
    description=(
        "Backend for the Flutter pothole detection app. "
        "POST /api/infer with an image to get detection results."
    ),
    docs_url="/api/docs",
    openapi_url="/api/openapi.json",
    lifespan=lifespan,
)

# Wide-open CORS so any mobile device on the LAN can reach the server.
# Tighten cors_origins in production by setting CORS_ORIGINS env var.
_origins = settings.cors_origins
_kwargs: dict = dict(
    allow_credentials=False,
    allow_methods=["GET", "POST", "OPTIONS"],
    allow_headers=["*"],
)
if "*" in _origins:
    _kwargs["allow_origins"] = ["*"]
else:
    _kwargs["allow_origins"] = _origins
app.add_middleware(CORSMiddleware, **_kwargs)

app.include_router(health.router)
app.include_router(infer.router)


@app.get("/")
def root() -> dict[str, str]:
    return {
        "name": "Pothole Detection Mobile API",
        "version": "1.0.0",
        "docs": "/api/docs",
        "infer": "POST /api/infer",
        "health": "GET /api/health",
        "models": "GET /api/models",
    }
