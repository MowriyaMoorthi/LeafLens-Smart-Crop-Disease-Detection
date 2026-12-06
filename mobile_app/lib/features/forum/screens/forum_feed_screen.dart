import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/routes/app_navigator.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/l10n_extension.dart';
import '../../../core/widgets/app_card.dart';
import '../models/forum_post_model.dart';
import '../services/forum_service.dart';

class ForumFeedScreen extends StatefulWidget {
  const ForumFeedScreen({super.key});

  @override
  State<ForumFeedScreen> createState() => _ForumFeedScreenState();
}

class _ForumFeedScreenState extends State<ForumFeedScreen> {
  final _forumService = const ForumService();
  final _searchController = TextEditingController();

  List<ForumPostModel> _posts = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _selectedCategory = 'All';
  bool _onlyMine = false;
  Timer? _debounceTimer;

  static const List<String> _categories = [
    'All',
    'Rice',
    'Wheat',
    'Tomato',
    'Potato',
    'Corn',
    'Cotton',
    'Grapes',
    'Chilli',
  ];

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPosts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final categoryParam = _selectedCategory == 'All' ? null : _selectedCategory;
      final searchParam = _searchController.text.trim().isEmpty ? null : _searchController.text.trim();

      final posts = await _forumService.fetchPosts(
        cropCategory: categoryParam,
        search: searchParam,
        onlyMine: _onlyMine,
      );

      if (!mounted) return;
      setState(() {
        _posts = posts;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = context.l10n.serverError;
      });
    }
  }

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      _loadPosts();
    });
  }

  Future<void> _toggleLike(ForumPostModel post) async {
    final index = _posts.indexWhere((p) => p.id == post.id);
    if (index == -1) return;

    final wasLiked = post.isLikedByMe;
    final prevCount = post.likesCount;

    // Optimistic UI update
    setState(() {
      _posts[index] = post.copyWith(
        isLikedByMe: !wasLiked,
        likesCount: wasLiked ? (prevCount - 1).clamp(0, 999999) : prevCount + 1,
      );
    });

    try {
      final result = await _forumService.toggleLike(post.id);
      if (result != null && mounted) {
        final newIndex = _posts.indexWhere((p) => p.id == post.id);
        if (newIndex != -1) {
          setState(() {
            _posts[newIndex] = _posts[newIndex].copyWith(
              isLikedByMe: result['is_liked'] == true,
              likesCount: (result['likes_count'] as num?)?.toInt() ?? _posts[newIndex].likesCount,
            );
          });
        }
      }
    } catch (_) {
      // Revert if error
      if (mounted) {
        final newIndex = _posts.indexWhere((p) => p.id == post.id);
        if (newIndex != -1) {
          setState(() {
            _posts[newIndex] = _posts[newIndex].copyWith(
              isLikedByMe: wasLiked,
              likesCount: prevCount,
            );
          });
        }
      }
    }
  }

  Future<void> _openPostDetail(ForumPostModel post) async {
    final refreshNeeded = await AppNavigator.pushNamed<dynamic>(
      context,
      AppRoutes.forumPostDetail,
      arguments: post,
    );

    if (refreshNeeded == true || refreshNeeded is ForumPostModel) {
      _loadPosts();
    }
  }

  Future<void> _openCreatePost() async {
    final created = await AppNavigator.pushNamed<dynamic>(
      context,
      AppRoutes.forumCreatePost,
    );

    if (created != null) {
      _loadPosts();
    }
  }

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.communityForum),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: l10n.refresh,
            onPressed: _loadPosts,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreatePost,
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_comment_rounded, color: Colors.white),
        label: Text(l10n.createPost, style: const TextStyle(color: Colors.white)),
      ),
      body: Column(
        children: [
          // Feed Segment Tabs (All Discussions vs My Discussions)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: SegmentedButton<bool>(
                    segments: [
                      ButtonSegment<bool>(
                        value: false,
                        label: Text(l10n.allPosts),
                        icon: const Icon(Icons.public_rounded, size: 16),
                      ),
                      ButtonSegment<bool>(
                        value: true,
                        label: Text(l10n.myPosts),
                        icon: const Icon(Icons.person_rounded, size: 16),
                      ),
                    ],
                    selected: {_onlyMine},
                    onSelectionChanged: (Set<bool> newSelection) {
                      setState(() {
                        _onlyMine = newSelection.first;
                      });
                      _loadPosts();
                    },
                    style: SegmentedButton.styleFrom(
                      selectedBackgroundColor: AppColors.primaryLight.withValues(alpha: 0.2),
                      selectedForegroundColor: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Search & Filter Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: l10n.searchPostsHint,
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 20),
                        onPressed: () {
                          _searchController.clear();
                          _loadPosts();
                        },
                      )
                    : null,
                filled: true,
                fillColor: Theme.of(context).cardColor,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Categories horizontal chips
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = _selectedCategory == category;
                return ChoiceChip(
                  label: Text(category == 'All' ? l10n.allCrops : category),
                  selected: isSelected,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : null,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 13,
                  ),
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedCategory = category);
                      _loadPosts();
                    }
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 6),

          // Feed Content
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadPosts,
              child: _buildBody(l10n),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(dynamic l10n) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded, size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadPosts,
                icon: const Icon(Icons.refresh),
                label: Text(l10n.retry),
              ),
            ],
          ),
        ),
      );
    }

    if (_posts.isEmpty) {
      final title = _onlyMine ? l10n.noMyPostsTitle : l10n.noPostsFound;
      final subtitle = _onlyMine ? l10n.noMyPostsSubtitle : l10n.noPostsSubtitle;

      return Center(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _onlyMine ? Icons.person_outline_rounded : Icons.forum_outlined,
                size: 64,
                color: AppColors.primary,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: _openCreatePost,
                icon: const Icon(Icons.add),
                label: Text(l10n.createPost),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
      itemCount: _posts.length,
      itemBuilder: (context, index) {
        final post = _posts[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AppCard(
            onTap: () => _openPostDetail(post),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Author row & category chip
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: AppColors.primaryLight.withValues(alpha: 0.2),
                      child: Text(
                        post.authorName.isNotEmpty
                            ? post.authorName[0].toUpperCase()
                            : 'F',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            post.authorName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            _formatDate(post.createdAt),
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        post.cropCategory,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Title
                Text(
                  post.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),

                // Description excerpt
                Text(
                  post.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: Colors.black87, height: 1.3),
                ),
                const SizedBox(height: 12),
                const Divider(),

                // Likes & Comments Count Row
                Row(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _toggleLike(post),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              post.isLikedByMe ? Icons.favorite : Icons.favorite_border,
                              color: post.isLikedByMe ? Colors.red : Colors.grey,
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${post.likesCount}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: post.isLikedByMe ? Colors.red : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.mode_comment_outlined, size: 18, color: Colors.grey),
                        const SizedBox(width: 6),
                        Text(
                          '${post.commentsCount}',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
