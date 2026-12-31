import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

class _PostComment {
  const _PostComment({
    required this.author,
    required this.initials,
    required this.timeAgo,
    required this.message,
  });

  final String author;
  final String initials;
  final String timeAgo;
  final String message;
}

class _CommunityPost {
  const _CommunityPost({
    required this.author,
    required this.initials,
    required this.timeAgo,
    required this.category,
    required this.title,
    required this.body,
    required this.likes,
    required this.replies,
    this.isLiked = false,
    this.careCount = 3,
    this.isCared = false,
    this.comments = const [],
  });

  final String author;
  final String initials;
  final String timeAgo;
  final String category;
  final String title;
  final String body;
  final int likes;
  final int replies;
  final bool isLiked;
  final int careCount;
  final bool isCared;
  final List<_PostComment> comments;

  _CommunityPost copyWith({
    int? likes,
    bool? isLiked,
    int? careCount,
    bool? isCared,
    int? replies,
    List<_PostComment>? comments,
  }) {
    return _CommunityPost(
      author: author,
      initials: initials,
      timeAgo: timeAgo,
      category: category,
      title: title,
      body: body,
      likes: likes ?? this.likes,
      replies: replies ?? this.replies,
      isLiked: isLiked ?? this.isLiked,
      careCount: careCount ?? this.careCount,
      isCared: isCared ?? this.isCared,
      comments: comments ?? this.comments,
    );
  }
}

