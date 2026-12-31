import 'package:material_ui/material_ui.dart';

import '../models/community_post.dart';
import '../services/local_store.dart';
import '../utils/id.dart';

/// Offline store for the caregiver community forum: posts, supportive
/// reactions and replies are all kept on-device.
class CommunityStore with ChangeNotifier {
  static const String _storageKey = 'community.posts';

  /// Categories available when browsing and creating posts.
  static const List<String> categories = [
    'Daily Care',
    'Self-Care',
    'Respite Tips',
    'Questions',
    'Support',
  ];

  static const int maxTitleLength = 100;
  static const int maxBodyLength = 300;
  static const int maxCommentLength = 240;

  LocalStore? _store;
  final List<CommunityPost> _posts = [];

  List<CommunityPost> get posts => List.unmodifiable(_posts);

  /// Loads persisted posts, or seeds friendly sample discussions on first run.
  void hydrate(LocalStore store) {
    _store = store;
    _posts.clear();
    if (!store.hasKey(_storageKey)) {
      _posts.addAll(_seedPosts(DateTime.now()));
      _persist();
    } else {
      for (final json in store.getJsonList(_storageKey)) {
        final post = CommunityPost.fromJson(json);
        if (post != null) _posts.add(post);
      }
    }
    notifyListeners();
  }

  CommunityPost? byId(String id) {
    for (final post in _posts) {
      if (post.id == id) return post;
    }
    return null;
  }

