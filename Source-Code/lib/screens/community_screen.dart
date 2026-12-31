import 'package:material_ui/material_ui.dart';

import '../models/community_post.dart';
import '../providers/app_settings.dart';
import '../providers/community_store.dart';
import '../theme/app_spacing.dart';
import '../utils/formatters.dart';

/// Community forum where family caregivers can browse advice, experiences,
/// questions, and supportive discussions organized by category.
///
/// Posts, supportive reactions ("Helpful" and "Sending Care") and replies are
/// persisted on-device through [communityStore].
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  String _selectedCategory = 'All';
  String _newPostCategory = CommunityStore.categories.first;

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String? _formError;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _addPost() {
    try {
      communityStore.addPost(
        title: _titleController.text,
        description: _descriptionController.text,
        category: _newPostCategory,
        author: appSettings.displayName,
      );
    } on ArgumentError catch (error) {
      setState(() => _formError = error.message?.toString());
      return;
    }

    setState(() {
      _titleController.clear();
      _descriptionController.clear();
      _formError = null;
      // Make sure the newly created post is visible in the feed.
      _selectedCategory = 'All';
    });
  }

  void _openPost(CommunityPost post) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _PostDetailSheet(postId: post.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([communityStore, appSettings]),
      builder: (context, _) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final categories = ['All', ...CommunityStore.categories];
        final filteredPosts = communityStore.postsInCategory(_selectedCategory);
        final now = DateTime.now();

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
                    AppSpacing.sm,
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
                            key: const Key('post-title-field'),
                            controller: _titleController,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              labelText: 'Title',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextField(
                            key: const Key('post-description-field'),
                            controller: _descriptionController,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              labelText: 'Description',
                              border: OutlineInputBorder(),
                            ),
                            maxLines: 3,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          DropdownButton<String>(
                            key: const Key('post-category-field'),
                            value: _newPostCategory,
                            items: CommunityStore.categories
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
                              padding: const EdgeInsets.only(
                                top: AppSpacing.xs,
                              ),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      for (final category in categories) ...[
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
                  child: filteredPosts.isEmpty
                      ? Center(
                          child: Padding(
                            padding: AppSpacing.screenPadding,
                            child: Text(
                              'No posts in $_selectedCategory yet.\nBe the first to share something helpful.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: AppSpacing.screenPadding,
                          itemCount: filteredPosts.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.sm),
                          itemBuilder: (context, index) {
                            final post = filteredPosts[index];
                            return _PostCard(
                              post: post,
                              authorName: post.isMine
                                  ? appSettings.displayName
                                  : post.author,
                              now: now,
                              onTap: () => _openPost(post),
                              onHelpful: () =>
                                  communityStore.toggleHelpful(post.id),
                              onSendingCare: () =>
                                  communityStore.toggleSendingCare(post.id),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({
    required this.post,
    required this.authorName,
    required this.now,
    required this.onTap,
    required this.onHelpful,
    required this.onSendingCare,
  });

  final CommunityPost post;
  final String authorName;
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback onHelpful;
  final VoidCallback onSendingCare;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: InkWell(
        borderRadius: AppSpacing.cardRadius,
        onTap: onTap,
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
                      initialsFor(authorName),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.isMine ? '$authorName (you)' : authorName,
                          style: theme.textTheme.labelLarge,
                        ),
                        Text(
                          relativeTime(post.createdAt, now: now),
                          style: theme.textTheme.bodySmall?.copyWith(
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
                  _ReactionButton(
                    tooltip: 'Mark as helpful',
                    icon: post.isMarkedHelpful
                        ? Icons.favorite
                        : Icons.favorite_outline,
                    count: post.helpfulCount,
                    active: post.isMarkedHelpful,
                    onTap: onHelpful,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  _ReactionButton(
                    tooltip: 'Send care',
                    icon: post.isSendingCare
                        ? Icons.volunteer_activism
                        : Icons.volunteer_activism_outlined,
                    count: post.careCount,
                    active: post.isSendingCare,
                    onTap: onSendingCare,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Icon(
                    Icons.chat_bubble_outline,
                    size: 17,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '${post.replyCount}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReactionButton extends StatelessWidget {
  const _ReactionButton({
    required this.tooltip,
    required this.icon,
    required this.count,
    required this.active,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final int count;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: 2,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: active
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text('$count', style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

/// Modal sheet showing a full post with supportive reactions and comments.
class _PostDetailSheet extends StatefulWidget {
  const _PostDetailSheet({required this.postId});

  final String postId;

  @override
  State<_PostDetailSheet> createState() => _PostDetailSheetState();
}

class _PostDetailSheetState extends State<_PostDetailSheet> {
  final TextEditingController _commentController = TextEditingController();
  String? _commentError;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submitComment() {
    final success = communityStore.addComment(
      widget.postId,
      author: appSettings.displayName,
      message: _commentController.text,
    );
    if (!success) {
      final text = _commentController.text.trim();
      setState(() {
        _commentError = text.isEmpty
            ? 'Write a short supportive reply first.'
            : 'Replies must be ${CommunityStore.maxCommentLength} characters or fewer.';
      });
      return;
    }
    _commentController.clear();
    setState(() => _commentError = null);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([communityStore, appSettings]),
      builder: (context, _) {
        final post = communityStore.byId(widget.postId);
        if (post == null) return const SizedBox.shrink();

        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final now = DateTime.now();
        final authorName =
            post.isMine ? appSettings.displayName : post.author;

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
                            '${post.isMine ? '$authorName (you)' : authorName} · ${relativeTime(post.createdAt, now: now)}',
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
                                  post.isMarkedHelpful
                                      ? Icons.favorite
                                      : Icons.favorite_outline,
                                  size: 16,
                                ),
                                label: Text('Helpful (${post.helpfulCount})'),
                                selected: post.isMarkedHelpful,
                                onSelected: (_) =>
                                    communityStore.toggleHelpful(post.id),
                              ),
                              FilterChip(
                                avatar: Icon(
                                  post.isSendingCare
                                      ? Icons.volunteer_activism
                                      : Icons.volunteer_activism_outlined,
                                  size: 16,
                                ),
                                label: Text(
                                  'Sending Care (${post.careCount})',
                                ),
                                selected: post.isSendingCare,
                                onSelected: (_) =>
                                    communityStore.toggleSendingCare(post.id),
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
                                      initialsFor(comment.author),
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
                                          '${comment.isMine ? '${appSettings.displayName} (you)' : comment.author} · ${relativeTime(comment.createdAt, now: now)}',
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
                  if (_commentError != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: Text(
                        _commentError!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.error,
                        ),
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const Key('comment-field'),
                          controller: _commentController,
                          textCapitalization: TextCapitalization.sentences,
                          maxLength: CommunityStore.maxCommentLength,
                          decoration: const InputDecoration(
                            hintText: 'Write a supportive reply...',
                            border: OutlineInputBorder(),
                            isDense: true,
                            counterText: '',
                          ),
                          onSubmitted: (_) => _submitComment(),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      IconButton.filled(
                        tooltip: 'Send reply',
                        onPressed: _submitComment,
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
    );
  }
}
