"""
V1 API aggregation router.

Collects all domain routers under `/api/v1`.
"""

from fastapi import APIRouter

from app.api.v1.client import router as client_router
from app.api.v1.franchisee import router as franchisee_router
from app.api.v1.production import router as production_router

api_v1_router = APIRouter(prefix="/api/v1")

api_v1_router.include_router(client_router)
api_v1_router.include_router(franchisee_router)
api_v1_router.include_router(production_router)
