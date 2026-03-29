"""
Service for computing franchisee dashboard analytics.

Uses the Supabase service-role client for unrestricted data access
(bypasses RLS) to aggregate KPIs across all orders for a given franchisee.
"""

from __future__ import annotations

from enum import StrEnum
from datetime import datetime, timezone, timedelta

from ..core.config import get_settings
from ..schemas.dashboard import DashboardMetrics

from supabase import create_client


DAILY_TARGET = 10  # configurable daily order target for plan tracking

class Timeframe(StrEnum):
    DAY = "day"
    WEEK = "week"
    MONTH = "month"
    YEAR = "year"


async def get_dashboard_metrics(timeframe: Timeframe = Timeframe.DAY) -> DashboardMetrics:
    """
    Compute aggregated metrics for the franchisee dashboard.
    """
    settings = get_settings()
    client = create_client(settings.supabase_url, settings.supabase_service_role_key)

    now = datetime.now(timezone.utc)
    if timeframe == Timeframe.DAY:
        start_date = now.date().isoformat()
        target = DAILY_TARGET
    elif timeframe == Timeframe.WEEK:
        start_date = (now - timedelta(days=now.weekday())).date().isoformat()
        target = DAILY_TARGET * 7
    elif timeframe == Timeframe.MONTH:
        start_date = now.replace(day=1).date().isoformat()
        target = DAILY_TARGET * 30
    else:  # YEAR
        start_date = now.replace(month=1, day=1).date().isoformat()
        target = DAILY_TARGET * 365

    response = (
        client.table("orders")
        .select("id, status, total_price, created_at")
        .gte("created_at", start_date)
        .execute()
    )
    orders = response.data or []

    total = len(orders)
    created = sum(1 for o in orders if o["status"] == "created")
    accepted = sum(1 for o in orders if o["status"] == "accepted_by_franchisee")
    in_prod = sum(1 for o in orders if o["status"] == "in_production")
    completed = sum(1 for o in orders if o["status"] in ["completed", "delivered"])
    delivered = sum(1 for o in orders if o["status"] == "delivered")

    revenue = sum(
        float(o.get("total_price") or 0)
        for o in orders
        if o["status"] in ["completed", "delivered"]
    )

    total_revenue = sum(float(o.get("total_price") or 0) for o in orders)

    conversion = completed / total if total > 0 else 0.0
    plan = completed / target if target > 0 else 0.0

    average_ticket = total_revenue / total if total > 0 else 0.0

    return DashboardMetrics(
        revenue_today=total_revenue,
        orders_today=total,
        orders_completed_today=completed,
        conversion_rate=round(conversion, 4),
        plan_completion=round(plan, 4),
        orders_created=created,
        orders_accepted=accepted,
        orders_in_production=in_prod,
        average_ticket=round(average_ticket, 2),
        units_sold=delivered,
    )
