"""
AVISHU Superapp MVP — Application entry-point.

Wires together middleware, exception handlers, and API routers.
Launch with:
    uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
"""

from __future__ import annotations

from contextlib import asynccontextmanager

from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from app.api.v1.router import api_v1_router
from app.core.config import get_settings
from app.core.exceptions import AppException

@asynccontextmanager
async def lifespan(application: FastAPI):
    """Startup / shutdown hooks.

    Currently used only to eagerly validate settings & warm up
    the Supabase client connections.
    """
    settings = get_settings()
    print(f"🚀 {settings.app_title} v{settings.app_version} starting…")
    print(f"   Supabase URL: {settings.supabase_url}")
    yield
    print("👋 Shutting down…")


def create_app() -> FastAPI:
    """Construct and configure the FastAPI application."""
    settings = get_settings()

    application = FastAPI(
        title=settings.app_title,
        version=settings.app_version,
        description=(
            "Backend API for the AVISHU fashion superapp MVP.\n\n"
            "**Roles**: client · franchisee · production\n\n"
            "Swagger UI: `/docs`  ·  ReDoc: `/redoc`"
        ),
        docs_url="/docs",
        redoc_url="/redoc",
        lifespan=lifespan,
    )

    application.add_middleware(
        CORSMiddleware,
        allow_origins=settings.cors_origins,
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )

    @application.exception_handler(AppException)
    async def app_exception_handler(
        _request: Request, exc: AppException
    ) -> JSONResponse:
        return JSONResponse(
            status_code=exc.status_code,
            content={"detail": exc.detail},
        )

    @application.exception_handler(Exception)
    async def unhandled_exception_handler(
        _request: Request, exc: Exception
    ) -> JSONResponse:
        import traceback
        traceback.print_exc()
        return JSONResponse(
            status_code=500,
            content={"detail": str(exc)},
        )

    application.include_router(api_v1_router)

    @application.get(
        "/health",
        tags=["System"],
        summary="Health check",
        include_in_schema=True,
    )
    async def health() -> dict:
        return {"status": "ok", "version": settings.app_version}

    return application


app = create_app()
