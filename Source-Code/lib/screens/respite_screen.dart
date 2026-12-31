import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import 'add_respite_screen.dart';

enum _RespiteStatus { upcoming, completed, cancelled }

class _RespiteSession {
  const _RespiteSession({
    required this.title,
    required this.dateTime,
    required this.duration,
    required this.provider,
    required this.location,
    required this.status,
    this.date,
    this.startTime,
    this.notes,
  });

  final String title;
  final String dateTime;
  final String duration;
  final String provider;
  final String location;
  final _RespiteStatus status;
  final DateTime? date;
  final TimeOfDay? startTime;
  final String? notes;

  _RespiteSession copyWith({
    String? title,
    String? dateTime,
    DateTime? date,
    TimeOfDay? startTime,
    String? notes,
  }) {
    return _RespiteSession(
      title: title ?? this.title,
      dateTime: dateTime ?? this.dateTime,
      duration: duration,
      provider: provider,
      location: location,
      status: status,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      notes: notes,
    );
  }
}

/// Respite dashboard where caregivers can view their scheduled breaks
/// grouped into Upcoming, Completed, and Cancelled sessions.
class RespiteScreen extends StatefulWidget {
  const RespiteScreen({super.key});

  @override
  State<RespiteScreen> createState() => _RespiteScreenState();
}

class _RespiteScreenState extends State<RespiteScreen> {
  static const List<String> _leadTimeOptions = [
    '15 min before',
    '30 min before',
    '1 hour before',
    '1 day before',
  ];

  bool _remindersEnabled = true;
  String _reminderLeadTime = '30 min before';
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;

