class ForumPostModel {
  final String id;
  final String userId;
  final String authorName;
  final String title;
  final String description;
  final String cropCategory;
  final int likesCount;
  final int commentsCount;
  final bool isLikedByMe;
  final bool isAuthor;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ForumPostModel({
    required this.id,
    required this.userId,
    required this.authorName,
    required this.title,
    required this.description,
    required this.cropCategory,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.isLikedByMe = false,
    this.isAuthor = false,
    required this.createdAt,
    required this.updatedAt,
  });

  ForumPostModel copyWith({
    String? id,
    String? userId,
    String? authorName,
    String? title,
    String? description,
    String? cropCategory,
    int? likesCount,
    int? commentsCount,
    bool? isLikedByMe,
    bool? isAuthor,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ForumPostModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      authorName: authorName ?? this.authorName,
      title: title ?? this.title,
      description: description ?? this.description,
      cropCategory: cropCategory ?? this.cropCategory,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      isLikedByMe: isLikedByMe ?? this.isLikedByMe,
      isAuthor: isAuthor ?? this.isAuthor,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory ForumPostModel.fromJson(Map<String, dynamic> json) {
    return ForumPostModel(
      id: (json['id'] ?? '').toString(),
      userId: (json['user_id'] ?? '').toString(),
      authorName: (json['author_name'] ?? 'Farmer').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      cropCategory: (json['crop_category'] ?? 'General').toString(),
      likesCount: (json['likes_count'] as num?)?.toInt() ?? 0,
      commentsCount: (json['comments_count'] as num?)?.toInt() ?? 0,
      isLikedByMe: json['is_liked_by_me'] == true,
      isAuthor: json['is_author'] == true,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'author_name': authorName,
      'title': title,
      'description': description,
      'crop_category': cropCategory,
      'likes_count': likesCount,
      'comments_count': commentsCount,
      'is_liked_by_me': isLikedByMe,
      'is_author': isAuthor,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

