import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/app/routes/app_router.dart';
import 'package:mobile_app/app/routes/app_routes.dart';
import 'package:mobile_app/features/forum/models/forum_comment_model.dart';
import 'package:mobile_app/features/forum/models/forum_post_model.dart';
import 'package:mobile_app/features/forum/screens/create_post_screen.dart';
import 'package:mobile_app/features/forum/screens/forum_feed_screen.dart';
import 'package:mobile_app/features/forum/screens/post_detail_screen.dart';
import 'package:mobile_app/l10n/generated/app_localizations.dart';

Widget _buildTestApp(Widget child) {
  return MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

void main() {
  group('ForumPostModel', () {
    test('serializes to and from JSON correctly', () {
      final now = DateTime.utc(2026, 3, 15, 10, 0);
      final json = {
        'id': 'post-123',
        'user_id': 'user-456',
        'author_name': 'Ramesh Kumar',
        'title': 'Best Organic Spray for Tomato Blight',
        'description': 'Has anyone tried neem oil with liquid soap for blight control?',
        'crop_category': 'Tomato',
        'likes_count': 5,
        'comments_count': 3,
        'is_liked_by_me': true,
        'is_author': true,
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      };

      final post = ForumPostModel.fromJson(json);

      expect(post.id, 'post-123');
      expect(post.userId, 'user-456');
      expect(post.authorName, 'Ramesh Kumar');
      expect(post.title, 'Best Organic Spray for Tomato Blight');
      expect(post.description, 'Has anyone tried neem oil with liquid soap for blight control?');
      expect(post.cropCategory, 'Tomato');
      expect(post.likesCount, 5);
      expect(post.commentsCount, 3);
      expect(post.isLikedByMe, true);
      expect(post.isAuthor, true);

      final serialized = post.toJson();
      expect(serialized['id'], 'post-123');
      expect(serialized['title'], 'Best Organic Spray for Tomato Blight');
      expect(serialized['crop_category'], 'Tomato');
    });

    test('copyWith updates specified fields', () {
      final now = DateTime.utc(2026, 3, 15);
      final post = ForumPostModel(
        id: '1',
        userId: 'u1',
        authorName: 'Suresh',
        title: 'Original Title',
        description: 'Original Desc',
        cropCategory: 'Rice',
        createdAt: now,
        updatedAt: now,
      );

      final updated = post.copyWith(
        title: 'New Title',
        likesCount: 10,
        isLikedByMe: true,
      );

      expect(updated.id, '1');
      expect(updated.title, 'New Title');
      expect(updated.likesCount, 10);
      expect(updated.isLikedByMe, true);
      expect(updated.description, 'Original Desc');
    });
  });

  group('ForumCommentModel', () {
    test('serializes to and from JSON correctly', () {
      final now = DateTime.utc(2026, 3, 15, 12, 0);
      final json = {
        'id': 'comment-1',
        'post_id': 'post-123',
        'user_id': 'user-789',
        'author_name': 'Anita Devi',
        'content': 'Neem oil works very well when sprayed in early morning.',
        'is_author': false,
        'created_at': now.toIso8601String(),
      };

      final comment = ForumCommentModel.fromJson(json);
      expect(comment.id, 'comment-1');
      expect(comment.postId, 'post-123');
      expect(comment.authorName, 'Anita Devi');
      expect(comment.content, 'Neem oil works very well when sprayed in early morning.');
      expect(comment.isAuthor, false);

      final serialized = comment.toJson();
      expect(serialized['content'], 'Neem oil works very well when sprayed in early morning.');
      expect(serialized['is_author'], false);
    });
  });

  group('Forum Routing', () {
    final now = DateTime.utc(2026, 3, 15);
    final dummyPost = ForumPostModel(
      id: 'p1',
      userId: 'u1',
      authorName: 'Farmer Joe',
      title: 'Healthy Wheat Tips',
      description: 'Tips for winter wheat sowing.',
      cropCategory: 'Wheat',
      createdAt: now,
      updatedAt: now,
    );

    test('generates forum feed route', () {
      final route = AppRouter.onGenerateRoute(
        const RouteSettings(name: AppRoutes.forum),
      );
      expect(route, isA<PageRoute<dynamic>>());
    });

    test('generates create post route', () {
      final route = AppRouter.onGenerateRoute(
        const RouteSettings(name: AppRoutes.forumCreatePost),
      );
      expect(route, isA<PageRoute<dynamic>>());
    });

    test('generates post detail route with post argument', () {
      final route = AppRouter.onGenerateRoute(
        RouteSettings(name: AppRoutes.forumPostDetail, arguments: dummyPost),
      );
      expect(route, isA<PageRoute<dynamic>>());
    });

    test('generates edit post route with post argument', () {
      final route = AppRouter.onGenerateRoute(
        RouteSettings(name: AppRoutes.forumEditPost, arguments: dummyPost),
      );
      expect(route, isA<PageRoute<dynamic>>());
    });
  });

  group('Forum UI Widgets', () {
    testWidgets('ForumFeedScreen renders segmented button for All and My posts', (tester) async {
      await tester.pumpWidget(_buildTestApp(const ForumFeedScreen()));
      await tester.pump();

      expect(find.byType(SegmentedButton<bool>), findsOneWidget);
      expect(find.text('All Discussions'), findsOneWidget);
      expect(find.text('My Discussions'), findsOneWidget);
    });

    testWidgets('CreatePostScreen renders input fields', (tester) async {
      await tester.pumpWidget(_buildTestApp(const CreatePostScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(TextFormField), findsNWidgets(2)); // Title and Description
      expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
    });

    testWidgets('PostDetailScreen renders post details', (tester) async {
      final now = DateTime.utc(2026, 3, 15);
      final dummyPost = ForumPostModel(
        id: 'p1',
        userId: 'u1',
        authorName: 'Ravi Kumar',
        title: 'Cotton Pest Management',
        description: 'How to control pink bollworm organically?',
        cropCategory: 'Cotton',
        likesCount: 7,
        commentsCount: 2,
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(_buildTestApp(PostDetailScreen(post: dummyPost)));
      await tester.pump();

      expect(find.text('Cotton Pest Management'), findsOneWidget);
      expect(find.text('How to control pink bollworm organically?'), findsOneWidget);
      expect(find.text('Cotton'), findsOneWidget);
      expect(find.text('Ravi Kumar'), findsOneWidget);
    });
  });
}
