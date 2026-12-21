import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_settings_controller.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../group_orders/domain/group_order_models.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final controller = ref.read(appSettingsProvider.notifier);
    final user = ref.watch(authControllerProvider).user;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // 1. Appearance & Language
          const _SectionHeader('Appearance'),
          _SettingsCard(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Theme Mode', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 10),
                    SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon: Icon(Icons.brightness_auto_outlined, size: 17),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('System', maxLines: 1),
                          ),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_outlined, size: 17),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Light', maxLines: 1),
                          ),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_outlined, size: 17),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Dark', maxLines: 1),
                          ),
                        ),
                      ],
                      selected: {settings.themeMode},
                      onSelectionChanged: (s) =>
                          controller.setThemeMode(s.first),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.translate_outlined),
                title: const Text('Language'),
                subtitle: Text(settings.language.label),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _pickLanguage(context, settings, controller),
              ),
            ],
          ),

          // 2. Shopping Defaults
          const _SectionHeader('Shopping Defaults'),
          _SettingsCard(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.lock_outline),
                value: settings.defaultPrivateCartMode,
                onChanged: controller.setDefaultPrivateCartMode,
                title: const Text('Private Cart Mode'),
                subtitle: const Text('Hide items by default'),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Default Charge Split',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 10),
                    SegmentedButton<SplitMethod>(
                      segments: const [
                        ButtonSegment(
                          value: SplitMethod.equal,
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Equal', maxLines: 1),
                          ),
                        ),
                        ButtonSegment(
                          value: SplitMethod.proportional,
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Proportional', maxLines: 1),
                          ),
                        ),
                        ButtonSegment(
                          value: SplitMethod.custom,
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Custom', maxLines: 1),
                          ),
                        ),
                      ],
                      selected: {settings.defaultSplitMethod},
                      onSelectionChanged: (s) =>
                          controller.setDefaultSplitMethod(s.first),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // 3. Notifications (crisp, scannable)
          const _SectionHeader('Notifications'),
          _SettingsCard(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.groups_outlined),
                value: settings.groupUpdatesEnabled,
                onChanged: controller.setGroupUpdates,
                title: const Text('Group Updates'),
                subtitle: const Text('Target & status alerts'),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.verified_user_outlined),
                value: settings.consentAlertsEnabled,
                onChanged: controller.setConsentAlerts,
                title: const Text('Consent Requests'),
                subtitle: const Text('Item disclosure prompts'),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.lock_clock_outlined),
                value: settings.lockAlertsEnabled,
                onChanged: controller.setLockAlerts,
                title: const Text('Lock Reminders'),
                subtitle: const Text('Before cart locks'),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.receipt_outlined),
                value: settings.reconciliationAlertsEnabled,
                onChanged: controller.setReconciliationAlerts,
                title: const Text('Final Bills'),
                subtitle: const Text('Bill split updates'),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.support_agent_outlined),
                value: settings.supportUpdatesEnabled,
                onChanged: controller.setSupportUpdates,
                title: const Text('Support Replies'),
                subtitle: const Text('Ticket responses'),
              ),
            ],
          ),

          // 4. Account & Privacy
          const _SectionHeader('Account & Privacy'),
          _SettingsCard(
            children: [
              if (user != null) ...[
                ListTile(
                  leading: const Icon(Icons.lock_reset_outlined),
                  title: const Text('Change / Reset Password'),
                  subtitle: const Text('Email reset link'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showInfo(
                    context,
                    'Password Reset',
                    'Use "Forgot password" on the Sign In screen to send a verified Firebase password reset link to ${user.email ?? 'your email'}.',
                  ),
                ),
                const Divider(height: 1),
              ],
              SwitchListTile(
                secondary: const Icon(Icons.analytics_outlined),
                value: settings.analyticsOptIn,
                onChanged: controller.setAnalyticsOptIn,
                title: const Text('Optional Diagnostics'),
                subtitle: const Text('Never shares cart items'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.download_outlined),
                title: const Text('Export My Data'),
                subtitle: const Text('DPDP data request'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showInfo(
                  context,
                  'Export My Data',
                  'Under the DPDP Act 2023, you can request a copy of your personal account records through Help & Support. Private cart items are only included for your own account.',
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text('Privacy Policy'),
                subtitle: Text('DPDP Act • v${LegalVersions.privacyVersion}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/legal/privacy'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Terms & Conditions'),
                subtitle: Text('Version ${LegalVersions.termsVersion}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/legal/terms'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.restart_alt_outlined),
                title: const Text('Reset Preferences'),
                subtitle: const Text('Restore default settings'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _confirmReset(context, controller),
              ),
            ],
          ),

          // 5. Danger Zone
          _SectionHeader('Danger Zone', color: colors.error),
          _SettingsCard(
            borderColor: colors.error.withValues(alpha: 0.35),
            children: [
              ListTile(
                leading: Icon(
                  Icons.delete_forever_outlined,
                  color: colors.error,
                ),
                title: Text(
                  'Account Deletion Request',
                  style: TextStyle(
                    color: colors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: const Text('Remove or anonymize account'),
                trailing: Icon(Icons.chevron_right, color: colors.error),
                onTap: () => _showInfo(
                  context,
                  'Account Deletion Request',
                  'In-app deletion requires re-authentication and removes or anonymizes your personal data via trusted Cloud Functions.\n\nPlease exit or close any active groups before submitting a deletion request.',
                ),
              ),
            ],
          ),

          // 6. About
          const _SectionHeader('About'),
          _SettingsCard(
            children: [
              ListTile(
                leading: Icon(Icons.verified_outlined, color: colors.primary),
                title: const Text('HostelCart'),
                subtitle: const Text('Version 1.0.0'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickLanguage(
    BuildContext context,
    AppSettingsState settings,
    AppSettingsController controller,
  ) async {
    final chosen = await showModalBottomSheet<AppLanguage>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: RadioGroup<AppLanguage>(
          groupValue: settings.language,
          onChanged: (value) => Navigator.of(context).pop(value),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Text(
                  'Choose Language',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              ...AppLanguage.values.map(
                (lang) => RadioListTile<AppLanguage>(
                  value: lang,
                  title: Text(lang.label),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
    if (chosen != null) {
      controller.setLanguage(chosen);
    }
  }

  Future<void> _confirmReset(
    BuildContext context,
    AppSettingsController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Preferences'),
        content: const Text(
          'Restore theme, language, privacy defaults, and notification toggles back to their defaults?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      controller.resetToDefaults();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Preferences reset to defaults.')),
        );
      }
    }
  }

  void _showInfo(BuildContext context, String title, String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title, {this.color});

  final String title;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Text(
        title,
        style: theme.textTheme.labelLarge?.copyWith(
          color: color ?? theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children, this.borderColor});

  final List<Widget> children;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: isDark ? colors.surfaceContainerLow : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: borderColor ?? colors.outlineVariant.withValues(alpha: 0.65),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}
