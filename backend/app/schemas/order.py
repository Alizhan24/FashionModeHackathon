"""
Pydantic schemas for the **Orders** domain.
"""

from __future__ import annotations

from datetime import datetime
from enum import StrEnum
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field


class OrderStatus(StrEnum):
    CREATED = "created"
    ACCEPTED_BY_FRANCHISEE = "accepted_by_franchisee"
    IN_PRODUCTION = "in_production"
    COMPLETED = "completed"
    DELIVERED = "delivered"


ORDER_STATUS_TRANSITIONS: dict[OrderStatus, set[OrderStatus]] = {
    OrderStatus.CREATED: {OrderStatus.ACCEPTED_BY_FRANCHISEE},
    OrderStatus.ACCEPTED_BY_FRANCHISEE: {OrderStatus.IN_PRODUCTION},
    OrderStatus.IN_PRODUCTION: {OrderStatus.COMPLETED},
    OrderStatus.COMPLETED: {OrderStatus.DELIVERED},
    OrderStatus.DELIVERED: set(),  # terminal state
}


class OrderCreate(BaseModel):
    """Payload for creating a new order (client-facing)."""

    product_id: UUID
    use_loyalty_points: int = Field(
        default=0,
        ge=0,
        description="Amount of loyalty points the client wishes to redeem.",
    )
    ready_date: datetime | None = Field(
        default=None,
        description="Desired ready date for pre-order items.",
    )
    selected_size: str | None = Field(
        default=None,
        description="Selected size of the product, if applicable.",
    )


class OrderBatchCreate(BaseModel):
    items: list[OrderCreate]
    use_loyalty_points_total: int = Field(
        default=0,
        ge=0,
        description="Total loyalty points to spread across this cart.",
    )


class OrderStatusUpdate(BaseModel):

    """Payload for advancing order status (franchisee / production)."""

    status: OrderStatus


class OrderUrgentUpdate(BaseModel):
    """Payload for escalating an order to urgent (franchisee)."""

    is_urgent: bool


class OrderOut(BaseModel):
    """Full order representation returned to API consumers."""

    model_config = ConfigDict(from_attributes=True)

    id: UUID
    client_id: UUID
    product_id: UUID
    status: OrderStatus
    ready_date: datetime | None = None
    created_at: datetime
    is_urgent: bool = False
    selected_size: str | None = None

    product_name: str | None = None
    product_image_url: str | None = None
    product_category: str | None = None
    total_price: float | None = None
