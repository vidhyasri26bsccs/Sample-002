import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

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

  _CommunityPost copyWith({int? likes, bool? isLiked}) {
    return _CommunityPost(
      author: author,
      initials: initials,
      timeAgo: timeAgo,
      category: category,
      title: title,
      body: body,
      likes: likes ?? this.likes,
      replies: replies,
      isLiked: isLiked ?? this.isLiked,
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

  final List<_CommunityPost> _posts = [
    const _CommunityPost(
      author: 'Hannah M.',
      initials: 'HM',
      timeAgo: '2h ago',
      category: 'Daily Care',
      title: 'Gentle morning routines that actually reduce stress',
      body:
          'We started playing soft music and preparing breakfast items the night before. It has made mornings much calmer for both of us.',
      likes: 18,
      replies: 6,
    ),
    const _CommunityPost(
      author: 'David R.',
      initials: 'DR',
      timeAgo: '5h ago',
      category: 'Respite Tips',
      title: 'How I planned my first guilt-free afternoon break',
      body:
          'Leaving a simple one-page note with favorite snacks, medications, and comforting activities helped me relax while the relief aide stepped in.',
      likes: 24,
      replies: 9,
    ),
    const _CommunityPost(
      author: 'Priya S.',
      initials: 'PS',
      timeAgo: '1d ago',
      category: 'Questions',
      title: 'Any tips for encouraging afternoon hydration?',
      body:
          'My mom often refuses plain water in the afternoon. Herbal tea and sliced fruit have helped a little—what works for your family?',
      likes: 11,
      replies: 14,
    ),
    const _CommunityPost(
      author: 'Samira K.',
      initials: 'SK',
      timeAgo: '2d ago',
      category: 'Self-Care',
      title: 'Five quiet minutes on the porch changed my evenings',
      body:
          'I stopped trying to find a full hour for myself and started taking just five minutes of fresh air after dinner. Small pauses really add up.',
      likes: 31,
      replies: 5,
    ),
  ];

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

  void _openPost(_CommunityPost post) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
                  style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Icon(
                      Icons.favorite_outline,
                      size: 18,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text('${post.likes} helpful'),
                    const SizedBox(width: AppSpacing.md),
                    Icon(
                      Icons.chat_bubble_outline,
                      size: 18,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text('${post.replies} replies'),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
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
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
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
