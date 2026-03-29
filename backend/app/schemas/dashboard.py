"""
Pydantic schemas for the **Dashboard** domain (franchisee analytics).
"""

from __future__ import annotations

from pydantic import BaseModel


class DashboardMetrics(BaseModel):
    """Aggregated metrics for the franchisee dashboard."""

    revenue_today: float = 0.0
    orders_today: int = 0
    orders_completed_today: int = 0
    conversion_rate: float = 0.0      # completed / total, 0-1
    plan_completion: float = 0.0      # completed / daily target, 0-1

    orders_created: int = 0
    orders_accepted: int = 0
    orders_in_production: int = 0

    average_ticket: float = 0.0
    units_sold: int = 0


class ProductPerformance(BaseModel):
    """Per-product sales performance insight."""
    product_name: str
    units_sold: int = 0
    total_revenue: float = 0.0


class ExtendedDashboardResponse(DashboardMetrics):
    """Full response including product breakdown."""
    product_performance: list[ProductPerformance] = []
