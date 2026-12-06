class ForumCommentModel {
  final String id;
  final String postId;
  final String userId;
  final String authorName;
  final String content;
  final bool isAuthor;
  final DateTime createdAt;

  const ForumCommentModel({
    required this.id,
    required this.postId,
    required this.userId,
    required this.authorName,
    required this.content,
    this.isAuthor = false,
    required this.createdAt,
  });

  factory ForumCommentModel.fromJson(Map<String, dynamic> json) {
    return ForumCommentModel(
      id: (json['id'] ?? '').toString(),
      postId: (json['post_id'] ?? '').toString(),
      userId: (json['user_id'] ?? '').toString(),
      authorName: (json['author_name'] ?? 'Farmer').toString(),
      content: (json['content'] ?? '').toString(),
      isAuthor: json['is_author'] == true,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'post_id': postId,
      'user_id': userId,
      'author_name': authorName,
      'content': content,
      'is_author': isAuthor,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

