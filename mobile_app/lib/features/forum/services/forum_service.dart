import 'dart:convert';

import '../../../core/network/api_service.dart';
import '../models/forum_comment_model.dart';
import '../models/forum_post_model.dart';

class ForumService {
  const ForumService();

  Future<List<ForumPostModel>> fetchPosts({
    String? cropCategory,
    String? search,
    bool onlyMine = false,
    int skip = 0,
    int limit = 20,
  }) async {
    final response = await ApiService.getForumPosts(
      cropCategory: cropCategory,
      search: search,
      onlyMine: onlyMine,
      skip: skip,
      limit: limit,
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map((item) => ForumPostModel.fromJson(item))
            .toList();
      }
    }
    return [];
  }

  Future<ForumPostModel?> fetchPost(String postId) async {
    final response = await ApiService.getForumPost(postId);
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return ForumPostModel.fromJson(decoded);
      }
    }
    return null;
  }

  Future<ForumPostModel?> createPost({
    required String title,
    required String description,
    required String cropCategory,
  }) async {
    final response = await ApiService.createForumPost(
      title: title,
      description: description,
      cropCategory: cropCategory,
    );

    if (response.statusCode == 201) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return ForumPostModel.fromJson(decoded);
      }
    }
    return null;
  }

  Future<ForumPostModel?> updatePost(
    String postId, {
    String? title,
    String? description,
    String? cropCategory,
  }) async {
    final response = await ApiService.updateForumPost(
      postId,
      title: title,
      description: description,
      cropCategory: cropCategory,
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return ForumPostModel.fromJson(decoded);
      }
    }
    return null;
  }

  Future<bool> deletePost(String postId) async {
    final response = await ApiService.deleteForumPost(postId);
    return response.statusCode == 204;
  }

  Future<Map<String, dynamic>?> toggleLike(String postId) async {
    final response = await ApiService.toggleForumPostLike(postId);
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    }
    return null;
  }

  Future<List<ForumCommentModel>> fetchComments(String postId) async {
    final response = await ApiService.getForumComments(postId);
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map((item) => ForumCommentModel.fromJson(item))
            .toList();
      }
    }
    return [];
  }

  Future<ForumCommentModel?> addComment(String postId, String content) async {
    final response = await ApiService.createForumComment(postId, content: content);
    if (response.statusCode == 201) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return ForumCommentModel.fromJson(decoded);
      }
    }
    return null;
  }

  Future<bool> deleteComment(String commentId) async {
    final response = await ApiService.deleteForumComment(commentId);
    return response.statusCode == 204;
  }
}

