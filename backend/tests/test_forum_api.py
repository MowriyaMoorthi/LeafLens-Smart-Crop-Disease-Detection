import asyncio
from bson import ObjectId
from httpx import ASGITransport, AsyncClient

from app.config.database import close_mongo_connection, connect_to_mongo, mongodb
from app.main import app
from app.security.dependencies import get_current_user, get_optional_current_user


async def _verify_forum_api():
    await connect_to_mongo()
    user_id = str(ObjectId())
    other_user_id = str(ObjectId())
    original_overrides = app.dependency_overrides.copy()
    post_id = None
    comment_id = None
    transport = ASGITransport(app=app)

    try:
        async with AsyncClient(transport=transport, base_url="http://test") as client:
            app.dependency_overrides[get_current_user] = lambda: user_id
            app.dependency_overrides[get_optional_current_user] = lambda: user_id

            try:
                # 1. Create post
                create_resp = await client.post(
                    "/api/v1/forum/posts",
                    json={
                        "title": "Healthy Tomato Farming",
                        "description": "What are the best organic fertilizers for tomato blight?",
                        "crop_category": "Tomato",
                    },
                )
                assert create_resp.status_code == 201, create_resp.text
                created_post = create_resp.json()
                post_id = created_post["id"]
                assert created_post["title"] == "Healthy Tomato Farming"
                assert created_post["crop_category"] == "Tomato"
                assert created_post["likes_count"] == 0
                assert created_post["comments_count"] == 0
                assert created_post["is_author"] is True

                # Validation failure test (empty title)
                bad_resp = await client.post(
                    "/api/v1/forum/posts",
                    json={
                        "title": "   ",
                        "description": "Valid description text here",
                        "crop_category": "Tomato",
                    },
                )
                assert bad_resp.status_code == 422

                # 2. List posts & filter
                list_resp = await client.get("/api/v1/forum/posts")
                assert list_resp.status_code == 200
                posts = list_resp.json()
                assert any(p["id"] == post_id for p in posts)

                # Filter by category
                cat_resp = await client.get("/api/v1/forum/posts?crop_category=Tomato")
                assert cat_resp.status_code == 200
                assert any(p["id"] == post_id for p in cat_resp.json())

                # Filter by non-matching category
                cat_empty_resp = await client.get("/api/v1/forum/posts?crop_category=NonExistentCrop")
                assert cat_empty_resp.status_code == 200
                assert not any(p["id"] == post_id for p in cat_empty_resp.json())

                # Search by keyword
                search_resp = await client.get("/api/v1/forum/posts?search=organic")
                assert search_resp.status_code == 200
                assert any(p["id"] == post_id for p in search_resp.json())

                # Filter only_mine
                my_posts_resp = await client.get("/api/v1/forum/posts?only_mine=true")
                assert my_posts_resp.status_code == 200
                assert any(p["id"] == post_id for p in my_posts_resp.json())

                app.dependency_overrides[get_optional_current_user] = lambda: other_user_id
                other_my_posts = await client.get("/api/v1/forum/posts?only_mine=true")
                assert other_my_posts.status_code == 200
                assert not any(p["id"] == post_id for p in other_my_posts.json())
                app.dependency_overrides[get_optional_current_user] = lambda: user_id

                # 3. Get single post
                get_resp = await client.get(f"/api/v1/forum/posts/{post_id}")
                assert get_resp.status_code == 200
                assert get_resp.json()["id"] == post_id

                # 4. Likes
                like_resp = await client.post(f"/api/v1/forum/posts/{post_id}/like")
                assert like_resp.status_code == 200
                assert like_resp.json()["is_liked"] is True
                assert like_resp.json()["likes_count"] == 1

                # Unlike
                unlike_resp = await client.post(f"/api/v1/forum/posts/{post_id}/like")
                assert unlike_resp.status_code == 200
                assert unlike_resp.json()["is_liked"] is False
                assert unlike_resp.json()["likes_count"] == 0

                # 5. Add comment
                comment_resp = await client.post(
                    f"/api/v1/forum/posts/{post_id}/comments",
                    json={"content": "Use neem oil spray and crop rotation."},
                )
                assert comment_resp.status_code == 201
                comment_data = comment_resp.json()
                comment_id = comment_data["id"]
                assert comment_data["content"] == "Use neem oil spray and crop rotation."
                assert comment_data["is_author"] is True

                # Check comment count updated on post
                get_post_resp = await client.get(f"/api/v1/forum/posts/{post_id}")
                assert get_post_resp.json()["comments_count"] == 1

                # List comments
                comments_list_resp = await client.get(f"/api/v1/forum/posts/{post_id}/comments")
                assert comments_list_resp.status_code == 200
                assert len(comments_list_resp.json()) == 1

                # 6. Authorization checks with other_user_id
                app.dependency_overrides[get_current_user] = lambda: other_user_id
                app.dependency_overrides[get_optional_current_user] = lambda: other_user_id

                # Non-owner cannot update post -> 403
                non_owner_update = await client.put(
                    f"/api/v1/forum/posts/{post_id}",
                    json={"title": "Hacked Title by Other"},
                )
                assert non_owner_update.status_code == 403

                # Non-owner cannot delete comment -> 403
                non_owner_comment_del = await client.delete(f"/api/v1/forum/comments/{comment_id}")
                assert non_owner_comment_del.status_code == 403

                # Non-owner cannot delete post -> 403
                non_owner_del = await client.delete(f"/api/v1/forum/posts/{post_id}")
                assert non_owner_del.status_code == 403

                # 7. Owner updates and deletes
                app.dependency_overrides[get_current_user] = lambda: user_id
                app.dependency_overrides[get_optional_current_user] = lambda: user_id

                owner_update = await client.put(
                    f"/api/v1/forum/posts/{post_id}",
                    json={"title": "Updated Tomato Farming Guide"},
                )
                assert owner_update.status_code == 200
                assert owner_update.json()["title"] == "Updated Tomato Farming Guide"

                # Owner deletes comment -> 204
                owner_del_comm = await client.delete(f"/api/v1/forum/comments/{comment_id}")
                assert owner_del_comm.status_code == 204
                comment_id = None

                # Check comment count reduced
                get_post_after_del = await client.get(f"/api/v1/forum/posts/{post_id}")
                assert get_post_after_del.json()["comments_count"] == 0

                # Owner deletes post -> 204
                owner_del_post = await client.delete(f"/api/v1/forum/posts/{post_id}")
                assert owner_del_post.status_code == 204
                post_id = None

                # Check post is now 404
                not_found_post = await client.get(f"/api/v1/forum/posts/{post_id or '0'*24}")
                assert not_found_post.status_code == 404

            finally:
                if comment_id:
                    await mongodb.db.forum_comments.delete_one({"_id": ObjectId(comment_id)})
                if post_id:
                    await mongodb.db.forum_posts.delete_one({"_id": ObjectId(post_id)})
                    await mongodb.db.forum_comments.delete_many({"post_id": ObjectId(post_id)})
                app.dependency_overrides.clear()
                app.dependency_overrides.update(original_overrides)
    finally:
        await close_mongo_connection()


def test_forum_api():
    asyncio.run(_verify_forum_api())

