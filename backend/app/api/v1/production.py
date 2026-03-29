"""
Production-team API endpoints.

Prefix: `/api/v1/production`
Allowed role: **production**
"""

from __future__ import annotations

from typing import Annotated

from fastapi import APIRouter, Depends, Path

from app.core.security import CurrentUser, Role, require_role
from app.schemas.order import OrderOut, OrderStatusUpdate
from app.services.order_service import OrderService

router = APIRouter(
    prefix="/production",
    tags=["Production"],
)


ProductionUser = Annotated[CurrentUser, Depends(require_role(Role.PRODUCTION))]


@router.get(
    "/orders",
    response_model=list[OrderOut],
    summary="Production queue",
    description=(
        "Return orders with status `accepted_by_franchisee` or `in_production`."
    ),
)
async def production_orders(user: ProductionUser) -> list[OrderOut]:
    service = OrderService()
    return await service.list_production_orders()


@router.patch(
    "/orders/{order_id}/status",
    response_model=OrderOut,
    summary="Advance order status",
    description=(
        "Move an order to `in_production` or `completed`. "
        "Setting `completed` triggers a Realtime event for the client."
    ),
)
async def update_order_status(
    payload: OrderStatusUpdate,
    user: ProductionUser,
    order_id: str = Path(..., description="UUID of the order to update"),
) -> OrderOut:
    service = OrderService()
    return await service.update_order_status(order_id, payload.status, user)
