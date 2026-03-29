"""
Pydantic schemas for the **Products** domain.
"""

from __future__ import annotations

from uuid import UUID

from pydantic import BaseModel, ConfigDict


class ProductOut(BaseModel):
    """Public representation of a catalogue product."""

    model_config = ConfigDict(from_attributes=True)

    id: UUID
    name: str
    description: str | None = None
    category: str | None = None
    style: str | None = None
    color: str | None = None
    material: str | None = None
    sizes: list[str] = []
    price: float
    image_url: str | None = None
    is_preorder: bool = False
