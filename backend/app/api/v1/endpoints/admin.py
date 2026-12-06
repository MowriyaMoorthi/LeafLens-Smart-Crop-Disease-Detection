from datetime import datetime, timezone
import time
from typing import Any
from bson import ObjectId
from bson.errors import InvalidId
from fastapi import APIRouter, Depends, HTTPException, Query, status

from app.config.database import get_database, ping_database
from app.schemas.user import UserResponse, UserStatusUpdate
from app.security.dependencies import get_current_admin_user

router = APIRouter()
_server_start_time = time.time()


@router.get("/stats")
async def get_admin_dashboard_stats(
    admin: dict = Depends(get_current_admin_user),
    db=Depends(get_database),
):
    """
    Return real database metrics across users, farms, diagnoses, and forum activity.
    Only authorized admin users can access this endpoint.
    """
    total_users = await db.users.count_documents({})
    active_users = await db.users.count_documents({"is_active": {"$ne": False}})
    total_farms = await db.farms.count_documents({})
    total_diagnoses = await db.diagnosis_history.count_documents({})
    total_posts = await db.forum_posts.count_documents({})

    # Aggregate diagnoses by disease type
    disease_pipeline = [
        {"$group": {"_id": "$disease", "count": {"$sum": 1}}},
        {"$sort": {"count": -1}},
        {"$limit": 10},
    ]
    disease_cursor = db.diagnosis_history.aggregate(disease_pipeline)
    disease_counts = [
        {"disease": doc["_id"] or "Unknown", "count": doc["count"]}
        async for doc in disease_cursor
    ]

    # Recent diagnosis activity (last 5 detections)
    recent_diagnoses_cursor = db.diagnosis_history.find({}).sort("created_at", -1).limit(5)
    recent_activity = [
        {
            "id": str(doc["_id"]),
            "type": "diagnosis",
            "title": f"Detection: {doc.get('disease', 'Unknown')}",
            "confidence": doc.get("confidence", 0.0),
            "severity": doc.get("severity", "Unknown"),
            "timestamp": doc.get("created_at"),
        }
        async for doc in recent_diagnoses_cursor
    ]

    # Database & System Health
    db_connected = await ping_database()
    uptime_seconds = int(time.time() - _server_start_time)

    return {
        "total_users": total_users,
        "active_users": active_users,
        "total_farms": total_farms,
        "total_diagnoses": total_diagnoses,
        "total_forum_posts": total_posts,
        "disease_breakdown": disease_counts,
        "recent_activity": recent_activity,
        "system_health": {
            "status": "healthy" if db_connected else "degraded",
            "database": "connected" if db_connected else "disconnected",
            "uptime_seconds": uptime_seconds,
        },
    }


@router.get("/users")
async def list_users(
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    search: str | None = Query(None),
    role: str | None = Query(None),
    admin: dict = Depends(get_current_admin_user),
    db=Depends(get_database),
):
    """
    Paginated search and list of registered users.
    Passwords and sensitive tokens are strictly excluded.
    """
    filter_query: dict[str, Any] = {}
    if search:
        search_regex = {"$regex": search.strip(), "$options": "i"}
        filter_query["$or"] = [
            {"name": search_regex},
            {"email": search_regex},
            {"phone_number": search_regex},
        ]
    if role:
        filter_query["role"] = role

    total = await db.users.count_documents(filter_query)
    cursor = db.users.find(filter_query).sort("created_at", -1).skip(skip).limit(limit)

    users = []
    async for doc in cursor:
        users.append(
            UserResponse(
                id=str(doc["_id"]),
                name=doc["name"],
                email=doc.get("email"),
                phone_number=doc.get("phone_number"),
                role=doc.get("role", "farmer"),
                is_active=doc.get("is_active", True),
                created_at=doc.get("created_at"),
            )
        )

    return {
        "total": total,
        "skip": skip,
        "limit": limit,
        "users": users,
    }


@router.patch("/users/{user_id}/status")
async def update_user_status(
    user_id: str,
    status_update: UserStatusUpdate,
    admin: dict = Depends(get_current_admin_user),
    db=Depends(get_database),
):
    """
    Admin action to activate or deactivate a user account.
    Admins cannot deactivate their own active account.
    """
    if str(admin["_id"]) == user_id and not status_update.is_active:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Cannot deactivate your own administrator account.",
        )

    try:
        obj_id = ObjectId(user_id)
    except (InvalidId, TypeError):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid user ID format.",
        )

    result = await db.users.find_one_and_update(
        {"_id": obj_id},
        {"$set": {"is_active": status_update.is_active, "updated_at": datetime.now(timezone.utc)}},
        return_document=True,
    )
    if not result:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User not found.",
        )

    return {
        "message": f"User status successfully updated to {'active' if status_update.is_active else 'deactivated'}.",
        "id": user_id,
        "is_active": result.get("is_active", True),
    }


@router.get("/diagnoses")
async def list_all_diagnoses(
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    disease: str | None = Query(None),
    admin: dict = Depends(get_current_admin_user),
    db=Depends(get_database),
):
    """
    List real system-wide crop diagnosis reports with confidence, severity, and timestamps.
    """
    filter_query: dict[str, Any] = {}
    if disease:
        filter_query["disease"] = {"$regex": disease.strip(), "$options": "i"}

    total = await db.diagnosis_history.count_documents(filter_query)
    cursor = db.diagnosis_history.find(filter_query).sort("created_at", -1).skip(skip).limit(limit)

    reports = []
    async for doc in cursor:
        reports.append(
            {
                "id": str(doc["_id"]),
                "user_id": doc.get("user_id"),
                "filename": doc.get("filename"),
                "disease": doc.get("disease"),
                "confidence": doc.get("confidence"),
                "severity": doc.get("severity"),
                "health_score": doc.get("health_score"),
                "created_at": doc.get("created_at"),
            }
        )

    return {
        "total": total,
        "skip": skip,
        "limit": limit,
        "diagnoses": reports,
    }


@router.get("/moderation/posts")
async def list_moderation_posts(
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    admin: dict = Depends(get_current_admin_user),
    db=Depends(get_database),
):
    """
    Retrieve real community forum posts for content moderation review.
    """
    total = await db.forum_posts.count_documents({})
    cursor = db.forum_posts.find({}).sort("created_at", -1).skip(skip).limit(limit)

    posts = []
    async for doc in cursor:
        posts.append(
            {
                "id": str(doc["_id"]),
                "author_id": doc.get("user_id"),
                "author_name": doc.get("author_name", "Farmer"),
                "crop_category": doc.get("crop_category"),
                "title": doc.get("title"),
                "description": doc.get("description"),
                "likes_count": len(doc.get("likes", [])),
                "created_at": doc.get("created_at"),
            }
        )

    return {
        "total": total,
        "posts": posts,
    }


@router.delete("/moderation/posts/{post_id}", status_code=status.HTTP_204_NO_CONTENT)
async def admin_delete_post(
    post_id: str,
    admin: dict = Depends(get_current_admin_user),
    db=Depends(get_database),
):
    """
    Allow an authenticated admin to remove inappropriate posts and log audit trail.
    """
    try:
        obj_id = ObjectId(post_id)
    except (InvalidId, TypeError):
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Invalid post ID")

    result = await db.forum_posts.delete_one({"_id": obj_id})
    if result.deleted_count == 0:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Post not found")

    # Record audit log
    await db.admin_audit_logs.insert_one(
        {
            "action": "delete_post",
            "target_id": post_id,
            "admin_id": str(admin["_id"]),
            "timestamp": datetime.now(timezone.utc),
        }
    )

