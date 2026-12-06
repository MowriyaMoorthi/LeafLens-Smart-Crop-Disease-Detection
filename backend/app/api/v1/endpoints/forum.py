from fastapi import APIRouter, Depends, HTTPException, Query, status

from app.config.database import get_database
from app.repositories.forum_repository import ForumRepository
from app.schemas.forum import (
    CommentCreate,
    CommentResponse,
    LikeResponse,
    PostCreate,
    PostResponse,
    PostUpdate,
)
from app.security.dependencies import get_current_user, get_optional_current_user
from app.services.forum_service import ForumService

router = APIRouter()


def get_forum_service(db=Depends(get_database)) -> ForumService:
    return ForumService(ForumRepository(db))


@router.get("/posts", response_model=list[PostResponse])
async def list_posts(
    crop_category: str | None = Query(None, description="Filter by crop category"),
    search: str | None = Query(None, description="Search keyword in title or description"),
    only_mine: bool = Query(False, description="Filter only posts created by current user"),
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    user_id: str | None = Depends(get_optional_current_user),
    service: ForumService = Depends(get_forum_service),
):
    return await service.list_posts(
        current_user_id=user_id,
        crop_category=crop_category,
        search=search,
        only_mine=only_mine,
        skip=skip,
        limit=limit,
    )


@router.post("/posts", response_model=PostResponse, status_code=status.HTTP_201_CREATED)
async def create_post(
    post: PostCreate,
    user_id: str = Depends(get_current_user),
    service: ForumService = Depends(get_forum_service),
):
    return await service.create_post(user_id=user_id, data=post)


@router.get("/posts/{post_id}", response_model=PostResponse)
async def get_post(
    post_id: str,
    user_id: str | None = Depends(get_optional_current_user),
    service: ForumService = Depends(get_forum_service),
):
    post = await service.get_post(post_id=post_id, current_user_id=user_id)
    if not post:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Forum post not found",
        )
    return post


@router.put("/posts/{post_id}", response_model=PostResponse)
async def update_post(
    post_id: str,
    post: PostUpdate,
    user_id: str = Depends(get_current_user),
    service: ForumService = Depends(get_forum_service),
):
    updated, error = await service.update_post(post_id=post_id, user_id=user_id, data=post)
    if error == "forbidden":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You are not authorized to edit this post",
        )
    if error == "not_found" or not updated:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Forum post not found",
        )
    return updated


@router.delete("/posts/{post_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_post(
    post_id: str,
    user_id: str = Depends(get_current_user),
    service: ForumService = Depends(get_forum_service),
):
    deleted, error = await service.delete_post(post_id=post_id, user_id=user_id)
    if error == "forbidden":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You are not authorized to delete this post",
        )
    if error == "not_found" or not deleted:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Forum post not found",
        )


@router.post("/posts/{post_id}/like", response_model=LikeResponse)
async def toggle_like(
    post_id: str,
    user_id: str = Depends(get_current_user),
    service: ForumService = Depends(get_forum_service),
):
    result = await service.toggle_like(post_id=post_id, user_id=user_id)
    if not result:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Forum post not found",
        )
    return result


@router.get("/posts/{post_id}/comments", response_model=list[CommentResponse])
async def list_comments(
    post_id: str,
    skip: int = Query(0, ge=0),
    limit: int = Query(100, ge=1, le=200),
    user_id: str | None = Depends(get_optional_current_user),
    service: ForumService = Depends(get_forum_service),
):
    # Verify post exists
    post = await service.get_post(post_id=post_id, current_user_id=user_id)
    if not post:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Forum post not found",
        )
    return await service.list_comments(
        post_id=post_id,
        current_user_id=user_id,
        skip=skip,
        limit=limit,
    )


@router.post("/posts/{post_id}/comments", response_model=CommentResponse, status_code=status.HTTP_201_CREATED)
async def create_comment(
    post_id: str,
    comment: CommentCreate,
    user_id: str = Depends(get_current_user),
    service: ForumService = Depends(get_forum_service),
):
    created, error = await service.create_comment(
        post_id=post_id,
        user_id=user_id,
        data=comment,
    )
    if error == "not_found" or not created:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Forum post not found",
        )
    return created


@router.delete("/comments/{comment_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_comment(
    comment_id: str,
    user_id: str = Depends(get_current_user),
    service: ForumService = Depends(get_forum_service),
):
    deleted, error = await service.delete_comment(comment_id=comment_id, user_id=user_id)
    if error == "forbidden":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You are not authorized to delete this comment",
        )
    if error == "not_found" or not deleted:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Comment not found",
        )

