"""
Supabase client factory.

Provides two clients:
- **service client** — uses the service-role key, bypasses RLS.
  Used by FastAPI business logic where elevated access is needed.
- **anon client** — uses the anon key, respects RLS.
  Used when acting on behalf of an authenticated user.
"""

from functools import lru_cache

from supabase import Client, create_client

from app.core.config import get_settings


@lru_cache
def get_supabase_service_client() -> Client:
    """Return a Supabase client with the **service-role** key (bypasses RLS)."""
    settings = get_settings()
    return create_client(settings.supabase_url, settings.supabase_service_role_key)


@lru_cache
def get_supabase_anon_client() -> Client:
    """Return a Supabase client with the **anon** key (respects RLS)."""
    settings = get_settings()
    return create_client(settings.supabase_url, settings.supabase_anon_key)
