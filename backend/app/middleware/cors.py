"""
app/middleware/cors.py
------------------------
Sets up CORS (Cross-Origin Resource Sharing) on the FastAPI app.

Beginner note:
CORS is a browser/HTTP security rule that controls which "origins"
are allowed to call this API. Keeping this in its own function (rather
than inline in main.py) means main.py stays short and readable.
"""

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.config.settings import settings


def setup_cors(app: FastAPI) -> None:
    """Call this once, right after creating the FastAPI app."""
    app.add_middleware(
        CORSMiddleware,
        allow_origins=settings.cors_origins_list,
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )