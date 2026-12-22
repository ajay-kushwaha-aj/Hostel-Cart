import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/top_bar_actions.dart';
import '../../group_orders/domain/group_order_models.dart';
import '../../group_orders/presentation/group_orders_controller.dart';

class MyOrdersScreen extends ConsumerWidget {
  const MyOrdersScreen({super.key});

  bool _isHistoryStatus(GroupStatus status) {
    return status == GroupStatus.completed ||
        status == GroupStatus.cancelled ||
        status == GroupStatus.expired ||
        status == GroupStatus.failed;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final groups = ref.watch(groupOrdersProvider);
    final activeGroups = groups
        .where((g) => !_isHistoryStatus(g.status))
        .toList();
    final pastGroups = groups.where((g) => _isHistoryStatus(g.status)).toList();
    final dateFmt = DateFormat('dd MMM yyyy');

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
        actions: const [TopBarActions()],
      ),
      body: groups.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(
                            Icons.receipt_long_rounded,
                            size: 32,
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No orders yet',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Active, completed, and cancelled group orders will appear here with exact Final Bill summaries.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: () => context.push('/groups/create'),
                          icon: const Icon(Icons.add),
                          label: const Text('Create a Group'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (activeGroups.isNotEmpty) ...[
                  Text(
                    'Active Orders (${activeGroups.length})',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  ...activeGroups.map(
                    (group) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _OrderHistoryCard(
                        group: group,
                        dateLabel: dateFmt.format(group.createdAt.toLocal()),
                      ),
                    ),
                  ),
                ],
                if (pastGroups.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Order History (${pastGroups.length})',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  ...pastGroups.map(
                    (group) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _OrderHistoryCard(
                        group: group,
                        dateLabel: dateFmt.format(group.createdAt.toLocal()),
                      ),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class _OrderHistoryCard extends StatelessWidget {
  const _OrderHistoryCard({required this.group, required this.dateLabel});

  final GroupOrder group;
  final String dateLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: ListTile(
        onTap: () => context.push('/groups/${group.id}'),
        leading: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          child: Icon(
            Icons.shopping_bag_outlined,
            color: colors.onPrimaryContainer,
          ),
        ),
        title: Text(group.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${group.platform.displayName} • ${group.status == GroupStatus.completed ? 'Checked Out' : group.status.label}\nCreated $dateLabel',
        ),
        isThreeLine: true,
        trailing: Text(
          CurrencyFormatter.formatPaise(
            group.combinedSubtotalPaise + group.sharedChargesPaise,
          ),
          style: theme.textTheme.titleMedium?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
