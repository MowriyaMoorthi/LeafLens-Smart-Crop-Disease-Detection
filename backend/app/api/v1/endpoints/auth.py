import re
import secrets
from datetime import datetime, timedelta, timezone
from typing import Any

import jwt
import httpx
from fastapi import APIRouter, Depends, HTTPException, status
from firebase_admin import auth as firebase_auth
from google.auth.transport import requests as google_requests
from google.oauth2 import id_token

from app.config.settings import settings
from app.repositories.user_repository import (
    create_user,
    find_user_by_email,
    find_user_by_id,
    find_user_by_phone,
)
from app.schemas.user import (
    GoogleLoginRequest,
    OtpResponse,
    PhoneLoginRequest,
    RequestOtpRequest,
    SupabaseGoogleLoginRequest,
    TokenResponse,
    UserLogin,
    UserRegister,
    UserResponse,
    VerifyOtpRequest,
)
from app.security.dependencies import get_current_user
from app.security.jwt import create_access_token
from app.security.password import hash_password, verify_password

router = APIRouter()

OTP_STORE: dict[str, dict[str, Any]] = {}


def generate_otp() -> str:
    return f"{secrets.randbelow(900000) + 100000:06d}"


def build_sms_error_message(exc: Exception) -> str:
    text = str(exc).lower()

    if "verified recipient" in text or "trial phone number" in text:
        return (
            "Twilio is in trial mode. Add this phone number as a verified recipient in "
            "your Twilio console, or upgrade to a full Twilio account."
        )

    if "account sid" in text or "auth token" in text or "phone number" in text:
        return (
            "Twilio SMS delivery failed. Check your account SID, auth token, and "
            "sender phone number."
        )

    return str(exc) or "Twilio SMS delivery failed."


def normalize_phone(phone: str) -> str:
    cleaned = (phone or "").strip()
    digits = re.sub(r"\D", "", cleaned)

    if len(digits) < 10 or len(digits) > 15:
        raise ValueError("Phone number must contain 10 to 15 digits.")

    if len(digits) == 10:
        return f"+91{digits}"

    if digits.startswith("91") and len(digits) == 12:
        return f"+{digits}"

    return f"+{digits}"


def verify_google_or_firebase_id_token(token: str) -> dict[str, Any]:
    """Accept either a Google OAuth ID token or a Firebase-issued ID token."""
    google_client_id = settings.GOOGLE_CLIENT_ID
    google_error: Exception | None = None

    if google_client_id:
        try:
            return id_token.verify_oauth2_token(
                token,
                google_requests.Request(),
                google_client_id,
            )
        except Exception as exc:
            google_error = exc

    try:
        return firebase_auth.verify_id_token(token)
    except Exception as exc:
        if google_error is not None:
            raise ValueError("Invalid or expired Google/Firebase token") from exc
        raise ValueError("Invalid or expired Google/Firebase token") from exc


async def verify_supabase_access_token(token: str) -> dict[str, Any]:
    """Validate a Supabase access token with the configured Supabase project."""
    if not settings.SUPABASE_URL or not settings.SUPABASE_ANON_KEY:
        raise ValueError(
            "Supabase URL and publishable/anon key are not configured on the backend."
        )

    async with httpx.AsyncClient(timeout=10) as client:
        response = await client.get(
            f"{settings.SUPABASE_URL.rstrip('/')}/auth/v1/user",
            headers={
                "apikey": settings.SUPABASE_ANON_KEY,
                "Authorization": f"Bearer {token}",
            },
        )

    if response.status_code != status.HTTP_200_OK:
        raise ValueError("Invalid or expired Supabase token.")

    user = response.json()
    if not isinstance(user, dict):
        raise ValueError("Supabase returned an invalid user response.")
    return user


