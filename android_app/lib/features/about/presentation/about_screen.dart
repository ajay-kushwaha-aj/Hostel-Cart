import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_metadata.dart';
import '../../../core/utils/platform_helper.dart';
import '../../../shared/widgets/brand_logo.dart';

class AboutScreen extends ConsumerStatefulWidget {
  const AboutScreen({super.key});

  @override
  ConsumerState<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends ConsumerState<AboutScreen> {
  InstalledAppVersion _installedVersion = InstalledAppVersion(
    versionName: AppMetadata.installedVersion,
    buildNumber: AppMetadata.buildNumber.toString(),
  );

  @override
  void initState() {
    super.initState();
    _loadInstalledVersion();
  }

  Future<void> _loadInstalledVersion() async {
    final info = await PlatformHelper.getInstalledVersion();
    if (mounted) {
      setState(() => _installedVersion = info);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('About Us')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // Brand Logo & Identity Header
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                children: [
                  const BrandLogo(size: 88, padding: 10, borderRadius: 24),
                  const SizedBox(height: 16),
                  Text(
                    AppMetadata.appName,
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppMetadata.tagline,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Privacy-first collaborative group shopping for hostels, PGs, and student communities.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // App Version & Update Information
          const _SectionHeader('Version Information'),
          Card(
            child: Column(
              children: [
                const _InfoRow(
                  icon: Icons.verified_outlined,
                  label: 'Current Version',
                  value: 'v${AppMetadata.currentVersion}',
                ),
                const Divider(height: 1),
                _InfoRow(
                  icon: Icons.install_mobile_outlined,
                  label: 'Installed Version',
                  value: 'v${_installedVersion.displayLabel}',
                ),
                const Divider(height: 1),
                const _InfoRow(
                  icon: Icons.update_outlined,
                  label: 'Last Updated',
                  value: AppMetadata.lastUpdatedDate,
                ),
              ],
            ),
          ),

          // Legal & FAQs (each opens its own dedicated screen on tap)
          const _SectionHeader('Legal & FAQs'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.description_outlined,
                    color: colors.primary,
                  ),
                  title: const Text('Terms & Conditions'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/legal/terms'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.privacy_tip_outlined,
                    color: colors.primary,
                  ),
                  title: const Text('Privacy Policy'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/legal/privacy'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.quiz_outlined, color: colors.primary),
                  title: const Text('FAQs'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/faq'),
                ),
              ],
            ),
          ),

          // Contact Information (Clickable email & portfolio)
          const _SectionHeader('Contact Information'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.email_outlined, color: colors.primary),
                  title: const Text('Email'),
                  subtitle: const Text(AppMetadata.contactEmail),
                  trailing: Icon(
                    Icons.open_in_new_rounded,
                    size: 18,
                    color: colors.onSurfaceVariant,
                  ),
                  onTap: () => PlatformHelper.openEmail(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.language_outlined, color: colors.primary),
                  title: const Text('Portfolio'),
                  subtitle: const Text(AppMetadata.portfolioDisplay),
                  trailing: Icon(
                    Icons.open_in_new_rounded,
                    size: 18,
                    color: colors.onSurfaceVariant,
                  ),
                  onTap: () => PlatformHelper.openPortfolio(context),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          Center(
            child: Text(
              'Made with care for hostel communities • ${AppMetadata.appName}',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 8),
      child: Text(
        title,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.25,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 20, color: colors.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
