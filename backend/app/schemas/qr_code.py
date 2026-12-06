from typing import Any, Literal
from pydantic import BaseModel, Field


class QrGenerateRequest(BaseModel):
    type: Literal["farm", "diagnosis"] = Field(..., description="Entity type: farm or diagnosis")
    target_id: str = Field(..., min_length=1, max_length=100, description="Unique identifier of the entity")


class QrPayloadResponse(BaseModel):
    qr_data: str
    type: Literal["farm", "diagnosis"]
    target_id: str
    title: str
    subtitle: str
    metadata: dict[str, Any] = Field(default_factory=dict)


class QrResolveRequest(BaseModel):
    qr_content: str = Field(..., min_length=1, max_length=1000, description="Raw content scanned from QR code")


class QrResolveResponse(BaseModel):
    is_valid: bool
    type: Literal["farm", "diagnosis"]
    target_id: str
    title: str
    subtitle: str
    details: dict[str, Any] = Field(default_factory=dict)

