"""
Structured application-level exceptions.

Each exception carries an HTTP status code and a human-readable detail.
The global handler in `main.py` converts them to JSON responses.
"""

from __future__ import annotations

from fastapi import status


class AppException(Exception):
    """Base for all domain exceptions."""

    status_code: int = status.HTTP_500_INTERNAL_SERVER_ERROR
    detail: str = "Internal server error."

    def __init__(self, detail: str | None = None, **kwargs: object) -> None:
        self.detail = detail or self.__class__.detail
        super().__init__(self.detail)


class NotFoundError(AppException):
    status_code = status.HTTP_404_NOT_FOUND
    detail = "Requested resource not found."


class ForbiddenError(AppException):
    status_code = status.HTTP_403_FORBIDDEN
    detail = "You do not have permission to perform this action."


class BadRequestError(AppException):
    status_code = status.HTTP_400_BAD_REQUEST
    detail = "Invalid request."


class ConflictError(AppException):
    status_code = status.HTTP_409_CONFLICT
    detail = "Resource state conflict."