  /// Posts filtered by category (`null` or `'All'` returns every post),
  /// newest first.
  List<CommunityPost> postsInCategory(String? category) {
    final list = (category == null || category == 'All')
        ? List<CommunityPost>.of(_posts)
        : _posts.where((post) => post.category == category).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  /// Adds a new post at the top of the feed.
  ///
  /// Throws [ArgumentError] when required fields are empty or too long.
  CommunityPost addPost({
    required String title,
    required String description,
    required String category,
    required String author,
  }) {
    final cleanTitle = title.trim();
    final cleanBody = description.trim();
    if (cleanTitle.isEmpty) {
      throw ArgumentError('Title is required.');
    }
    if (cleanTitle.length > maxTitleLength) {
      throw ArgumentError('Title must be $maxTitleLength characters or fewer.');
    }
    if (cleanBody.isEmpty) {
      throw ArgumentError('Description is required.');
    }
    if (cleanBody.length > maxBodyLength) {
      throw ArgumentError(
        'Description must be $maxBodyLength characters or fewer.',
      );
    }
    if (!categories.contains(category)) {
      throw ArgumentError('Choose a valid category.');
    }

    final post = CommunityPost(
      id: newId('post_'),
      author: author.trim().isEmpty ? 'A caregiver' : author.trim(),
      category: category,
      title: cleanTitle,
      body: cleanBody,
      createdAt: DateTime.now(),
      isMine: true,
    );
    _posts.insert(0, post);
    _commit();
    return post;
  }

  /// Adds a supportive reply. Returns `false` when the message is empty or the
  /// post no longer exists.
  bool addComment(
    String postId, {
    required String author,
    required String message,
  }) {
    final index = _indexOf(postId);
    if (index == -1) return false;
    final clean = message.trim();
    if (clean.isEmpty || clean.length > maxCommentLength) return false;

    final post = _posts[index];
    final updatedComments = [
      ...post.comments,
      PostComment(
        id: newId('comment_'),
        author: author.trim().isEmpty ? 'A caregiver' : author.trim(),
        message: clean,
        createdAt: DateTime.now(),
        isMine: true,
      ),
    ];
    _posts[index] = post.copyWith(comments: updatedComments);
    _commit();
    return true;
  }

  void toggleHelpful(String postId) {
    final index = _indexOf(postId);
    if (index == -1) return;
    final post = _posts[index];
    final next = !post.isMarkedHelpful;
    _posts[index] = post.copyWith(
      isMarkedHelpful: next,
      helpfulCount: (post.helpfulCount + (next ? 1 : -1)).clamp(0, 1 << 30),
    );
    _commit();
  }

  void toggleSendingCare(String postId) {
    final index = _indexOf(postId);
    if (index == -1) return;
    final post = _posts[index];
    final next = !post.isSendingCare;
    _posts[index] = post.copyWith(
      isSendingCare: next,
      careCount: (post.careCount + (next ? 1 : -1)).clamp(0, 1 << 30),
    );
    _commit();
  }

  /// Removes all posts (used when clearing local data).
  void clearAll() {
    _posts.clear();
    _commit();
  }

  int _indexOf(String id) => _posts.indexWhere((post) => post.id == id);

  void _commit() {
    _persist();
    notifyListeners();
  }

  void _persist() {
    _store?.setJsonList(
      _storageKey,
      [for (final post in _posts) post.toJson()],
    );
  }

  /// Sample community discussions with realistic timestamps.
  static List<CommunityPost> _seedPosts(DateTime now) {
    return [
      CommunityPost(
        id: 'seed_post_1',
        author: 'Hannah M.',
        category: 'Daily Care',
        title: 'Gentle morning routines that actually reduce stress',
        body:
            'We started playing soft music and preparing breakfast items the '
            'night before. It has made mornings much calmer for both of us.',
        createdAt: now.subtract(const Duration(hours: 2)),
        helpfulCount: 18,
        careCount: 6,
        comments: [
          PostComment(
            id: 'seed_comment_1',
            author: 'David R.',
            message: 'Preparing breakfast the night before is such a good idea. '
                'Going to try this tomorrow!',
            createdAt: now.subtract(const Duration(hours: 1, minutes: 20)),
          ),
        ],
      ),
      CommunityPost(
        id: 'seed_post_2',
        author: 'David R.',
        category: 'Respite Tips',
        title: 'How I planned my first guilt-free afternoon break',
        body:
            'Leaving a simple one-page note with favorite snacks, medications, '
            'and comforting activities helped me relax while the relief aide '
            'stepped in.',
        createdAt: now.subtract(const Duration(hours: 5)),
        helpfulCount: 24,
        careCount: 9,
        comments: [
          PostComment(
            id: 'seed_comment_2',
            author: 'Samira K.',
            message: 'The one-page note is a great tip. Thank you for sharing.',
            createdAt: now.subtract(const Duration(hours: 4)),
          ),
        ],
      ),
      CommunityPost(
        id: 'seed_post_3',
        author: 'Priya S.',
        category: 'Questions',
        title: 'Any tips for encouraging afternoon hydration?',
        body:
            'My mom often refuses plain water in the afternoon. Herbal tea and '
            'sliced fruit have helped a little—what works for your family?',
        createdAt: now.subtract(const Duration(days: 1)),
        helpfulCount: 11,
        careCount: 3,
        comments: [
          PostComment(
            id: 'seed_comment_3',
            author: 'Hannah M.',
            message: 'We offer warm water with a slice of lemon in a favorite '
                'cup. It seems to feel more like a treat.',
            createdAt: now.subtract(const Duration(hours: 20)),
          ),
        ],
      ),
      CommunityPost(
        id: 'seed_post_4',
        author: 'Samira K.',
        category: 'Self-Care',
        title: 'Five quiet minutes on the porch changed my evenings',
        body:
            'I stopped trying to find a full hour for myself and started taking '
            'just five minutes of fresh air after dinner. Small pauses really '
            'add up.',
        createdAt: now.subtract(const Duration(days: 2)),
        helpfulCount: 31,
        careCount: 7,
      ),
      CommunityPost(
        id: 'seed_post_5',
        author: 'Elena T.',
        category: 'Support',
        title: 'A small reminder: you are allowed to rest',
        body:
            'To everyone caring for someone they love today—your effort matters. '
            'Rest is not something you have to earn.',
        createdAt: now.subtract(const Duration(days: 3)),
        helpfulCount: 27,
        careCount: 14,
      ),
    ];
  }
}

/// Shared community store instance used across the app.
final CommunityStore communityStore = CommunityStore();