/// Community forum where family caregivers can browse advice, experiences,
/// questions, and supportive discussions organized by category.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  static const List<String> _categories = [
    'All',
    'Daily Care',
    'Self-Care',
    'Respite Tips',
    'Questions',
  ];

  String _selectedCategory = 'All';

  /// Categories a newly created community post can be filed under.
  static const List<String> _postCategories = [
    'Daily Care',
    'Self-Care',
    'Respite Tips',
    'Questions',
  ];

  String _newPostCategory = _postCategories.first;

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String? _formError;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  final List<_CommunityPost> _posts = [
    const _CommunityPost(
      author: 'Hannah M.',
      initials: 'HM',
      timeAgo: '2h ago',
      category: 'Daily Care',
      title: 'Gentle morning routines that actually reduce stress',
      body: 'We started playing soft music and preparing breakfast items the night before. It has made mornings much calmer for both of us.',
      likes: 18,
      replies: 6,
    ),
    const _CommunityPost(
      author: 'David R.',
      initials: 'DR',
      timeAgo: '5h ago',
      category: 'Respite Tips',
      title: 'How I planned my first guilt-free afternoon break',
      body: 'Leaving a simple one-page note with favorite snacks, medications, and comforting activities helped me relax while the relief aide stepped in.',
      likes: 24,
      replies: 9,
    ),
    const _CommunityPost(
      author: 'Priya S.',
      initials: 'PS',
      timeAgo: '1d ago',
      category: 'Questions',
      title: 'Any tips for encouraging afternoon hydration?',
      body: 'My mom often refuses plain water in the afternoon. Herbal tea and sliced fruit have helped a little—what works for your family?',
      likes: 11,
      replies: 14,
    ),
    const _CommunityPost(
      author: 'Samira K.',
      initials: 'SK',
      timeAgo: '2d ago',
      category: 'Self-Care',
      title: 'Five quiet minutes on the porch changed my evenings',
      body: 'I stopped trying to find a full hour for myself and started taking just five minutes of fresh air after dinner. Small pauses really add up.',
      likes: 31,
      replies: 5,
    ),
  ];

  void _addPost() {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    if (title.isEmpty) {
      setState(() => _formError = 'Title is required.');
      return;
    }
    if (title.length > 100) {
      setState(() => _formError = 'Title must be 100 characters or fewer.');
      return;
    }
    if (description.isEmpty) {
      setState(() => _formError = 'Description is required.');
      return;
    }
    if (description.length > 300) {
      setState(
        () => _formError = 'Description must be 300 characters or fewer.',
      );
      return;
    }

    setState(() {
      _posts.insert(
        0,
        _CommunityPost(
          author: 'You',
          initials: 'YO',
          timeAgo: 'just now',
          category: _newPostCategory,
          title: title,
          body: description,
          likes: 0,
          replies: 0,
        ),
      );
      _titleController.clear();
      _descriptionController.clear();
      _formError = null;
    });
  }

  void _toggleLike(_CommunityPost post) {
    final index = _posts.indexOf(post);
    if (index == -1) return;
    setState(() {
      final nowLiked = !post.isLiked;
      _posts[index] = post.copyWith(
        isLiked: nowLiked,
        likes: nowLiked ? post.likes + 1 : post.likes - 1,
      );
    });
  }

  void _toggleCare(int index) {
    final post = _posts[index];
    setState(() {
      final nowCared = !post.isCared;
      _posts[index] = post.copyWith(
        isCared: nowCared,
        careCount: nowCared ? post.careCount + 1 : post.careCount - 1,
      );
    });
  }

  void _openPost(_CommunityPost initialPost) {
    final index = _posts.indexOf(initialPost);
    if (index == -1) return;
    final commentController = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final post = _posts[index];
          final theme = Theme.of(context);
          final colorScheme = theme.colorScheme;

          void submitComment() {
            final text = commentController.text.trim();
            if (text.isEmpty) return;
            final updatedComments = [
              ...post.comments,
              _PostComment(
                author: 'Alex',
                initials: 'AL',
                timeAgo: 'Just now',
                message: text,
              ),
            ];
            setState(() {
              _posts[index] = post.copyWith(
                comments: updatedComments,
                replies: updatedComments.length,
              );
            });
            setModalState(() {});
            commentController.clear();
          }

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                MediaQuery.of(context).viewInsets.bottom + AppSpacing.md,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.78,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Chip(
                              visualDensity: VisualDensity.compact,
                              label: Text(post.category),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              post.title,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              '${post.author} · ${post.timeAgo}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              post.body,
                              style: theme.textTheme.bodyLarge
                                  ?.copyWith(height: 1.5),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Wrap(
                              spacing: AppSpacing.sm,
                              children: [
                                FilterChip(
                                  avatar: Icon(
                                    post.isLiked
                                        ? Icons.favorite
                                        : Icons.favorite_outline,
                                    size: 16,
                                  ),
                                  label: Text('Helpful (${post.likes})'),
                                  selected: post.isLiked,
                                  onSelected: (_) {
                                    _toggleLike(post);
                                    setModalState(() {});
                                  },
                                ),
                                FilterChip(
                                  avatar: Icon(
                                    post.isCared
                                        ? Icons.volunteer_activism
                                        : Icons.volunteer_activism_outlined,
                                    size: 16,
                                  ),
                                  label:
                                      Text('Sending Care (${post.careCount})'),
                                  selected: post.isCared,
                                  onSelected: (_) {
                                    _toggleCare(index);
                                    setModalState(() {});
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            const Divider(),
                            Text(
                              'Comments (${post.comments.length})',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            if (post.comments.isEmpty)
                              Text(
                                'Be the first to leave a kind, supportive reply.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              )
                            else
                              for (final comment in post.comments) ...[
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                      radius: 14,
                                      backgroundColor:
                                          colorScheme.secondaryContainer,
                                      child: Text(
                                        comment.initials,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color:
                                              colorScheme.onSecondaryContainer,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${comment.author} · ${comment.timeAgo}',
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color:
                                                  colorScheme.onSurfaceVariant,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            comment.message,
                                            style: theme.textTheme.bodyMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.sm),
                              ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: commentController,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              hintText: 'Write a supportive reply...',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            onSubmitted: (_) => submitComment(),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        IconButton.filled(
                          tooltip: 'Send reply',
                          onPressed: submitComment,
                          icon: const Icon(Icons.send_rounded),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ).whenComplete(commentController.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final filteredPosts = _selectedCategory == 'All'
        ? _posts
        : _posts.where((p) => p.category == _selectedCategory).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Community',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Advice, experiences, and warm support from fellow caregivers.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Create a post',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Title',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      DropdownButton<String>(
                        value: _newPostCategory,
                        items: _postCategories
                            .map(
                              (category) => DropdownMenuItem(
                                value: category,
                                child: Text(category),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _newPostCategory = value);
                          }
                        },
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      FilledButton(
                        onPressed: _addPost,
                        child: const Text('Add post'),
                      ),
                      if (_formError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xs),
                          child: Text(
                            _formError!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.error,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  for (final category in _categories) ...[
                    FilterChip(
                      label: Text(category),
                      selected: _selectedCategory == category,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = category),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: ListView.separated(
                padding: AppSpacing.screenPadding,
                itemCount: filteredPosts.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final post = filteredPosts[index];

                  return Card(
                    child: InkWell(
                      borderRadius: AppSpacing.cardRadius,
                      onTap: () => _openPost(post),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: colorScheme.primaryContainer,
                                  child: Text(
                                    post.initials,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colorScheme.onPrimaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        post.author,
                                        style: theme.textTheme.labelLarge,
                                      ),
                                      Text(
                                        post.timeAgo,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color:
                                                  colorScheme.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                    vertical: AppSpacing.xs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colorScheme.secondaryContainer,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    post.category,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colorScheme.onSecondaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              post.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              post.body,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: [
                                InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () => _toggleLike(post),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.xs,
                                      vertical: 2,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          post.isLiked
                                              ? Icons.favorite
                                              : Icons.favorite_outline,
                                          size: 18,
                                          color: post.isLiked
                                              ? colorScheme.primary
                                              : colorScheme.onSurfaceVariant,
                                        ),
                                        const SizedBox(width: AppSpacing.xs),
                                        Text(
                                          '${post.likes}',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Icon(
                                  Icons.chat_bubble_outline,
                                  size: 17,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Text(
                                  '${post.replies}',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
