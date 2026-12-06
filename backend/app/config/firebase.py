import firebase_admin
from firebase_admin import credentials

from app.config.settings import settings


def initialize_firebase():
    """Initialize Firebase Admin SDK once."""

    if not firebase_admin._apps:
        cred = credentials.Certificate(
            settings.FIREBASE_CREDENTIALS_PATH
        )
        firebase_admin.initialize_app(cred)