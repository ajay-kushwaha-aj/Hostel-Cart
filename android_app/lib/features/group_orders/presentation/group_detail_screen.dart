import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/config/app_settings_controller.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/platform_helper.dart';
import '../../../shared/theme/retailer_brand_theme.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../cart_items/data/cart_repository.dart';
import '../../cart_items/domain/cart_item_models.dart';
import '../../cart_items/presentation/cart_controller.dart';
import '../../checkout/presentation/checkout_controller.dart';
import '../../cost_splitting/domain/cost_splitting.dart';
import '../domain/group_order_models.dart';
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
    final brand = RetailerBrandTheme.of(group.platform);
    final isDark = theme.brightness == Brightness.dark;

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
          if (isCreator)
            IconButton(
              tooltip: 'Delete Group',
              onPressed: () =>
                  _confirmDeleteGroup(context, ref, group, currentUid),
              icon: Icon(Icons.delete_outline, color: colors.error),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Target summary card (styled with native retailer brand palette)
          Card(
            color: isDark ? brand.darkBg : brand.lightBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: brand.primary.withValues(alpha: 0.45)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Chip(
                        backgroundColor: brand.primary,
                        side: BorderSide.none,
                        label: Text(
                          group.platform.displayName,
                          style: TextStyle(
                            color: brand.onPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Chip(
                        backgroundColor: isDark
                            ? colors.surfaceContainerHigh
                            : Colors.white,
                        avatar: Icon(
                          group.isTargetReached
                              ? Icons.check_circle_outline
                              : Icons.timelapse,
                          size: 16,
                          color: isDark ? brand.darkText : brand.lightText,
                        ),
                        label: Text(
                          group.status.label,
                          style: TextStyle(
                            color: isDark ? brand.darkText : brand.lightText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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
                          color: isDark ? brand.darkText : brand.lightText,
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
                      color: brand.primary,
                      backgroundColor: isDark
                          ? Colors.white.withValues(alpha: 0.14)
                          : Colors.white.withValues(alpha: 0.75),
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
          // Inline platform Checkout button + Charges + Lock Final Price & Split
          if (group.isTargetReached ||
              ref
                      .watch(checkoutControllerProvider)
                      .reconciliationsByGroup[group.id] !=
                  null) ...[
            const SizedBox(height: 16),
            _GroupCheckoutAndSplitCard(group: group, currentUid: currentUid),
          ],
          const SizedBox(height: 16),

          // Group items section (shared with organizer for checkout)
          Text(
            'Group Items (${allItems.length})',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (allItems.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'No items have been added to this group yet.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            Card(
              child: Column(
                children: allItems.map((item) {
                  final ownerName =
                      group.participants
                          .where((p) => p.uid == item.ownerUid)
                          .firstOrNull
                          ?.displayName ??
                      'Member';
                  final isMine = item.ownerUid == currentUid;
                  return ListTile(
                    title: Text(item.productName),
                    subtitle: Text(
                      '$ownerName • ${item.quantity} × ${CurrencyFormatter.formatPaise(item.unitPricePaise)}'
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
                        if (isMine && group.status.isEditable) ...[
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
                  subtitle: Text(p.role.name.toUpperCase()),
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
        context.go('/groups');
      }
    }
  }
}

class _GroupCheckoutAndSplitCard extends ConsumerStatefulWidget {
  const _GroupCheckoutAndSplitCard({
    required this.group,
    required this.currentUid,
  });

  final GroupOrder group;
  final String currentUid;

  @override
  ConsumerState<_GroupCheckoutAndSplitCard> createState() =>
      _GroupCheckoutAndSplitCardState();
}

class _GroupCheckoutAndSplitCardState
    extends ConsumerState<_GroupCheckoutAndSplitCard> {
  final _deliveryController = TextEditingController();
  final _handlingController = TextEditingController();
  final _otherController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _deliveryController.dispose();
    _handlingController.dispose();
    _otherController.dispose();
    super.dispose();
  }

  int _parsePaise(TextEditingController c) =>
      CartValidators.parseRupeesToPaise(c.text) ?? 0;

  String _splitLabel(SplitMethod method) {
    switch (method) {
      case SplitMethod.equal:
        return 'Equal';
      case SplitMethod.proportional:
        return 'Proportional';
      case SplitMethod.custom:
        return 'Custom';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final group = widget.group;
    final brand = RetailerBrandTheme.of(group.platform);
    final preferredSplit = ref.watch(appSettingsProvider).defaultSplitMethod;
    final effectiveSplit = preferredSplit == SplitMethod.custom
        ? SplitMethod.proportional
        : preferredSplit;
    final reconciliation = ref
        .watch(checkoutControllerProvider)
        .reconciliationsByGroup[group.id];

    final deliveryPaise = _parsePaise(_deliveryController);
    final handlingPaise = _parsePaise(_handlingController);
    final otherPaise = _parsePaise(_otherController);
    final totalExtraPaise = deliveryPaise + handlingPaise + otherPaise;
    final previewFinalPaise = group.combinedSubtotalPaise + totalExtraPaise;

    return Card(
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (reconciliation == null) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Charges & Final Price',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Split: ${_splitLabel(effectiveSplit)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_error != null) ...[
                Text(
                  _error!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.error,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _deliveryController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Delivery',
                        hintText: '0',
                        prefixText: '₹ ',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _handlingController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Handling',
                        hintText: '0',
                        prefixText: '₹ ',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _otherController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Other',
                        hintText: '0',
                        prefixText: '₹ ',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Final Price (Items + Charges)',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      CurrencyFormatter.formatPaise(previewFinalPaise),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.primary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: brand.primary,
                  foregroundColor: brand.onPrimary,
                ),
                onPressed: () {
                  setState(() => _error = null);
                  try {
                    final refCode =
                        'LOCK-${DateTime.now().millisecondsSinceEpoch}';
                    ref
                        .read(checkoutControllerProvider.notifier)
                        .confirmAndReconcile(
                          group: group,
                          actorUid: widget.currentUid,
                          actualCharges: ChargeBreakdown(
                            deliveryPaise: deliveryPaise,
                            handlingPaise: handlingPaise,
                            otherSharedPaise: otherPaise,
                          ),
                          orderReference: refCode,
                          splitMethodOverride: effectiveSplit,
                        );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Final price locked (${CurrencyFormatter.formatPaise(previewFinalPaise)}) & split ${_splitLabel(effectiveSplit).toLowerCase()}ly.',
                        ),
                      ),
                    );
                  } catch (error) {
                    setState(() => _error = error.toString());
                  }
                },
                icon: const Icon(Icons.lock_outline),
                label: const Text('Lock Final Price & Split'),
              ),
            ] else ...[
              Row(
                children: [
                  Icon(Icons.lock, size: 18, color: colors.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Final Price Locked: ${CurrencyFormatter.formatPaise(reconciliation.finalPayablePaise)}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Split by ${_splitLabel(effectiveSplit)} • Delivery ${CurrencyFormatter.formatPaise(reconciliation.actualCharges.deliveryPaise)} • Handling ${CurrencyFormatter.formatPaise(reconciliation.actualCharges.handlingPaise)} • Other ${CurrencyFormatter.formatPaise(reconciliation.actualCharges.otherSharedPaise)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 10),
              for (final share in reconciliation.shares)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${share.displayName} (Items ${CurrencyFormatter.formatPaise(share.itemSubtotalPaise)} + Charge ${CurrencyFormatter.formatPaise(share.allocatedSharedChargePaise)})',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      Text(
                        CurrencyFormatter.formatPaise(share.totalDuePaise),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 14),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: brand.primary,
                  foregroundColor: brand.onPrimary,
                ),
                onPressed: () => context.push('/groups/${group.id}/checkout'),
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Checkout'),
              ),
            ],
            if (group.organizerUpiId != null &&
                group.organizerUpiId!.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Builder(
                builder: (context) {
                  final upiId = group.organizerUpiId!;
                  final myShare = reconciliation?.shares
                      .where((s) => s.uid == widget.currentUid)
                      .firstOrNull;
                  final organizerName =
                      group.participants
                          .where((p) => p.uid == group.creatorUid)
                          .firstOrNull
                          ?.displayName ??
                      'Organizer';
                  final amountRupees = myShare != null
                      ? (myShare.totalDuePaise / 100).toStringAsFixed(2)
                      : null;
                  final payUri =
                      'upi://pay?pa=${Uri.encodeComponent(upiId)}'
                      '&pn=${Uri.encodeComponent(organizerName)}'
                      '${amountRupees != null ? '&am=$amountRupees' : ''}'
                      '&cu=INR'
                      '&tn=${Uri.encodeComponent('HostelCart ${group.title}')}';

                  return Row(
                    children: [
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 17,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Organizer UPI ID',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              upiId,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Copy UPI ID',
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: upiId));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('UPI ID copied: $upiId')),
                          );
                        },
                        icon: const Icon(Icons.copy_outlined, size: 17),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.onSurface,
                          backgroundColor: colors.surfaceContainerLowest,
                          side: BorderSide(color: colors.outlineVariant),
                          minimumSize: const Size(0, 34),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => PlatformHelper.openExternalUrl(
                          context,
                          url: payUri,
                          fallbackCopyText: upiId,
                          fallbackLabel: 'UPI ID',
                        ),
                        icon: const Icon(
                          Icons.currency_rupee_rounded,
                          size: 13,
                        ),
                        label: Text(
                          myShare != null
                              ? 'Pay ${CurrencyFormatter.formatPaise(myShare.totalDuePaise)}'
                              : 'Pay',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
