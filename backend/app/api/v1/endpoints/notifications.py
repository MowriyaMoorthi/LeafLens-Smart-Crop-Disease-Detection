from fastapi import APIRouter, Depends, HTTPException, status

from app.config.database import get_database
from app.repositories.notification_repository import NotificationRepository
from app.schemas.notification import (
    NotificationCreate,
    NotificationResponse,
)
from app.security.dependencies import get_current_user
from app.services.notification_service import NotificationService

router = APIRouter()


def get_notification_service(
    db=Depends(get_database),
) -> NotificationService:
    return NotificationService(NotificationRepository(db))


def notification_response(document: dict) -> NotificationResponse:
    return NotificationResponse(
        id=str(document["_id"]),
        title=document["title"],
        message=document["message"],
        notification_type=document["notification_type"],
        is_read=document["is_read"],
        created_at=document["created_at"],
        updated_at=document["updated_at"],
    )


@router.get("/", response_model=list[NotificationResponse])
async def list_notifications(
    user_id: str = Depends(get_current_user),
    service: NotificationService = Depends(get_notification_service),
):
    documents = await service.list_notifications(user_id)
    return [notification_response(document) for document in documents]


@router.get("/{notification_id}", response_model=NotificationResponse)
async def get_notification(
    notification_id: str,
    user_id: str = Depends(get_current_user),
    service: NotificationService = Depends(get_notification_service),
):
    document = await service.get_notification(user_id, notification_id)
    if document is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Notification not found",
        )
    return notification_response(document)


@router.post("/", response_model=NotificationResponse, status_code=201)
async def create_notification(
    notification: NotificationCreate,
    user_id: str = Depends(get_current_user),
    service: NotificationService = Depends(get_notification_service),
):
    document = await service.create_notification(user_id, notification)
    return notification_response(document)


@router.patch("/{notification_id}/read", response_model=NotificationResponse)
async def mark_notification_as_read(
    notification_id: str,
    user_id: str = Depends(get_current_user),
    service: NotificationService = Depends(get_notification_service),
):
    document = await service.mark_as_read(user_id, notification_id)
    if document is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Notification not found",
        )
    return notification_response(document)


@router.patch("/read-all", status_code=status.HTTP_204_NO_CONTENT)
async def mark_all_notifications_as_read(
    user_id: str = Depends(get_current_user),
    service: NotificationService = Depends(get_notification_service),
):
    await service.mark_all_as_read(user_id)


@router.delete("/{notification_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_notification(
    notification_id: str,
    user_id: str = Depends(get_current_user),
    service: NotificationService = Depends(get_notification_service),
):
    deleted = await service.delete_notification(user_id, notification_id)
    if not deleted:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Notification not found",
        )


@router.delete("/", status_code=status.HTTP_204_NO_CONTENT)
async def clear_all_notifications(
    user_id: str = Depends(get_current_user),
    service: NotificationService = Depends(get_notification_service),
):
    await service.clear_notifications(user_id)
