from datetime import datetime
from pydantic import BaseModel, EmailStr


class UserRegister(BaseModel):
    name: str
    email: EmailStr
    password: str


class UserResponse(BaseModel):
    id: str
    name: str
    email: EmailStr | None = None
    phone_number: str | None = None
    role: str = "farmer"
    is_active: bool = True
    created_at: datetime | None = None


class UserStatusUpdate(BaseModel):
    is_active: bool


class UserLogin(BaseModel):
    email: EmailStr
    password: str


class TokenResponse(BaseModel):
    access_token: str
    token_type: str
    role: str = "farmer"


class PhoneLoginRequest(BaseModel):
    id_token: str


class GoogleLoginRequest(BaseModel):
    id_token: str


class SupabaseGoogleLoginRequest(BaseModel):
    access_token: str
    email: EmailStr | None = None


class RequestOtpRequest(BaseModel):
    phone: str


class VerifyOtpRequest(BaseModel):
    phone: str
    otp: str


class OtpResponse(BaseModel):
    message: str