  final List<_RespiteSession> _sessions = [
    const _RespiteSession(
      title: 'In-Home Relief Care',
      dateTime: 'Tomorrow · 10:00 AM – 1:00 PM',
      duration: '3 hrs',
      provider: 'Maya Lin, Certified Aide',
      location: 'Home',
      status: _RespiteStatus.upcoming,
    ),
    const _RespiteSession(
      title: 'Weekend Support Afternoon',
      dateTime: 'Sat, Jan 2 · 2:00 PM – 6:00 PM',
      duration: '4 hrs',
      provider: 'CareCircle Local Team',
      location: 'Home',
      status: _RespiteStatus.upcoming,
    ),
    const _RespiteSession(
      title: 'Evening Walk & Companionship',
      dateTime: 'Mon, Jan 4 · 5:00 PM – 7:00 PM',
      duration: '2 hrs',
      provider: 'Daniel Brooks, Companion',
      location: 'Neighborhood Park',
      status: _RespiteStatus.upcoming,
    ),
    const _RespiteSession(
      title: 'Morning Coffee Break Relief',
      dateTime: 'Mon, Dec 28 · 9:30 AM – 12:30 PM',
      duration: '3 hrs',
      provider: 'Maya Lin, Certified Aide',
      location: 'Home',
      status: _RespiteStatus.completed,
    ),
    const _RespiteSession(
      title: 'Day Center Social Session',
      dateTime: 'Wed, Dec 23 · 10:00 AM – 3:00 PM',
      duration: '5 hrs',
      provider: 'Sunnyvale Senior Center',
      location: 'Community Center',
      status: _RespiteStatus.completed,
    ),
    const _RespiteSession(
      title: 'Holiday Afternoon Cover',
      dateTime: 'Fri, Dec 25 · 1:00 PM – 4:00 PM',
      duration: '3 hrs',
      provider: 'CareCircle Local Team',
      location: 'Home',
      status: _RespiteStatus.cancelled,
    ),
  ];

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Future<void> _openAddRespite() async {
    final result = await Navigator.of(context).push<NewRespiteSchedule>(
      MaterialPageRoute(
        builder: (_) => const AddRespiteScreen(),
      ),
    );
    if (result == null || !mounted) return;

    final formattedTime = result.startTime.format(context);
    setState(() {
      _sessions.insert(
        0,
        _RespiteSession(
          title: result.breakType,
          dateTime: '${_formatDate(result.date)} · $formattedTime',
          duration: 'Scheduled',
          provider: 'CareCircle Coordinator',
          location: 'Home',
          status: _RespiteStatus.upcoming,
          date: result.date,
          startTime: result.startTime,
          notes: result.notes,
        ),
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Respite break scheduled.')),
    );
  }

  Future<void> _editRespite(_RespiteSession session) async {
    final now = DateTime.now();
    final result = await Navigator.of(context).push<NewRespiteSchedule>(
      MaterialPageRoute(
        builder: (_) => AddRespiteScreen(
          initialSchedule: NewRespiteSchedule(
            date: session.date ?? now,
            startTime: session.startTime ?? const TimeOfDay(hour: 10, minute: 0),
            breakType: session.title,
            notes: session.notes,
          ),
        ),
      ),
    );
    if (result == null || !mounted) return;

    final index = _sessions.indexOf(session);
    if (index == -1) return;

    final formattedTime = result.startTime.format(context);
    setState(() {
      _sessions[index] = session.copyWith(
        title: result.breakType,
        dateTime: '${_formatDate(result.date)} · $formattedTime',
        date: result.date,
        startTime: result.startTime,
        notes: result.notes,
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Respite schedule updated.')),
    );
  }

  Future<void> _deleteRespite(_RespiteSession session) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Schedule?'),
        content: Text(
          'Are you sure you want to delete "${session.title}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _sessions.remove(session);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Respite schedule deleted.')),
    );
  }

  Future<void> _openReminderPreferences() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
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
                  Text(
                    'Respite Reminders',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Choose when and how to be reminded before upcoming breaks.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Enable local reminders'),
                    subtitle: Text(
                      _remindersEnabled
                          ? 'Active · $_reminderLeadTime'
                          : 'Reminders are turned off',
                    ),
                    value: _remindersEnabled,
                    onChanged: (value) {
                      setState(() => _remindersEnabled = value);
                      setModalState(() {});
                    },
                  ),
                  if (_remindersEnabled) ...[
                    const Divider(),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Remind me',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final option in _leadTimeOptions)
                          ChoiceChip(
                            label: Text(option),
                            selected: _reminderLeadTime == option,
                            onSelected: (selected) {
                              if (!selected) return;
                              setState(() => _reminderLeadTime = option);
                              setModalState(() {});
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: const Icon(Icons.volume_up_outlined),
                      title: const Text('Sound'),
                      value: _soundEnabled,
                      onChanged: (value) {
                        setState(() => _soundEnabled = value);
                        setModalState(() {});
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: const Icon(Icons.vibration_outlined),
                      title: const Text('Vibration'),
                      value: _vibrationEnabled,
                      onChanged: (value) {
                        setState(() => _vibrationEnabled = value);
                        setModalState(() {});
                      },
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Done'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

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
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _openAddRespite,
          icon: const Icon(Icons.add),
          label: const Text('Add Break'),
        ),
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
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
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
                    IconButton.filledTonal(
                      tooltip: _remindersEnabled
                          ? 'Reminders on ($_reminderLeadTime)'
                          : 'Reminders off',
                      onPressed: _openReminderPreferences,
                      icon: Icon(
                        _remindersEnabled
                            ? Icons.notifications_active_outlined
                            : Icons.notifications_off_outlined,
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
                      onEdit: _editRespite,
                      onDelete: _deleteRespite,
                    ),
                    _SessionList(
                      sessions: completed,
                      emptyMessage: 'No completed respite sessions yet.',
                      onEdit: _editRespite,
                      onDelete: _deleteRespite,
                    ),
                    _SessionList(
                      sessions: cancelled,
                      emptyMessage: 'No cancelled respite sessions.',
                      onEdit: _editRespite,
                      onDelete: _deleteRespite,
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
    required this.onEdit,
    required this.onDelete,
  });

  final List<_RespiteSession> sessions;
  final String emptyMessage;
  final ValueChanged<_RespiteSession> onEdit;
  final ValueChanged<_RespiteSession> onDelete;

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
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        88,
      ),
      itemCount: sessions.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final session = sessions[index];
        return _RespiteSessionCard(
          session: session,
          onEdit: () => onEdit(session),
          onDelete: () => onDelete(session),
        );
      },
    );
  }
}

class _RespiteSessionCard extends StatelessWidget {
  const _RespiteSessionCard({
    required this.session,
    required this.onEdit,
    required this.onDelete,
  });

  final _RespiteSession session;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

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
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, size: 20),
                  onSelected: (value) {
                    if (value == 'edit') {
                      onEdit();
                    } else if (value == 'delete') {
                      onDelete();
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18),
                          SizedBox(width: AppSpacing.sm),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, size: 18),
                          SizedBox(width: AppSpacing.sm),
                          Text('Delete'),
                        ],
                      ),
                    ),
                  ],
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
            if (session.notes != null && session.notes!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.notes_outlined,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      session.notes!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
