import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

enum _RespiteStatus { upcoming, completed, cancelled }

class _RespiteSession {
  const _RespiteSession({
    required this.title,
    required this.dateTime,
    required this.duration,
    required this.provider,
    required this.location,
    required this.status,
  });

  final String title;
  final String dateTime;
  final String duration;
  final String provider;
  final String location;
  final _RespiteStatus status;
}

/// Respite dashboard where caregivers can view their scheduled breaks
/// grouped into Upcoming, Completed, and Cancelled sessions.
class RespiteScreen extends StatelessWidget {
  const RespiteScreen({super.key});

  static const List<_RespiteSession> _sessions = [
    _RespiteSession(
      title: 'In-Home Relief Care',
      dateTime: 'Tomorrow · 10:00 AM – 1:00 PM',
      duration: '3 hrs',
      provider: 'Maya Lin, Certified Aide',
      location: 'Home',
      status: _RespiteStatus.upcoming,
    ),
    _RespiteSession(
      title: 'Weekend Support Afternoon',
      dateTime: 'Sat, Jan 2 · 2:00 PM – 6:00 PM',
      duration: '4 hrs',
      provider: 'CareCircle Local Team',
      location: 'Home',
      status: _RespiteStatus.upcoming,
    ),
    _RespiteSession(
      title: 'Evening Walk & Companionship',
      dateTime: 'Mon, Jan 4 · 5:00 PM – 7:00 PM',
      duration: '2 hrs',
      provider: 'Daniel Brooks, Companion',
      location: 'Neighborhood Park',
      status: _RespiteStatus.upcoming,
    ),
    _RespiteSession(
      title: 'Morning Coffee Break Relief',
      dateTime: 'Mon, Dec 28 · 9:30 AM – 12:30 PM',
      duration: '3 hrs',
      provider: 'Maya Lin, Certified Aide',
      location: 'Home',
      status: _RespiteStatus.completed,
    ),
    _RespiteSession(
      title: 'Day Center Social Session',
      dateTime: 'Wed, Dec 23 · 10:00 AM – 3:00 PM',
      duration: '5 hrs',
      provider: 'Sunnyvale Senior Center',
      location: 'Community Center',
      status: _RespiteStatus.completed,
    ),
    _RespiteSession(
      title: 'Holiday Afternoon Cover',
      dateTime: 'Fri, Dec 25 · 1:00 PM – 4:00 PM',
      duration: '3 hrs',
      provider: 'CareCircle Local Team',
      location: 'Home',
      status: _RespiteStatus.cancelled,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final upcoming = _sessions
        .where((s) => s.status == _RespiteStatus.upcoming)
        .toList();
    final completed = _sessions
        .where((s) => s.status == _RespiteStatus.completed)
        .toList();
    final cancelled = _sessions
        .where((s) => s.status == _RespiteStatus.cancelled)
        .toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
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
                      'Respite',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'View your scheduled breaks and relief care sessions.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              TabBar(
                tabs: [
                  Tab(text: 'Upcoming (${upcoming.length})'),
                  Tab(text: 'Completed (${completed.length})'),
                  Tab(text: 'Cancelled (${cancelled.length})'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _SessionList(
                      sessions: upcoming,
                      emptyMessage: 'No upcoming respite sessions scheduled.',
                    ),
                    _SessionList(
                      sessions: completed,
                      emptyMessage: 'No completed respite sessions yet.',
                    ),
                    _SessionList(
                      sessions: cancelled,
                      emptyMessage: 'No cancelled respite sessions.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SessionList extends StatelessWidget {
  const _SessionList({
    required this.sessions,
    required this.emptyMessage,
  });

  final List<_RespiteSession> sessions;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (sessions.isEmpty) {
      return Center(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Text(
            emptyMessage,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: AppSpacing.screenPadding,
      itemCount: sessions.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) => _RespiteSessionCard(
        session: sessions[index],
      ),
    );
  }
}

class _RespiteSessionCard extends StatelessWidget {
  const _RespiteSessionCard({required this.session});

  final _RespiteSession session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final (statusLabel, statusBg, statusFg, icon) = switch (session.status) {
      _RespiteStatus.upcoming => (
          'Upcoming',
          colorScheme.primaryContainer,
          colorScheme.onPrimaryContainer,
          Icons.event_available_outlined,
        ),
      _RespiteStatus.completed => (
          'Completed',
          colorScheme.secondaryContainer,
          colorScheme.onSecondaryContainer,
          Icons.check_circle_outline,
        ),
      _RespiteStatus.cancelled => (
          'Cancelled',
          colorScheme.errorContainer,
          colorScheme.onErrorContainer,
          Icons.cancel_outlined,
        ),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: statusFg),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    session.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    statusLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: statusFg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Icon(
                  Icons.schedule_outlined,
                  size: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    '${session.dateTime} · ${session.duration}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Icon(
                  Icons.person_outline,
                  size: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    session.provider,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    session.location,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
