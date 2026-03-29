"""
Franchisee API endpoints.

Prefix: `/api/v1/franchisee`
Allowed role: **franchisee**
"""

from __future__ import annotations

from typing import Annotated

from fastapi import APIRouter, Depends, Path

from app.core.security import CurrentUser, Role, require_role
from app.schemas.dashboard import DashboardMetrics
from app.schemas.order import OrderOut, OrderStatusUpdate, OrderUrgentUpdate
from app.services.dashboard_service import get_dashboard_metrics, Timeframe
from app.services.order_service import OrderService

router = APIRouter(
    prefix="/franchisee",
    tags=["Franchisee"],
)


FranchiseeUser = Annotated[CurrentUser, Depends(require_role(Role.FRANCHISEE))]


@router.get(
    "/dashboard/metrics",
    response_model=DashboardMetrics,
    summary="Dashboard KPIs",
    description=(
        "Return aggregated metrics for a timeframe (day, week, month, year): "
        "revenue, conversion rate, plan completion, and order-status breakdown."
    ),
)
async def dashboard_metrics(
    user: FranchiseeUser,
    timeframe: Timeframe = Timeframe.DAY,
) -> DashboardMetrics:
    return await get_dashboard_metrics(timeframe)


@router.get(
    "/orders",
    response_model=list[OrderOut],
    summary="All orders (Kanban)",
    description="Return every order for the Kanban board.",
)
async def list_all_orders(user: FranchiseeUser) -> list[OrderOut]:
    service = OrderService()
    return await service.list_all_orders()


@router.patch(
    "/orders/{order_id}/status",
    response_model=OrderOut,
    summary="Update order status",
    description=(
        "Advance order status from `created` → `accepted_by_franchisee` "
        "or `completed` → `delivered`."
    ),
)
async def update_order_status(
    payload: OrderStatusUpdate,
    user: FranchiseeUser,
    order_id: str = Path(..., description="UUID of the order to update"),
) -> OrderOut:
    service = OrderService()
    return await service.update_order_status(order_id, payload.status, user)


@router.patch(
    "/orders/{order_id}/urgent",
    response_model=OrderOut,
    summary="Update order urgency",
    description="Flag an order as urgent so production prioritizes it.",
)
async def update_order_urgency(
    payload: OrderUrgentUpdate,
    user: FranchiseeUser,
    order_id: str = Path(..., description="UUID of the order to update"),
) -> OrderOut:
    service = OrderService()
    return await service.update_order_urgency(order_id, payload.is_urgent)
