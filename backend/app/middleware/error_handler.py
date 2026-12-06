"""
app/middleware/error_handler.py
----------------------------------
A GLOBAL safety net for unexpected errors.

Beginner note:
Without this, an unexpected crash could leak internal details (file
paths, raw Python error messages) back to whoever called the API.
This handler catches anything unexpected, logs the REAL error on the
server (so we can still debug it), but returns a clean, generic
message to the client instead.
"""

import logging

from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse

logger = logging.getLogger("app")


def setup_error_handlers(app: FastAPI) -> None:
    """Call this once, right after creating the FastAPI app."""

    @app.exception_handler(Exception)
    async def unhandled_exception_handler(request: Request, exc: Exception):
        logger.exception(
            "Unhandled error on %s %s", request.method, request.url.path
        )
        return JSONResponse(
            status_code=500,
            content={
                "detail": "An unexpected error occurred. Please try again later."
            },
        )