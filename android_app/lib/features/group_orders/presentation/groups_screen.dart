import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/top_bar_actions.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/group_order_models.dart';
import 'group_orders_controller.dart';

class GroupsScreen extends ConsumerWidget {
  const GroupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final groups = ref.watch(groupOrdersProvider);
    final currentUid =
        ref.watch(authControllerProvider).user?.uid ?? 'local_dev_user';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Groups'),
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
                            Icons.groups_rounded,
                            size: 32,
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No groups joined yet',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Start a new hostel cart or join one using an invite code from your roommates.',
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
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => context.push('/groups/create'),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Create'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => context.push('/groups/join'),
                        icon: const Icon(Icons.link, size: 18),
                        label: const Text('Join'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...groups.map(
                  (group) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        onTap: () => context.push('/groups/${group.id}'),
                        leading: CircleAvatar(
                          backgroundColor: colors.primaryContainer,
                          child: Icon(
                            Icons.groups_outlined,
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                        title: Text(group.title),
                        subtitle: Text(
                          '${group.platform.displayName} • ${group.participants.length} members • ${group.status.label}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              CurrencyFormatter.formatPaise(
                                group.targetAmountPaise,
                              ),
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            if (group.creatorUid == currentUid) ...[
                              const SizedBox(width: 4),
                              IconButton(
                                tooltip: 'Delete group',
                                visualDensity: VisualDensity.compact,
                                onPressed: () => _confirmDeleteGroup(
                                  context,
                                  ref,
                                  group,
                                  currentUid,
                                ),
                                icon: Icon(
                                  Icons.delete_outline,
                                  size: 20,
                                  color: colors.error,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _confirmDeleteGroup(
    BuildContext context,
    WidgetRef ref,
    GroupOrder group,
    String actorUid,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Group'),
        content: Text(
          'Delete "${group.title}" permanently? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(groupOrdersProvider.notifier)
          .deleteGroup(groupId: group.id, actorUid: actorUid);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Deleted "${group.title}".')));
      }
    }
  }
}
