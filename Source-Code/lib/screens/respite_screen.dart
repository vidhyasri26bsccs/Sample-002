import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/respite_session.dart';
import '../providers/app_settings.dart';
import '../providers/respite_store.dart';
import '../services/respite_reminder_service.dart';
import '../theme/app_spacing.dart';
import '../utils/formatters.dart';
import 'add_respite_screen.dart';

/// Respite dashboard where caregivers can view their scheduled breaks grouped
/// into Upcoming, Completed, and Cancelled sessions, add new breaks, edit or
/// delete existing ones, and choose local reminder preferences.
class RespiteScreen extends StatefulWidget {
  const RespiteScreen({super.key});

  @override
  State<RespiteScreen> createState() => _RespiteScreenState();
}

class _RespiteScreenState extends State<RespiteScreen> {
  Future<void> _openAddRespite() async {
    final draft = await Navigator.of(context).push<RespiteDraft>(
      MaterialPageRoute(builder: (_) => const AddRespiteScreen()),
    );
    if (draft == null || !mounted) return;

    respiteStore.addSession(
      breakType: draft.breakType,
      date: draft.date,
      startHour: draft.startHour,
      startMinute: draft.startMinute,
      notes: draft.notes,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${draft.breakType} scheduled for ${formatDate(draft.date)}.'),
      ),
    );
  }

  Future<void> _editRespite(RespiteSession session) async {
    final draft = await Navigator.of(context).push<RespiteDraft>(
      MaterialPageRoute(
        builder: (_) => AddRespiteScreen(initialSchedule: session),
      ),
    );
    if (draft == null || !mounted) return;

    respiteStore.updateSession(
      session.id,
      breakType: draft.breakType,
      date: draft.date,
      startHour: draft.startHour,
      startMinute: draft.startMinute,
      notes: draft.notes,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Respite schedule updated.')),
    );
  }

  Future<void> _deleteRespite(RespiteSession session) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete schedule?'),
        content: Text(
          'Are you sure you want to delete "${session.breakType}"? '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep it'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    respiteStore.deleteSession(session.id);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Respite schedule deleted.')),
    );
  }

  void _changeStatus(RespiteSession session, RespiteStatus status) {
    respiteStore.setStatus(session.id, status);

    final message = switch (status) {
      RespiteStatus.upcoming => 'Respite break restored to upcoming.',
      RespiteStatus.completed => 'Respite break marked as completed.',
      RespiteStatus.cancelled => 'Respite break cancelled.',
    };
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _openReminderPreferences() async {
    // Ask for notification permission while the user is actively looking at
    // reminder settings (Android 13+ / iOS). Already-granted permission
    // returns immediately without showing a prompt.
    if (appSettings.respiteReminders) {
      unawaited(respiteReminders.requestPermission());
    }

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: ListenableBuilder(
            listenable: Listenable.merge([appSettings, respiteStore]),
            builder: (context, _) {
              final theme = Theme.of(context);
              final colorScheme = theme.colorScheme;
              final enabled = appSettings.respiteReminders;
              final upcoming = respiteStore.upcoming;
              final now = DateTime.now();
              final lead = Duration(minutes: appSettings.reminderLeadMinutes);
              final reminderCount = upcoming
                  .where((session) =>
                      session.startsAt.subtract(lead).isAfter(now))
                  .length;

              return SingleChildScrollView(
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
                      'Choose when and how to be reminded before upcoming breaks. '
                      'Reminders are scheduled on this device only.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: Icon(
                        enabled
                            ? Icons.notifications_active_outlined
                            : Icons.notifications_off_outlined,
                      ),
                      title: const Text('Enable local reminders'),
                      subtitle: Text(
                        enabled
                            ? 'Active · ${formatLeadTime(appSettings.reminderLeadMinutes)}'
                            : 'Reminders are turned off',
                      ),
                      value: enabled,
                      onChanged: (value) {
                        appSettings.setRespiteReminders(value);
                        if (value) {
                          unawaited(respiteReminders.requestPermission());
                        }
                      },
                    ),
                    if (enabled) ...[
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
                          for (final minutes
                              in AppSettings.reminderLeadOptions)
                            ChoiceChip(
                              label: Text(formatLeadTime(minutes)),
                              selected:
                                  appSettings.reminderLeadMinutes == minutes,
                              onSelected: (selected) {
                                if (selected) {
                                  appSettings.setReminderLeadMinutes(minutes);
                                }
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: const Icon(Icons.volume_up_outlined),
                        title: const Text('Sound'),
                        value: appSettings.reminderSound,
                        onChanged: appSettings.setReminderSound,
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: const Icon(Icons.vibration_outlined),
                        title: const Text('Vibration'),
                        value: appSettings.reminderVibration,
                        onChanged: appSettings.setReminderVibration,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: colorScheme.secondaryContainer.withValues(
                            alpha: 0.6,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.event_available_outlined,
                              size: 20,
                              color: colorScheme.onSecondaryContainer,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                reminderCount == 0
                                    ? 'No upcoming breaks will trigger a reminder with this lead time. New breaks you schedule will be reminded automatically.'
                                    : '$reminderCount upcoming ${reminderCount == 1 ? 'break' : 'breaks'} will remind you ${formatLeadTime(appSettings.reminderLeadMinutes)}. Breaks added, edited or deleted update reminders automatically.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSecondaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        child: const Text('Done'),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([respiteStore, appSettings]),
      builder: (context, _) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final upcoming = respiteStore.upcoming;
        final completed = respiteStore.completed;
        final cancelled = respiteStore.cancelled;
        final remindersOn = appSettings.respiteReminders;

        return DefaultTabController(
          length: 3,
          child: Scaffold(
            floatingActionButton: FloatingActionButton.extended(
              // Unique tag: Respite and Tasks live together in an IndexedStack.
              heroTag: 'respite_add_break_fab',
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
                          tooltip: remindersOn
                              ? 'Reminders on (${formatLeadTime(appSettings.reminderLeadMinutes)})'
                              : 'Reminders off',
                          onPressed: _openReminderPreferences,
                          icon: Icon(
                            remindersOn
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
                          key: const PageStorageKey('respite-upcoming'),
                          sessions: upcoming,
                          emptyMessage:
                              'No upcoming respite sessions scheduled.\nTap Add Break to plan one.',
                          onEdit: _editRespite,
                          onDelete: _deleteRespite,
                          onStatusChanged: _changeStatus,
                        ),
                        _SessionList(
                          key: const PageStorageKey('respite-completed'),
                          sessions: completed,
                          emptyMessage:
                              'No completed respite sessions yet.\nCompleted breaks will appear here.',
                          onEdit: _editRespite,
                          onDelete: _deleteRespite,
                          onStatusChanged: _changeStatus,
                        ),
                        _SessionList(
                          key: const PageStorageKey('respite-cancelled'),
                          sessions: cancelled,
                          emptyMessage:
                              'No cancelled respite sessions.\nCancelled breaks will appear here.',
                          onEdit: _editRespite,
                          onDelete: _deleteRespite,
                          onStatusChanged: _changeStatus,
                        ),
                      ],
                    ),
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

class _SessionList extends StatelessWidget {
  const _SessionList({
    super.key,
    required this.sessions,
    required this.emptyMessage,
    required this.onEdit,
    required this.onDelete,
    required this.onStatusChanged,
  });

  final List<RespiteSession> sessions;
  final String emptyMessage;
  final ValueChanged<RespiteSession> onEdit;
  final ValueChanged<RespiteSession> onDelete;
  final void Function(RespiteSession session, RespiteStatus status)
      onStatusChanged;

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
        96,
      ),
      itemCount: sessions.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final session = sessions[index];
        return _RespiteSessionCard(
          session: session,
          onEdit: () => onEdit(session),
          onDelete: () => onDelete(session),
          onStatusChanged: (status) => onStatusChanged(session, status),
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
    required this.onStatusChanged,
  });

  final RespiteSession session;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<RespiteStatus> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final (statusBg, statusFg, icon) = switch (session.status) {
      RespiteStatus.upcoming => (
          colorScheme.primaryContainer,
          colorScheme.onPrimaryContainer,
          Icons.event_available_outlined,
        ),
      RespiteStatus.completed => (
          colorScheme.secondaryContainer,
          colorScheme.onSecondaryContainer,
          Icons.check_circle_outline,
        ),
      RespiteStatus.cancelled => (
          colorScheme.errorContainer,
          colorScheme.onErrorContainer,
          Icons.cancel_outlined,
        ),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: colorScheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    session.breakType,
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
                    session.statusLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: statusFg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Break options',
                  icon: const Icon(Icons.more_vert, size: 20),
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        onEdit();
                      case 'delete':
                        onDelete();
                      case 'complete':
                        onStatusChanged(RespiteStatus.completed);
                      case 'cancel':
                        onStatusChanged(RespiteStatus.cancelled);
                      case 'restore':
                        onStatusChanged(RespiteStatus.upcoming);
                    }
                  },
                  itemBuilder: (_) => [
                    if (session.status == RespiteStatus.upcoming) ...[
                      const PopupMenuItem(
                        value: 'complete',
                        child: Row(
                          children: [
                            Icon(Icons.check_circle_outline, size: 18),
                            SizedBox(width: AppSpacing.sm),
                            Flexible(child: Text('Mark completed')),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'cancel',
                        child: Row(
                          children: [
                            Icon(Icons.cancel_outlined, size: 18),
                            SizedBox(width: AppSpacing.sm),
                            Flexible(child: Text('Cancel break')),
                          ],
                        ),
                      ),
                    ],
                    if (session.status == RespiteStatus.cancelled)
                      const PopupMenuItem(
                        value: 'restore',
                        child: Row(
                          children: [
                            Icon(Icons.restore, size: 18),
                            SizedBox(width: AppSpacing.sm),
                            Flexible(child: Text('Restore to upcoming')),
                          ],
                        ),
                      ),
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18),
                          SizedBox(width: AppSpacing.sm),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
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
            _InfoRow(
              icon: Icons.schedule_outlined,
              text: formatDateWithWeekday(
                session.date,
                hour: session.startHour,
                minute: session.startMinute,
              ),
              emphasize: true,
            ),
            const SizedBox(height: AppSpacing.xs),
            _InfoRow(icon: Icons.person_outline, text: session.provider),
            const SizedBox(height: AppSpacing.xs),
            _InfoRow(icon: Icons.location_on_outlined, text: session.location),
            if (session.notes != null && session.notes!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              _InfoRow(icon: Icons.notes_outlined, text: session.notes!),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.text,
    this.emphasize = false,
  });

  final IconData icon;
  final String text;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: emphasize
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
              fontWeight: emphasize ? FontWeight.w600 : null,
            ),
          ),
        ),
      ],
    );
  }
}
