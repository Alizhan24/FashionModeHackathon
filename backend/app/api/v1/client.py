"""
Client-facing API endpoints.

Prefix: `/api/v1/client`
Allowed role: **client**
"""

from __future__ import annotations

from typing import Annotated

from fastapi import APIRouter, Depends

from app.core.security import CurrentUser, Role, get_current_user, require_role
from app.schemas.order import OrderCreate, OrderOut, OrderBatchCreate
from app.schemas.product import ProductOut
from app.services.order_service import OrderService
from app.services.product_service import ProductService

router = APIRouter(
    prefix="/client",
    tags=["Client"],
)


ClientUser = Annotated[CurrentUser, Depends(require_role(Role.CLIENT))]


@router.get(
    "/products",
    response_model=list[ProductOut],
    summary="Product catalogue",
    description="Return the full product catalogue, sorted alphabetically.",
)
async def list_products() -> list[ProductOut]:
    service = ProductService()
    return await service.list_products()


@router.post(
    "/orders",
    response_model=OrderOut,
    status_code=201,
    summary="Create order",
    description=(
        "Place a new order. Validates product existence, "
        "calculates loyalty-point discount, and inserts the order row "
        "(triggering a Supabase Realtime event for the franchisee)."
    ),
)
async def create_order(
    payload: OrderCreate,
    user: ClientUser,
) -> OrderOut:
    service = OrderService()
    return await service.create_order(payload, user)


@router.post(
    "/orders/batch",
    response_model=list[OrderOut],
    status_code=201,
    summary="Create multiple orders",
    description="Place a batch of orders (e.g., from a shopping cart), distributing loyalty points.",
)
async def create_batch_orders(
    payload: OrderBatchCreate,
    user: ClientUser,
) -> list[OrderOut]:
    service = OrderService()
    return await service.create_batch_orders(payload, user)


@router.get(
    "/orders",
    response_model=list[OrderOut],
    summary="My orders",
    description="Return orders belonging to the authenticated client.",
)
async def my_orders(user: ClientUser) -> list[OrderOut]:
    service = OrderService()
    return await service.list_orders_for_client(user.id)


@router.get(
    "/profile",
    summary="Client profile",
    description="Return the current user's loyalty-point balance.",
)
async def client_profile(user: ClientUser) -> dict:
    from app.core.supabase_client import get_supabase_service_client

    db = get_supabase_service_client()
    row = (
        db.table("users")
        .select("loyalty_points")
        .eq("id", user.id)
        .maybe_single()
        .execute()
    )
    points = row.data["loyalty_points"] if row.data else 0
    return {"loyalty_points": points}

