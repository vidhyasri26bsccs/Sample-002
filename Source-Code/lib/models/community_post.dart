/// A supportive reply on a community post.
class PostComment {
  const PostComment({
    required this.id,
    required this.author,
    required this.message,
    required this.createdAt,
    this.isMine = false,
  });

  final String id;
  final String author;
  final String message;
  final DateTime createdAt;

  /// `true` when written by the current user on this device.
  final bool isMine;

  Map<String, dynamic> toJson() => {
        'id': id,
        'author': author,
        'message': message,
        'createdAt': createdAt.toIso8601String(),
        'isMine': isMine,
      };

  static PostComment? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final author = json['author'];
    final message = json['message'];
    final createdAt = DateTime.tryParse(json['createdAt'] as String? ?? '');
    if (id is! String ||
        author is! String ||
        message is! String ||
        createdAt == null) {
      return null;
    }
    return PostComment(
      id: id,
      author: author,
      message: message,
      createdAt: createdAt,
      isMine: json['isMine'] == true,
    );
  }
}

/// A community forum post written by a family caregiver.
class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.author,
    required this.category,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isMine = false,
    this.helpfulCount = 0,
    this.isMarkedHelpful = false,
    this.careCount = 0,
    this.isSendingCare = false,
    this.comments = const [],
  });

  final String id;
  final String author;
  final String category;
  final String title;
  final String body;
  final DateTime createdAt;

  /// `true` when written by the current user on this device.
  final bool isMine;
  final int helpfulCount;
  final bool isMarkedHelpful;
  final int careCount;
  final bool isSendingCare;
  final List<PostComment> comments;

  int get replyCount => comments.length;

  CommunityPost copyWith({
    int? helpfulCount,
    bool? isMarkedHelpful,
    int? careCount,
    bool? isSendingCare,
    List<PostComment>? comments,
  }) {
    return CommunityPost(
      id: id,
      author: author,
      category: category,
      title: title,
      body: body,
      createdAt: createdAt,
      isMine: isMine,
      helpfulCount: helpfulCount ?? this.helpfulCount,
      isMarkedHelpful: isMarkedHelpful ?? this.isMarkedHelpful,
      careCount: careCount ?? this.careCount,
      isSendingCare: isSendingCare ?? this.isSendingCare,
      comments: comments ?? this.comments,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'author': author,
        'category': category,
        'title': title,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'isMine': isMine,
        'helpfulCount': helpfulCount,
        'isMarkedHelpful': isMarkedHelpful,
        'careCount': careCount,
        'isSendingCare': isSendingCare,
        'comments': [for (final comment in comments) comment.toJson()],
      };

  static CommunityPost? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final author = json['author'];
    final category = json['category'];
    final title = json['title'];
    final body = json['body'];
    final createdAt = DateTime.tryParse(json['createdAt'] as String? ?? '');
    if (id is! String ||
        author is! String ||
        category is! String ||
        title is! String ||
        body is! String ||
        createdAt == null) {
      return null;
    }

    final rawComments = json['comments'];
    final comments = <PostComment>[];
    if (rawComments is List) {
      for (final raw in rawComments) {
        if (raw is Map) {
          final parsed = PostComment.fromJson(Map<String, dynamic>.from(raw));
          if (parsed != null) comments.add(parsed);
        }
      }
    }

    return CommunityPost(
      id: id,
      author: author,
      category: category,
      title: title,
      body: body,
      createdAt: createdAt,
      isMine: json['isMine'] == true,
      helpfulCount: (json['helpfulCount'] as num?)?.toInt() ?? 0,
      isMarkedHelpful: json['isMarkedHelpful'] == true,
      careCount: (json['careCount'] as num?)?.toInt() ?? 0,
      isSendingCare: json['isSendingCare'] == true,
      comments: comments,
    );
  }
}
