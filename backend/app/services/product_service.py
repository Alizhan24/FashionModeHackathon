"""
Product catalogue service.

Read-only operations against the `products` table.
Uses the **service-role** client to guarantee access
regardless of RLS policies on the catalogue.
"""

from __future__ import annotations

from supabase import Client

from app.core.exceptions import NotFoundError
from app.core.supabase_client import get_supabase_service_client
from app.schemas.product import ProductOut


class ProductService:
    """Encapsulates product-related data access."""

    def __init__(self, db: Client | None = None) -> None:
        self._db = db or get_supabase_service_client()

    async def list_products(self) -> list[ProductOut]:
        """Return full catalogue sorted by name."""
        response = (
            self._db.table("products")
            .select("*")
            .order("name")
            .execute()
        )
        return [ProductOut(**row) for row in response.data]

    async def get_product(self, product_id: str) -> dict:
        """Fetch a single product or raise `NotFoundError`."""
        response = (
            self._db.table("products")
            .select("*")
            .eq("id", product_id)
            .maybe_single()
            .execute()
        )
        if response.data is None:
            raise NotFoundError(f"Product {product_id} not found.")
        return response.data
