"""
Order lifecycle service.

Handles creation, status transitions, and loyalty-point accounting.
Every mutation uses the **service-role** client so RLS does not interfere
with cross-table business logic (e.g. reading + updating `users.loyalty_points`
while inserting into `orders`).
"""

from __future__ import annotations

import uuid
from datetime import datetime, timezone

from supabase import Client

from app.core.exceptions import BadRequestError, ConflictError, ForbiddenError, NotFoundError
from app.core.security import CurrentUser, Role
from app.core.supabase_client import get_supabase_service_client
from app.schemas.order import (
    ORDER_STATUS_TRANSITIONS,
    OrderCreate,
    OrderBatchCreate,
    OrderOut,
    OrderStatus,
)
from app.services.product_service import ProductService

LOYALTY_POINTS_PER_ORDER = 10
LOYALTY_POINT_VALUE = 1.0


class OrderService:
    """All order-related business logic."""

    def __init__(self, db: Client | None = None) -> None:
        self._db = db or get_supabase_service_client()
        self._products = ProductService(db=self._db)

    async def create_order(
        self,
        payload: OrderCreate,
        user: CurrentUser,
    ) -> OrderOut:
        """Create an order on behalf of an authenticated client.

        Business rules
        ───────────────
        1. Product must exist.
        2. Loyalty points cannot exceed the user's balance.
        3. Discount from points is capped at product price.
        4. A new row in `orders` triggers a Supabase Realtime event
           that the franchisee's Kanban board subscribes to.
        """
        product = await self._products.get_product(str(payload.product_id))
        price: float = float(product["price"])

        user_row = (
            self._db.table("users")
            .select("loyalty_points")
            .eq("id", user.id)
            .maybe_single()
            .execute()
        )
        if user_row.data is None:
            raise NotFoundError("User profile not found.")

        available_points: int = user_row.data["loyalty_points"]

        if payload.use_loyalty_points > available_points:
            raise BadRequestError(
                f"Not enough loyalty points "
                f"(available: {available_points}, requested: {payload.use_loyalty_points})."
            )

        discount = min(
            payload.use_loyalty_points * LOYALTY_POINT_VALUE,
            price,
        )
        total_price = round(price - discount, 2)

        order_id = str(uuid.uuid4())
        now = datetime.now(tz=timezone.utc).isoformat()

        order_row = {
            "id": order_id,
            "client_id": user.id,
            "product_id": str(payload.product_id),
            "status": OrderStatus.CREATED.value,
            "total_price": total_price,
            "created_at": now,
        }
        if payload.ready_date:
            order_row["ready_date"] = payload.ready_date.isoformat()
        if payload.selected_size:
            order_row["selected_size"] = payload.selected_size

        insert_resp = self._db.table("orders").insert(order_row).execute()
        if not insert_resp.data:
            raise BadRequestError("Failed to create order.")

        new_balance = available_points - payload.use_loyalty_points + LOYALTY_POINTS_PER_ORDER
        self._db.table("users").update(
            {"loyalty_points": new_balance}
        ).eq("id", user.id).execute()

        return OrderOut(
            id=order_id,
            client_id=user.id,
            product_id=payload.product_id,
            status=OrderStatus.CREATED,
            ready_date=None,
            created_at=now,
            is_urgent=False,
            selected_size=payload.selected_size,
            product_name=product.get("name"),
            total_price=total_price,
        )

    async def create_batch_orders(
        self,
        payload: OrderBatchCreate,
        user: CurrentUser,
    ) -> list[OrderOut]:
        """Create multiple orders in a single payload."""
        if not payload.items:
            raise BadRequestError("Batch cannot be empty.")

        product_ids = list({str(item.product_id) for item in payload.items})
        resp = self._db.table("products").select("*").in_("id", product_ids).execute()
        products_by_id = {str(p["id"]): p for p in resp.data}

        for pid in product_ids:
            if pid not in products_by_id:
                raise NotFoundError(f"Product {pid} not found.")

        user_row = (
            self._db.table("users")
            .select("loyalty_points")
            .eq("id", user.id)
            .maybe_single()
            .execute()
        )
        if user_row.data is None:
            raise NotFoundError("User profile not found.")

        available_points: int = user_row.data.get("loyalty_points", 0)

        total_requested_loyalty = payload.use_loyalty_points_total
        for item in payload.items:
            total_requested_loyalty += item.use_loyalty_points

        if total_requested_loyalty > available_points:
            raise BadRequestError(
                f"Not enough loyalty points "
                f"(available: {available_points}, requested: {total_requested_loyalty})."
            )

        now = datetime.now(tz=timezone.utc).isoformat()
        orders_to_insert = []
        orders_out = []
        
        remaining_loyalty = payload.use_loyalty_points_total

        for item in payload.items:
            product = products_by_id[str(item.product_id)]
            price: float = float(product["price"])
            
            item_loyalty = item.use_loyalty_points
            
            if remaining_loyalty > 0:
                max_discount_points = int(price / LOYALTY_POINT_VALUE)
                allocate = min(remaining_loyalty, max_discount_points)
                item_loyalty += allocate
                remaining_loyalty -= allocate
            
            discount = min(item_loyalty * LOYALTY_POINT_VALUE, price)
            total_price = round(price - discount, 2)
            
            order_id = str(uuid.uuid4())
            order_row = {
                "id": order_id,
                "client_id": user.id,
                "product_id": str(item.product_id),
                "status": OrderStatus.CREATED.value,
                "total_price": total_price,
                "created_at": now,
            }
            if item.ready_date:
                order_row["ready_date"] = item.ready_date.isoformat()
            if item.selected_size:
                order_row["selected_size"] = item.selected_size
                
            orders_to_insert.append(order_row)
            
            orders_out.append(OrderOut(
                id=order_id,
                client_id=user.id,
                product_id=item.product_id,
                status=OrderStatus.CREATED,
                ready_date=item.ready_date,
                created_at=now,
                is_urgent=False,
                selected_size=item.selected_size,
                product_name=product.get("name"),
                product_image_url=product.get("image_url"),
                product_category=product.get("category"),
                total_price=total_price,
            ))

        insert_resp = self._db.table("orders").insert(orders_to_insert).execute()
        if not insert_resp.data:
            raise BadRequestError("Failed to create orders batch.")

        earned = len(orders_to_insert) * LOYALTY_POINTS_PER_ORDER
        new_balance = available_points - total_requested_loyalty + earned
        self._db.table("users").update(
            {"loyalty_points": new_balance}
        ).eq("id", user.id).execute()

        return orders_out

    async def update_order_status(
        self,
        order_id: str,
        new_status: OrderStatus,
        user: CurrentUser,
    ) -> OrderOut:
        """Advance the order through its state machine.

        Role-based permissions
        ──────────────────────
        • franchisee: created → accepted_by_franchisee
        • production:  accepted_by_franchisee → in_production → completed
        """
        resp = (
            self._db.table("orders")
            .select("*, products(name, image_url, category)")
            .eq("id", order_id)
            .maybe_single()
            .execute()
        )
        if resp.data is None:
            raise NotFoundError(f"Order {order_id} not found.")

        order = resp.data
        current_status = OrderStatus(order["status"])

        if new_status not in ORDER_STATUS_TRANSITIONS.get(current_status, set()):
            raise ConflictError(
                f"Cannot transition from {current_status!r} to {new_status!r}."
            )

        allowed = _role_can_set_status(user.role, new_status)
        if not allowed:
            raise ForbiddenError(
                f"Role {user.role!r} cannot set status to {new_status!r}."
            )

        update_data: dict = {"status": new_status.value}
        if new_status == OrderStatus.COMPLETED:
            update_data["ready_date"] = datetime.now(tz=timezone.utc).isoformat()

        self._db.table("orders").update(update_data).eq("id", order_id).execute()

        product_info = order.get("products") or {}
        return OrderOut(
            id=order["id"],
            client_id=order["client_id"],
            product_id=order["product_id"],
            status=new_status,
            ready_date=update_data.get("ready_date"),
            created_at=order["created_at"],
            is_urgent=order.get("is_urgent", False),
            product_name=product_info.get("name"),
            total_price=order.get("total_price"),
        )

    async def update_order_urgency(
        self,
        order_id: str,
        is_urgent: bool,
    ) -> OrderOut:
        """Mark an order as urgent or un-urgent."""
        resp = (
            self._db.table("orders")
            .update({"is_urgent": is_urgent})
            .eq("id", order_id)
            .execute()
        )
        if not resp:
            raise NotFoundError(f"Order {order_id} not found.")
        
        resp_fetch = (
            self._db.table("orders")
            .select("*, products(name, image_url, category)")
            .eq("id", order_id)
            .maybe_single()
            .execute()
        )
        if resp_fetch.data is None:
            raise NotFoundError(f"Order {order_id} not found after update.")
            
        return _row_to_order_out(resp_fetch.data)

    async def list_orders_for_client(self, client_id: str) -> list[OrderOut]:
        """Return all orders belonging to `client_id`."""
        resp = (
            self._db.table("orders")
            .select("*, products(name, image_url, category)")
            .eq("client_id", client_id)
            .order("created_at", desc=True)
            .execute()
        )
        return [_row_to_order_out(row) for row in resp.data]

    async def list_all_orders(self) -> list[OrderOut]:
        """Return every order (franchisee view)."""
        resp = (
            self._db.table("orders")
            .select("*, products(name, image_url, category)")
            .order("created_at", desc=True)
            .execute()
        )
        return [_row_to_order_out(row) for row in resp.data]

    async def list_production_orders(self) -> list[OrderOut]:
        """Return orders visible to the production team."""
        resp = (
            self._db.table("orders")
            .select("*, products(name, image_url, category)")
            .in_("status", [
                OrderStatus.ACCEPTED_BY_FRANCHISEE.value,
                OrderStatus.IN_PRODUCTION.value,
            ])
            .order("created_at", desc=True)
            .execute()
        )
        return [_row_to_order_out(row) for row in resp.data]



def _role_can_set_status(role: Role, target: OrderStatus) -> bool:
    """Return True if `role` is permitted to set `target` status."""
    permissions: dict[Role, set[OrderStatus]] = {
        Role.FRANCHISEE: {OrderStatus.ACCEPTED_BY_FRANCHISEE, OrderStatus.DELIVERED},
        Role.PRODUCTION: {OrderStatus.IN_PRODUCTION, OrderStatus.COMPLETED},
    }
    return target in permissions.get(role, set())


def _row_to_order_out(row: dict) -> OrderOut:
    """Map a Supabase join row to `OrderOut`."""
    product_info = row.get("products") or {}
    return OrderOut(
        id=row["id"],
        client_id=row["client_id"],
        product_id=row["product_id"],
        status=row["status"],
        ready_date=row.get("ready_date"),
        created_at=row["created_at"],
        is_urgent=row.get("is_urgent", False),
        selected_size=row.get("selected_size"),
        product_name=product_info.get("name"),
        product_image_url=product_info.get("image_url"),
        product_category=product_info.get("category"),
        total_price=row.get("total_price"),
    )

