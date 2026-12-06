from datetime import datetime

from pydantic import BaseModel, Field, field_validator


class PostCreate(BaseModel):
    title: str = Field(min_length=3, max_length=150)
    description: str = Field(min_length=5, max_length=5000)
    crop_category: str = Field(min_length=2, max_length=60)

    @field_validator("title", "description", "crop_category")
    @classmethod
    def strip_whitespace(cls, value: str) -> str:
        trimmed = value.strip()
        if not trimmed:
            raise ValueError("Field cannot be empty or only whitespace")
        return trimmed


class PostUpdate(BaseModel):
    title: str | None = Field(default=None, min_length=3, max_length=150)
    description: str | None = Field(default=None, min_length=5, max_length=5000)
    crop_category: str | None = Field(default=None, min_length=2, max_length=60)

    @field_validator("title", "description", "crop_category")
    @classmethod
    def strip_optional_whitespace(cls, value: str | None) -> str | None:
        if value is None:
            return None
        trimmed = value.strip()
        if not trimmed:
            raise ValueError("Field cannot be empty or only whitespace")
        return trimmed


class PostResponse(BaseModel):
    id: str
    user_id: str
    author_name: str
    title: str
    description: str
    crop_category: str
    likes_count: int = 0
    comments_count: int = 0
    is_liked_by_me: bool = False
    is_author: bool = False
    created_at: datetime
    updated_at: datetime


class CommentCreate(BaseModel):
    content: str = Field(min_length=1, max_length=1000)

    @field_validator("content")
    @classmethod
    def strip_whitespace(cls, value: str) -> str:
        trimmed = value.strip()
        if not trimmed:
            raise ValueError("Comment content cannot be empty")
        return trimmed


class CommentResponse(BaseModel):
    id: str
    post_id: str
    user_id: str
    author_name: str
    content: str
    is_author: bool = False
    created_at: datetime


class LikeResponse(BaseModel):
    post_id: str
    likes_count: int
    is_liked: bool

