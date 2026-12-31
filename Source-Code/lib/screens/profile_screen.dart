import 'package:material_ui/material_ui.dart';

import '../providers/app_settings.dart';
import '../theme/app_spacing.dart';

/// Profile and settings screen: editable display name, notification
/// preferences, theme selection and privacy controls.
///
/// Personal caregiving information is kept private unless the user
/// explicitly opts in.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _displayNameController = TextEditingController(
    text: appSettings.displayName,
  );

  String? _nameError;

  @override
  void dispose() {
    _displayNameController.dispose();
    super.dispose();
  }

  void _saveDisplayName() {
    final name = _displayNameController.text.trim();

    if (name.isEmpty) {
      setState(() => _nameError = 'Display name cannot be empty.');
      return;
    }

    setState(() => _nameError = null);
    appSettings.updateDisplayName(name);
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appSettings,
      builder: (context, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: ListView(
            children: [
              Icon(Icons.person_outline, size: 64, color: colorScheme.primary),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Profile',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Manage your caregiver profile, preferences, and notifications.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Display name
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Profile details',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        key: const Key('profile-display-name-field'),
                        controller: _displayNameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Display name',
                          border: OutlineInputBorder(),
                        ),
                        onSubmitted: (_) => _saveDisplayName(),
                      ),
                      if (_nameError != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          _nameError!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      FilledButton(
                        onPressed: _saveDisplayName,
                        child: const Text('Save'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Notification preferences
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notification preferences',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: const Icon(Icons.medication_outlined),
                        title: const Text('Medication reminders'),
                        value: appSettings.medicationReminders,
                        onChanged: (value) =>
                            appSettings.setMedicationReminders(value),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: const Icon(Icons.notifications_outlined),
                        title: const Text('Community notifications'),
                        value: appSettings.communityNotifications,
                        onChanged: (value) =>
                            appSettings.setCommunityNotifications(value),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: const Icon(Icons.spa_outlined),
                        title: const Text('Respite reminders'),
                        value: appSettings.respiteReminders,
                        onChanged: (value) =>
                            appSettings.setRespiteReminders(value),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Theme selection
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Theme',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        children: [
                          FilterChip(
                            label: const Text('System'),
                            selected: appSettings.themeMode == ThemeMode.system,
                            onSelected: (_) =>
                                appSettings.setThemeMode(ThemeMode.system),
                          ),
                          FilterChip(
                            label: const Text('Light'),
                            selected: appSettings.themeMode == ThemeMode.light,
                            onSelected: (_) =>
                                appSettings.setThemeMode(ThemeMode.light),
                          ),
                          FilterChip(
                            label: const Text('Dark'),
                            selected: appSettings.themeMode == ThemeMode.dark,
                            onSelected: (_) =>
                                appSettings.setThemeMode(ThemeMode.dark),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Privacy controls
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Privacy',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: const Icon(Icons.public_outlined),
                        title: const Text('Share my profile in the community'),
                        value: appSettings.shareProfileInCommunity,
                        onChanged: (value) =>
                            appSettings.setShareProfileInCommunity(value),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: const Icon(Icons.calendar_month_outlined),
                        title: const Text('Show my care schedule'),
                        value: appSettings.showCareSchedule,
                        onChanged: (value) =>
                            appSettings.setShowCareSchedule(value),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Personal caregiving information stays private '
                        'unless you opt in.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
