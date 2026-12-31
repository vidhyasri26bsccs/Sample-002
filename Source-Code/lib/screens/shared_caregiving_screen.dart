import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

class _CaregiverWorkload {
  const _CaregiverWorkload({
    required this.name,
    required this.role,
    required this.initials,
    required this.assignedCount,
    required this.completedCount,
  });

  final String name;
  final String role;
  final String initials;
  final int assignedCount;
  final int completedCount;
}

class _SharedItem {
  const _SharedItem({
    required this.title,
    required this.owner,
    required this.time,
    required this.icon,
  });

  final String title;
  final String owner;
  final String time;
  final IconData icon;
}

/// Shared caregiving overview showing assigned responsibilities, upcoming
/// tasks, completed activities, and a simple visual workload balance.
class SharedCaregivingScreen extends StatelessWidget {
  const SharedCaregivingScreen({super.key});

  static const List<_CaregiverWorkload> _caregivers = [
    _CaregiverWorkload(
      name: 'Alex',
      role: 'Primary Caregiver',
      initials: 'AL',
      assignedCount: 5,
      completedCount: 3,
    ),
    _CaregiverWorkload(
      name: 'Jordan',
      role: 'Family Helper',
      initials: 'JO',
      assignedCount: 4,
      completedCount: 2,
    ),
    _CaregiverWorkload(
      name: 'Maya',
      role: 'Certified Aide',
      initials: 'MA',
      assignedCount: 3,
      completedCount: 2,
    ),
  ];

  static const List<_SharedItem> _responsibilities = [
    _SharedItem(
      title: 'Medications & vitals',
      owner: 'Alex',
      time: 'Daily',
      icon: Icons.medication_outlined,
    ),
    _SharedItem(
      title: 'Groceries & meal prep',
      owner: 'Jordan',
      time: 'Mon, Wed, Fri',
      icon: Icons.shopping_bag_outlined,
    ),
    _SharedItem(
      title: 'In-home respite & mobility',
      owner: 'Maya',
      time: 'Tue, Thu, Sat',
      icon: Icons.directions_walk_outlined,
    ),
  ];

  static const List<_SharedItem> _upcoming = [
    _SharedItem(
      title: 'Afternoon walk & mobility',
      owner: 'Alex',
      time: 'Today · 2:30 PM',
      icon: Icons.directions_walk_outlined,
    ),
    _SharedItem(
      title: 'Weekly grocery drop-off',
      owner: 'Jordan',
      time: 'Tomorrow · 11:00 AM',
      icon: Icons.local_grocery_store_outlined,
    ),
    _SharedItem(
      title: 'In-home relief session',
      owner: 'Maya',
      time: 'Sat · 10:00 AM',
      icon: Icons.spa_outlined,
    ),
  ];

  static const List<_SharedItem> _completed = [
    _SharedItem(
      title: 'Morning medication',
      owner: 'Alex',
      time: 'Today · 8:00 AM',
      icon: Icons.check_circle_outline,
    ),
    _SharedItem(
      title: 'Lunch preparation',
      owner: 'Jordan',
      time: 'Today · 12:15 PM',
      icon: Icons.check_circle_outline,
    ),
    _SharedItem(
      title: 'Physical therapy check-in',
      owner: 'Maya',
      time: 'Yesterday · 4:00 PM',
      icon: Icons.check_circle_outline,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final totalAssigned =
        _caregivers.fold<int>(0, (sum, c) => sum + c.assignedCount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shared Caregiving'),
      ),
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            // Workload Overview
            Card(
              color: colorScheme.primaryContainer.withValues(alpha: 0.4),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.balance_outlined,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Weekly Workload Balance',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '$totalAssigned shared tasks across ${_caregivers.length} caregivers',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    for (final member in _caregivers) ...[
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: colorScheme.primaryContainer,
                            child: Text(
                              member.initials,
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
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${member.name} · ${member.role}',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      '${member.completedCount}/${member.assignedCount} done',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: member.assignedCount == 0
                                        ? 0
                                        : member.completedCount /
                                            member.assignedCount,
                                    minHeight: 7,
                                  ),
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
            const SizedBox(height: AppSpacing.lg),

            // Assigned Responsibilities
            _SectionHeader(title: 'Assigned Responsibilities'),
            const SizedBox(height: AppSpacing.sm),
            _SharedItemCard(items: _responsibilities, isCompleted: false),
            const SizedBox(height: AppSpacing.lg),

            // Upcoming Tasks
            _SectionHeader(title: 'Upcoming Tasks'),
            const SizedBox(height: AppSpacing.sm),
            _SharedItemCard(items: _upcoming, isCompleted: false),
            const SizedBox(height: AppSpacing.lg),

            // Completed Activities
            _SectionHeader(title: 'Completed Activities'),
            const SizedBox(height: AppSpacing.sm),
            _SharedItemCard(items: _completed, isCompleted: true),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

class _SharedItemCard extends StatelessWidget {
  const _SharedItemCard({
    required this.items,
    required this.isCompleted,
  });

  final List<_SharedItem> items;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            ListTile(
              leading: Icon(
                items[i].icon,
                color: isCompleted
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
              title: Text(
                items[i].title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                '${items[i].owner} · ${items[i].time}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (i < items.length - 1) const Divider(height: 1),
          ],
        ],
      ),
    );
  }
}
