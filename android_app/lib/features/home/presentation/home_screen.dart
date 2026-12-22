import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/brand_logo.dart';
import '../../../shared/widgets/top_bar_actions.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/widgets/interactive_3d_hero.dart';
import '../../group_orders/domain/group_order_models.dart';
import '../../group_orders/presentation/group_orders_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greetingText() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final groups = ref.watch(groupOrdersProvider);
    final user = ref.watch(authControllerProvider).user;
    final rawName = user?.displayName.trim() ?? '';
    final firstName = rawName.isEmpty ? 'there' : rawName.split(' ').first;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            BrandLogo(size: 36, padding: 3, borderRadius: 10),
            SizedBox(width: 10),
            Text('HostelCart'),
          ],
        ),
        actions: const [TopBarActions()],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          children: [
            // Personalized welcome greeting
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_greetingText()}, $firstName',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Ready to save on today’s group order?',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            // Interactive 3D Hero Card
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              decoration: BoxDecoration(
                color: isDark ? colors.surfaceContainerLow : Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: colors.outlineVariant.withValues(alpha: 0.65),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0D102B46),
                    blurRadius: 20,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(
                    child: Interactive3DHero(
                      assetPath: 'assets/images/home_hero_3d.jpg',
                      size: 168,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Shop Together. Save Together.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Combine everyday essentials with hostel mates to hit your Target without buying unnecessary items.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => context.push('/groups/create'),
                          icon: const Icon(
                            Icons.add_shopping_cart_outlined,
                            size: 18,
                          ),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Create a Group', maxLines: 1),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => context.push('/groups/join'),
                          icon: const Icon(Icons.link, size: 18),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Join a Group', maxLines: 1),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Supported Quick-Commerce Retailer Strip
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Start with a Platform',
                  style: theme.textTheme.titleMedium,
                ),
                TextButton(
                  onPressed: () => context.push('/groups/create'),
                  child: const Text('All'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 86,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _PlatformTile(
                    label: 'Zepto',
                    imageAsset: 'assets/images/zepto.jpg',
                    logoBg: const Color(0xFF3C006B),
                    accent: const Color(0xFF4B0082),
                    onTap: () => context.push(
                      '/groups/create?platform=${RetailerPlatform.zepto.id}',
                    ),
                  ),
                  _PlatformTile(
                    label: 'Blinkit',
                    imageAsset: 'assets/images/blinkit.png',
                    logoBg: const Color(0xFFF8CB46),
                    accent: const Color(0xFFF8CB46),
                    imagePadding: 0,
                    imageFit: BoxFit.cover,
                    onTap: () => context.push(
                      '/groups/create?platform=${RetailerPlatform.blinkit.id}',
                    ),
                  ),
                  _PlatformTile(
                    label: 'Instamart',
                    imageAsset: 'assets/images/instamart.png',
                    logoBg: Colors.white,
                    accent: const Color(0xFFFC8019),
                    onTap: () => context.push(
                      '/groups/create?platform=${RetailerPlatform.instamart.id}',
                    ),
                  ),
                  _PlatformTile(
                    label: 'BigBasket',
                    logoBg: const Color(0xFF689F38),
                    accent: const Color(0xFF84C225),
                    customBadge: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'bb',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.8,
                            height: 1.0,
                          ),
                        ),
                      ],
                    ),
                    onTap: () => context.push(
                      '/groups/create?platform=${RetailerPlatform.bigbasket.id}',
                    ),
                  ),
                  _PlatformTile(
                    label: 'Flipkart Min.',
                    logoBg: const Color(0xFF8B1538),
                    accent: const Color(0xFFFFD500),
                    customBadge: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.bolt_rounded,
                          size: 18,
                          color: Color(0xFFFFD500),
                        ),
                        Text(
                          'MIN',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.italic,
                            height: 0.9,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                    onTap: () => context.push(
                      '/groups/create?platform=${RetailerPlatform.flipkartMinutes.id}',
                    ),
                  ),
                  _PlatformTile(
                    label: 'Amazon Now',
                    logoBg: const Color(0xFF146EB4),
                    accent: const Color(0xFFFF9900),
                    customBadge: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'now',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.3,
                            height: 1.0,
                          ),
                        ),
                        SizedBox(height: 2),
                        SizedBox(
                          width: 22,
                          height: 3.5,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Color(0xFFFF9900),
                              borderRadius: BorderRadius.all(
                                Radius.circular(99),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    onTap: () => context.push(
                      '/groups/create?platform=${RetailerPlatform.amazonNow.id}',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Active Groups Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Active Groups', style: theme.textTheme.titleMedium),
                if (groups.isNotEmpty)
                  Text(
                    '${groups.length} active',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (groups.isEmpty)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isDark ? colors.surfaceContainerLow : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: colors.outlineVariant.withValues(alpha: 0.65),
                  ),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        'assets/images/onboarding_group.jpg',
                        width: 72,
                        height: 72,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'No active groups yet',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Create a Group or join friends using an invite code.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else
              ...groups.map(
                (group) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => context.push('/groups/${group.id}'),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    group.title,
                                    style: theme.textTheme.titleMedium,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Chip(
                                  visualDensity: VisualDensity.compact,
                                  label: Text(group.platform.displayName),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: group.progressFraction,
                                minHeight: 7,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${group.participants.length} members • ${group.status.label}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  '${CurrencyFormatter.formatPaise(group.combinedSubtotalPaise)} / ${CurrencyFormatter.formatPaise(group.targetAmountPaise)}',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 22),

            // Interactive 2x2 Feature Highlights
            Text('Built for Hostel Life', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _FeatureMiniCard(
                    icon: Icons.checklist_rounded,
                    accent: const Color(0xFF2E6FF2),
                    title: 'Checkout List',
                    subtitle: 'Shared group manifest',
                    onTap: () => context.push('/groups'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _FeatureMiniCard(
                    icon: Icons.calculate_outlined,
                    accent: const Color(0xFF22C58B),
                    title: 'Exact Split',
                    subtitle: 'Integer-paise math',
                    onTap: () => context.push('/groups/create'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _FeatureMiniCard(
                    icon: Icons.track_changes_outlined,
                    accent: const Color(0xFF102B46),
                    title: 'Target Sync',
                    subtitle: 'No filler items',
                    onTap: () => context.push('/groups/join'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _FeatureMiniCard(
                    icon: Icons.support_agent_outlined,
                    accent: const Color(0xFFF59E0B),
                    title: 'Help & Support',
                    subtitle: 'FAQs & complaints',
                    onTap: () => context.push('/support'),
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

class _PlatformTile extends StatelessWidget {
  const _PlatformTile({
    required this.label,
    required this.logoBg,
    required this.accent,
    required this.onTap,
    this.imageAsset,
    this.customBadge,
    this.imagePadding = 4,
    this.imageFit = BoxFit.contain,
  });

  final String label;
  final Color logoBg;
  final Color accent;
  final VoidCallback onTap;
  final String? imageAsset;
  final Widget? customBadge;
  final double imagePadding;
  final BoxFit imageFit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Material(
        color: isDark ? colors.surfaceContainerLow : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.6)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 88,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  padding: EdgeInsets.all(imagePadding),
                  decoration: BoxDecoration(
                    color: logoBg,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: colors.outlineVariant.withValues(alpha: 0.35),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      (11 - imagePadding).clamp(0, 11),
                    ),
                    child: imageAsset != null
                        ? Image.asset(imageAsset!, fit: imageFit)
                        : (customBadge ?? const SizedBox.shrink()),
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureMiniCard extends StatelessWidget {
  const _FeatureMiniCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: isDark ? colors.surfaceContainerLow : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.6)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isDark ? 0.24 : 0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 19, color: accent),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