async def send_otp_sms(phone_number: str, otp: str) -> None:
    try:
        from twilio.rest import Client
    except ImportError:
        print(f"[DEV OTP] SMS for {phone_number}: {otp}")
        return

    if not settings.TWILIO_ENABLED:
        print(f"[DEV OTP] SMS for {phone_number}: {otp}")
        return

    account_sid = settings.TWILIO_ACCOUNT_SID
    auth_token = settings.TWILIO_AUTH_TOKEN
    twilio_phone = settings.TWILIO_PHONE_NUMBER

    if not account_sid or not auth_token or not twilio_phone:
        print(f"[DEV OTP] SMS for {phone_number}: {otp}")
        return

    try:
        client = Client(account_sid, auth_token)
        client.messages.create(
            body=(
                f"Your Smart Crop OTP is {otp}. "
                f"Valid for {settings.OTP_EXPIRE_MINUTES} minutes."
            ),
            from_=twilio_phone,
            to=phone_number,
        )
    except Exception as exc:
        raise RuntimeError(build_sms_error_message(exc)) from exc


@router.post(
    "/register",
    response_model=UserResponse,
    status_code=status.HTTP_201_CREATED,
)
async def register_user(user: UserRegister):
    """Register a new user."""

    existing_user = await find_user_by_email(user.email)

    if existing_user:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Email already registered",
        )

    hashed_password = hash_password(user.password)

    new_user = await create_user(
        name=user.name,
        email=user.email,
        hashed_password=hashed_password,
    )

    return UserResponse(
        id=str(new_user["_id"]),
        name=new_user["name"],
        email=new_user["email"],
    )


@router.post(
    "/login",
    response_model=TokenResponse,
)
async def login_user(user: UserLogin):
    """Login with email and password."""

    existing_user = await find_user_by_email(user.email)

    if not existing_user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password",
        )

    password_valid = verify_password(
        user.password,
        existing_user["hashed_password"],
    )

    if not password_valid:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password",
        )

    access_token = create_access_token(str(existing_user["_id"]))

    return TokenResponse(
        access_token=access_token,
        token_type="bearer",
        role=existing_user.get("role", "farmer"),
    )


@router.post(
    "/request-otp",
    response_model=OtpResponse,
)
async def request_otp(request: RequestOtpRequest):
    """Generate and send an OTP to a phone number without Firebase."""

    try:
        normalized_phone = normalize_phone(request.phone)
    except ValueError as exc:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(exc),
        ) from exc

    otp = generate_otp()
    expires_at = datetime.now(timezone.utc) + timedelta(
        minutes=settings.OTP_EXPIRE_MINUTES
    )
    OTP_STORE[normalized_phone] = {
        "otp": otp,
        "expires_at": expires_at,
    }

    try:
        await send_otp_sms(normalized_phone, otp)
    except RuntimeError as exc:
        OTP_STORE.pop(normalized_phone, None)
        detail = str(exc)
        status_code = (
            status.HTTP_400_BAD_REQUEST
            if "verified recipient" in detail.lower()
            or "trial phone number" in detail.lower()
            else status.HTTP_500_INTERNAL_SERVER_ERROR
        )
        raise HTTPException(
            status_code=status_code,
            detail=detail,
        ) from exc

    return OtpResponse(message="OTP sent successfully.")


@router.post(
    "/verify-otp",
    response_model=TokenResponse,
)
async def verify_otp(request: VerifyOtpRequest):
    """Verify OTP and return the app JWT."""

    try:
        normalized_phone = normalize_phone(request.phone)
    except ValueError as exc:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(exc),
        ) from exc

    stored = OTP_STORE.get(normalized_phone)
    if not stored:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="OTP not requested for this phone number.",
        )

    if datetime.now(timezone.utc) > stored["expires_at"]:
        OTP_STORE.pop(normalized_phone, None)
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="OTP expired. Please request a new OTP.",
        )

    if str(request.otp).strip() != str(stored["otp"]):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid OTP.",
        )

    OTP_STORE.pop(normalized_phone, None)

    existing_user = await find_user_by_phone(normalized_phone)

    if existing_user:
        user_id = str(existing_user["_id"])
    else:
        new_user = await create_user(
            name="Farmer",
            phone_number=normalized_phone,
        )
        user_id = str(new_user["_id"])

    access_token = create_access_token(user_id)

    return TokenResponse(
        access_token=access_token,
        token_type="bearer",
    )


