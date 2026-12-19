import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../group_orders/presentation/group_orders_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final groups = ref.watch(groupOrdersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('HostelCart'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            onPressed: () => context.push('/profile'),
            icon: CircleAvatar(
              radius: 16,
              backgroundColor: colors.primaryContainer,
              child: Icon(
                Icons.person_outline,
                size: 18,
                color: colors.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Shop Together. Save Together.',
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Combine everyday essentials with hostel mates to hit your Target without buying unnecessary items.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => context.push('/groups/create'),
                      icon: const Icon(Icons.add_shopping_cart_outlined),
                      label: const Text('Create a Group'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => context.push('/groups/join'),
                      icon: const Icon(Icons.link),
                      label: const Text('Join a Group'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('Active Groups', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            if (groups.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Icon(
                        Icons.groups_outlined,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'No active groups yet. Create a Group or join with an invite link.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...groups.map(
                (group) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      onTap: () => context.push('/groups/${group.id}'),
                      title: Text(group.title),
                      subtitle: Text(
                        '${group.platform.displayName} • ${group.participants.length} members',
                      ),
                      trailing: Text(
                        '${CurrencyFormatter.formatPaise(group.combinedSubtotalPaise)} / ${CurrencyFormatter.formatPaise(group.targetAmountPaise)}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Card(
              color: colors.surfaceContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lock_outline, size: 20, color: colors.secondary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Private Cart Mode keeps your items hidden until you explicitly consent to share with the Checkout Coordinator.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
