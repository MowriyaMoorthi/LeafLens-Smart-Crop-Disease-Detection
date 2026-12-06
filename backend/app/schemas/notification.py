from datetime import datetime
from typing import Literal

from pydantic import BaseModel, Field


NotificationType = Literal[
    "disease_detection",
    "weather_alert",
    "nutrient_advisory",
    "farm_reminder",
    "system",
]


class NotificationCreate(BaseModel):
    title: str = Field(min_length=1, max_length=120)
    message: str = Field(min_length=1, max_length=2000)
    notification_type: NotificationType


class NotificationResponse(BaseModel):
    id: str
    title: str
    message: str
    notification_type: NotificationType
    is_read: bool
    created_at: datetime
    updated_at: datetime
