import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../cart_items/domain/cart_item_models.dart';
import '../../cart_items/presentation/cart_controller.dart';
import 'group_orders_controller.dart';
import 'invite_share_card.dart';

class GroupDetailScreen extends ConsumerWidget {
  const GroupDetailScreen({required this.groupId, super.key});

  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(groupOrdersProvider);
    final group = groups.where((g) => g.id == groupId).firstOrNull;
    final allItems = ref.watch(cartControllerProvider)[groupId] ?? const [];
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final currentUser = ref.watch(authControllerProvider).user;
    final currentUid = currentUser?.uid ?? 'local_dev_user';

    if (group == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Group')),
        body: const Center(child: Text('Group not found.')),
      );
    }

    final isCreator = group.creatorUid == currentUid;
    final myItems = allItems.where((i) => i.ownerUid == currentUid).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(group.title),
        actions: [
          IconButton(
            tooltip: 'Checkout & Final Bill',
            onPressed: () => context.push('/groups/${group.id}/checkout'),
            icon: const Icon(Icons.shopping_bag_outlined),
          ),
          IconButton(
            tooltip: 'Charge Split & Lock',
            onPressed: () => context.push('/groups/${group.id}/split'),
            icon: const Icon(Icons.calculate_outlined),
          ),
          IconButton(
            tooltip: 'Private Cart Mode',
            onPressed: () => context.push('/groups/${group.id}/privacy'),
            icon: const Icon(Icons.lock_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Target summary card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Chip(label: Text(group.platform.displayName)),
                      const SizedBox(width: 8),
                      Chip(
                        avatar: Icon(
                          group.isTargetReached
                              ? Icons.check_circle_outline
                              : Icons.timelapse,
                          size: 16,
                        ),
                        label: Text(group.status.label),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        CurrencyFormatter.formatPaise(
                          group.combinedSubtotalPaise,
                        ),
                        style: theme.textTheme.headlineLarge?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        'Target ${CurrencyFormatter.formatPaise(group.targetAmountPaise)}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: group.progressFraction,
                      minHeight: 10,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    group.isTargetReached
                        ? 'Target reached! Ready to coordinate.'
                        : '${CurrencyFormatter.formatPaise(group.remainingPaise)} remaining to reach Target',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  if (group.status.isEditable) ...[
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () =>
                          context.push('/groups/${group.id}/items/add'),
                      icon: const Icon(Icons.add),
                      label: const Text('Add My Items'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // My items section (owner always sees own items)
          Text(
            'My Items (${myItems.length})',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (myItems.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'You have not added any items yet.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            Card(
              child: Column(
                children: myItems.map((item) {
                  return ListTile(
                    title: Text(item.productName),
                    subtitle: Text(
                      '${item.quantity} × ${CurrencyFormatter.formatPaise(item.unitPricePaise)}'
                      '${item.note != null ? ' • ${item.note}' : ''}',
                      style: const TextStyle(
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          CurrencyFormatter.formatPaise(item.subtotalPaise),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (group.status.isEditable) ...[
                          IconButton(
                            tooltip: 'Edit item',
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            onPressed: () => context.push(
                              '/groups/${group.id}/items/edit',
                              extra: item,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Remove item',
                            icon: Icon(
                              Icons.delete_outline,
                              size: 20,
                              color: colors.error,
                            ),
                            onPressed: () => _confirmRemoveItem(
                              context,
                              ref,
                              item,
                              currentUid,
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          const SizedBox(height: 16),

          // Invite card
          if (group.activeInvite != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Invite Code', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: SelectableText(
                            group.activeInvite!.token,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontFamily: 'monospace',
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Copy invite code',
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(text: group.activeInvite!.token),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Invite code copied.'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.copy_outlined),
                        ),
                        Builder(
                          builder: (buttonContext) {
                            return IconButton.filledTonal(
                              tooltip: 'Share invite banner',
                              onPressed: () async {
                                final messenger = ScaffoldMessenger.of(context);
                                final box =
                                    buttonContext.findRenderObject()
                                        as RenderBox?;
                                final origin = box == null
                                    ? null
                                    : box.localToGlobal(Offset.zero) & box.size;
                                final fallbackText =
                                    InviteShareCard.buildCaption(group);

                                try {
                                  final result =
                                      await InviteShareCard.shareGroupInvite(
                                        group: group,
                                        sharePositionOrigin: origin,
                                      );
                                  if (result.status ==
                                      ShareResultStatus.unavailable) {
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: const Text(
                                          'Share sheet is unavailable on this device.',
                                        ),
                                        action: SnackBarAction(
                                          label: 'Copy',
                                          onPressed: () {
                                            Clipboard.setData(
                                              ClipboardData(text: fallbackText),
                                            );
                                          },
                                        ),
                                      ),
                                    );
                                  }
                                } on MissingPluginException {
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: const Text(
                                        'Native share plugin not loaded. Stop & rebuild the app with flutter run.',
                                      ),
                                      action: SnackBarAction(
                                        label: 'Copy',
                                        onPressed: () {
                                          Clipboard.setData(
                                            ClipboardData(text: fallbackText),
                                          );
                                        },
                                      ),
                                    ),
                                  );
                                } catch (error) {
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Could not open share sheet: $error',
                                      ),
                                      action: SnackBarAction(
                                        label: 'Copy',
                                        onPressed: () {
                                          Clipboard.setData(
                                            ClipboardData(text: fallbackText),
                                          );
                                        },
                                      ),
                                    ),
                                  );
                                }
                              },
                              icon: const Icon(Icons.share_outlined),
                            );
                          },
                        ),
                      ],
                    ),
                    if (isCreator) ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () => ref
                            .read(groupOrdersProvider.notifier)
                            .rotateInvite(
                              groupId: group.id,
                              actorUid: currentUid,
                            ),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Revoke & Rotate Invite'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),

          // Participants list (public-safe aggregate only)
          Text(
            'Participants (${group.participants.length}/${group.participantLimit})',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: group.participants.map((p) {
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.primaryContainer,
                    child: Text(
                      p.displayName.isNotEmpty
                          ? p.displayName[0].toUpperCase()
                          : '?',
                      style: TextStyle(color: colors.onPrimaryContainer),
                    ),
                  ),
                  title: Text(p.displayName),
                  subtitle: Text(
                    p.hideProductsFromParticipants
                        ? 'Products hidden by participant'
                        : p.role.name.toUpperCase(),
                  ),
                  trailing: Text(
                    CurrencyFormatter.formatPaise(p.contributionAmountPaise),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmRemoveItem(
    BuildContext context,
    WidgetRef ref,
    CartItem item,
    String actorUid,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Item'),
        content: Text('Remove "${item.productName}" from this group?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      ref
          .read(cartControllerProvider.notifier)
          .removeItem(groupId: groupId, itemId: item.id, actorUid: actorUid);
    }
  }
}