@router.post(
    "/phone-login",
    response_model=TokenResponse,
)
async def phone_login(request: PhoneLoginRequest):
    """Verify Firebase phone ID token and return app JWT."""

    try:
        decoded_token = firebase_auth.verify_id_token(request.id_token)
    except Exception:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired Firebase token",
        )

    phone_number = decoded_token.get("phone_number")
    firebase_uid = decoded_token.get("uid")

    if not phone_number or not firebase_uid:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Phone number not found in Firebase token",
        )

    existing_user = await find_user_by_phone(phone_number)

    if existing_user:
        user_id = str(existing_user["_id"])
    else:
        new_user = await create_user(
            name="Farmer",
            phone_number=phone_number,
        )
        user_id = str(new_user["_id"])

    access_token = create_access_token(user_id)

    return TokenResponse(
        access_token=access_token,
        token_type="bearer",
    )


@router.post(
    "/google-login",
    response_model=TokenResponse,
)
async def google_login(request: GoogleLoginRequest):
    """Verify a valid Google or Firebase ID token from the mobile app."""

    google_client_id = settings.GOOGLE_CLIENT_ID
    if not google_client_id:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Google OAuth client ID is not configured on the backend.",
        )

    try:
        decoded_token = verify_google_or_firebase_id_token(request.id_token)
    except Exception as exc:
        if settings.DEBUG:
            print(f"[Google login] token verification failed: {exc}")
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired Google token",
        ) from exc

    email = decoded_token.get("email")
    name = decoded_token.get("name") or "Farmer"

    if not email:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Google account email not found in token",
        )

    existing_user = await find_user_by_email(email)

    if existing_user:
        user_id = str(existing_user["_id"])
    else:
        new_user = await create_user(
            name=name,
            email=email,
        )
        user_id = str(new_user["_id"])

    access_token = create_access_token(user_id)

    return TokenResponse(
        access_token=access_token,
        token_type="bearer",
    )


@router.post(
    "/supabase-google-login",
    response_model=TokenResponse,
)
@router.post(
    "/supabase-login",
    response_model=TokenResponse,
)
async def supabase_google_login(request: SupabaseGoogleLoginRequest):
    """Verify a Supabase session and convert it into the app JWT."""

    access_token = (request.access_token or "").strip()
    if not access_token:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Supabase access token is missing.",
        )

    try:
        decoded_token = await verify_supabase_access_token(access_token)
    except ValueError as exc:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=str(exc),
        ) from exc

    email = (decoded_token.get("email") or request.email or "").strip()
    if not email:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Supabase token does not include an email address.",
        )

    existing_user = await find_user_by_email(email)

    if existing_user:
        user_id = str(existing_user["_id"])
    else:
        new_user = await create_user(
            name=(decoded_token.get("user_name") or "Farmer"),
            email=email,
        )
        user_id = str(new_user["_id"])

    app_access_token = create_access_token(user_id)

    return TokenResponse(
        access_token=app_access_token,
        token_type="bearer",
    )


@router.get(
    "/me",
    response_model=UserResponse,
)
async def get_me(user_id: str = Depends(get_current_user)):
    """Fetch current user profile using JWT token."""
    user = await find_user_by_id(user_id)
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User not found",
        )
    return UserResponse(
        id=str(user["_id"]),
        name=user["name"],
        email=user.get("email"),
        phone_number=user.get("phone_number"),
        role=user.get("role", "farmer"),
        is_active=user.get("is_active", True),
        created_at=user.get("created_at"),
    )
