import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_settings_controller.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/platform_helper.dart';
import '../../../shared/theme/retailer_brand_theme.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../cart_items/data/cart_repository.dart';
import '../../cart_items/presentation/cart_controller.dart';
import '../../cost_splitting/domain/cost_splitting.dart';
import '../../group_orders/domain/group_order_models.dart';
import '../../group_orders/presentation/group_orders_controller.dart';
import '../domain/checkout_models.dart';
import 'checkout_controller.dart';
import 'quick_commerce_picker.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({required this.groupId, super.key});

  final String groupId;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _deliveryController = TextEditingController();
  final _handlingController = TextEditingController();
  final _otherController = TextEditingController();
  final _discountController = TextEditingController();
  final _noteController = TextEditingController();
  final _orderRefController = TextEditingController();
  final Set<String> _checkedKeys = <String>{};
  bool _prefilledFromLocked = false;
  bool _isSavingBill = false;
  String? _error;

  @override
  void dispose() {
    _deliveryController.dispose();
    _handlingController.dispose();
    _otherController.dispose();
    _discountController.dispose();
    _noteController.dispose();
    _orderRefController.dispose();
    super.dispose();
  }

  int _parse(TextEditingController c) =>
      CartValidators.parseRupeesToPaise(c.text) ?? 0;

  String _paiseToField(int paise) {
    if (paise <= 0) return '';
    if (paise % 100 == 0) return (paise ~/ 100).toString();
    return (paise / 100).toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final groups = ref.watch(groupOrdersProvider);
    final group = groups.where((g) => g.id == widget.groupId).firstOrNull;
    final currentUid =
        ref.watch(authControllerProvider).user?.uid ?? 'local_dev_user';
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    if (group == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: const Center(child: Text('Group not found.')),
      );
    }

    final brand = RetailerBrandTheme.of(group.platform);
    final allItems =
        ref.watch(cartControllerProvider)[widget.groupId] ?? const [];
    final manifest = CheckoutService.buildManifest(
      group: group,
      items: allItems,
    );
    final checkoutState = ref.watch(checkoutControllerProvider);
    final reconciliation = checkoutState.reconciliationsByGroup[group.id];
    final payments = checkoutState.paymentsByGroup[group.id] ?? const {};
    final isOrganizerOrCoordinator =
        currentUid == group.creatorUid ||
        currentUid == group.checkoutCoordinatorUid;

    if (!_prefilledFromLocked && reconciliation != null) {
      _prefilledFromLocked = true;
      _deliveryController.text = _paiseToField(
        reconciliation.actualCharges.deliveryPaise,
      );
      _handlingController.text = _paiseToField(
        reconciliation.actualCharges.handlingPaise,
      );
      _otherController.text = _paiseToField(
        reconciliation.actualCharges.otherSharedPaise,
      );
      _discountController.text = _paiseToField(
        reconciliation.actualCharges.discountPaise,
      );
      _orderRefController.text = reconciliation.orderReference;
    }

    final liveDeliveryPaise = _parse(_deliveryController);
    final liveHandlingPaise = _parse(_handlingController);
    final liveOtherPaise = _parse(_otherController);
    final liveDiscountPaise = _parse(_discountController);
    final isBillSaved = reconciliation != null;
    final summaryDelivery = isBillSaved && _deliveryController.text.isEmpty
        ? reconciliation.actualCharges.deliveryPaise
        : liveDeliveryPaise;
    final summaryHandling = isBillSaved && _handlingController.text.isEmpty
        ? reconciliation.actualCharges.handlingPaise
        : liveHandlingPaise;
    final summaryOther = isBillSaved && _otherController.text.isEmpty
        ? reconciliation.actualCharges.otherSharedPaise
        : liveOtherPaise;
    final summaryDiscount = isBillSaved && _discountController.text.isEmpty
        ? reconciliation.actualCharges.discountPaise
        : liveDiscountPaise;

    final netCharges =
        summaryDelivery + summaryHandling + summaryOther - summaryDiscount;
    final finalOrderValuePaise = group.combinedSubtotalPaise + netCharges < 0
        ? 0
        : group.combinedSubtotalPaise + netCharges;

    final contributors = <String>{
      for (final item in manifest.items) ...item.contributorNames,
    }.toList();
    final extraNote = _noteController.text.trim();
    final allItemNotes = <String>{
      for (final item in manifest.items) ...item.notes,
    }.toList();

    final preferredSplit = ref.watch(appSettingsProvider).defaultSplitMethod;
    final effectiveSplit = preferredSplit == SplitMethod.custom
        ? SplitMethod.proportional
        : preferredSplit;

    final myShare = reconciliation?.shares
        .where((s) => s.uid == currentUid)
        .firstOrNull;
    final organizerName =
        group.participants
            .where((p) => p.uid == group.creatorUid)
            .firstOrNull
            ?.displayName ??
        'Organizer';

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // 1. Complete Order Summary Card
          Card(
            color: isDark ? brand.darkBg : brand.lightBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: brand.primary.withValues(alpha: 0.45)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Chip(
                        backgroundColor: brand.primary,
                        side: BorderSide.none,
                        visualDensity: VisualDensity.compact,
                        label: Text(
                          group.platform.displayName,
                          style: TextStyle(
                            color: brand.onPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Order Summary',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _SummaryRow(
                    label: 'Minimum Order Value',
                    value: CurrencyFormatter.formatPaise(
                      group.targetAmountPaise,
                    ),
                  ),
                  _SummaryRow(
                    label: 'Items Subtotal',
                    value: CurrencyFormatter.formatPaise(
                      group.combinedSubtotalPaise,
                    ),
                  ),
                  _SummaryRow(
                    label: 'Items / Units',
                    value:
                        '${manifest.items.length} items (${manifest.totalUnits} units)',
                  ),
                  if (contributors.isNotEmpty)
                    _SummaryRow(
                      label: 'Added by',
                      value: contributors.join(', '),
                    ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(height: 1),
                  ),
                  _SummaryRow(
                    label: 'Delivery Charges',
                    value: CurrencyFormatter.formatPaise(summaryDelivery),
                  ),
                  _SummaryRow(
                    label: 'Handling Charges',
                    value: CurrencyFormatter.formatPaise(summaryHandling),
                  ),
                  _SummaryRow(
                    label: 'Other Charges',
                    value: CurrencyFormatter.formatPaise(summaryOther),
                  ),
                  if (summaryDiscount > 0)
                    _SummaryRow(
                      label: 'Discount',
                      value:
                          '-${CurrencyFormatter.formatPaise(summaryDiscount)}',
                      valueColor: colors.primary,
                    ),
                  if (allItemNotes.isNotEmpty || extraNote.isNotEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider(height: 1),
                    ),
                    Text(
                      'Notes',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [
                        ...allItemNotes,
                        if (extraNote.isNotEmpty) extraNote,
                      ].join(' • '),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(height: 1),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Final Order Value',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.formatPaise(finalOrderValuePaise),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: isDark ? brand.darkText : brand.lightText,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  // Organizer UPI ID inside Order Summary
                  if (group.organizerUpiId != null &&
                      group.organizerUpiId!.isNotEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Divider(height: 1),
                    ),
                    Builder(
                      builder: (context) {
                        final upiId = group.organizerUpiId!;
                        final amountRupees = myShare != null
                            ? (myShare.totalDuePaise / 100).toStringAsFixed(2)
                            : null;
                        final payUri =
                            'upi://pay?pa=${Uri.encodeComponent(upiId)}'
                            '&pn=${Uri.encodeComponent(organizerName)}'
                            '${amountRupees != null ? '&am=$amountRupees' : ''}'
                            '&cu=INR'
                            '&tn=${Uri.encodeComponent('HostelCart ${group.title}')}';

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.account_balance_wallet_outlined,
                                  size: 18,
                                  color: isDark
                                      ? brand.darkText
                                      : brand.lightText,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Organizer UPI ID',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                            ),
                                      ),
                                      Text(
                                        upiId,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Copy UPI ID',
                                  onPressed: () {
                                    Clipboard.setData(
                                      ClipboardData(text: upiId),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('UPI ID copied: $upiId'),
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.copy_outlined,
                                    size: 18,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            OutlinedButton.icon(
                              onPressed: () => PlatformHelper.openExternalUrl(
                                context,
                                url: payUri,
                                fallbackCopyText: upiId,
                                fallbackLabel: 'UPI ID',
                              ),
                              icon: const Icon(Icons.currency_rupee_rounded),
                              label: Text(
                                myShare != null
                                    ? 'Pay ${CurrencyFormatter.formatPaise(myShare.totalDuePaise)} via UPI'
                                    : 'Pay Organizer via UPI',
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
          ),

          const SizedBox(height: 18),

          // 2. Checkout Manifest Checklist
          Row(
            children: [
              Expanded(
                child: Text(
                  'Checkout Checklist (${manifest.items.length} items)',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              if (manifest.items.isNotEmpty)
                TextButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: manifest.toClipboardText()),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Product list copied to clipboard.'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.copy_outlined, size: 18),
                  label: const Text('Copy List'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Card(
            child: manifest.items.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No items added to this group yet.'),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < manifest.items.length; i++) ...[
                        if (i > 0) const Divider(height: 1),
                        CheckboxListTile(
                          value: _checkedKeys.contains(manifest.items[i].key),
                          onChanged: (checked) {
                            setState(() {
                              if (checked == true) {
                                _checkedKeys.add(manifest.items[i].key);
                              } else {
                                _checkedKeys.remove(manifest.items[i].key);
                              }
                            });
                          },
                          title: Text(
                            '${manifest.items[i].productName} × ${manifest.items[i].totalQuantity}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${manifest.items[i].contributorNames.join(', ')} • ${CurrencyFormatter.formatPaise(manifest.items[i].subtotalPaise)}'
                            '${manifest.items[i].notes.isNotEmpty ? '\nNote: ${manifest.items[i].notes.join(' | ')}' : ''}',
                            style: const TextStyle(
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
          ),

          // 3. Final Bill Reconciliation (Save Final Bill before final Checkout)
          if (isOrganizerOrCoordinator) ...[
            const SizedBox(height: 22),
            Text(
              'Final Bill Reconciliation',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_error != null) ...[
                      Text(_error!, style: TextStyle(color: colors.error)),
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
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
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
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _discountController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Discount',
                              hintText: '0',
                              prefixText: '-₹ ',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _noteController,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Extra Note (Optional)',
                        hintText: 'e.g. Call at Hostel Gate A',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _orderRefController,
                      decoration: const InputDecoration(
                        labelText: 'Non-sensitive Order Reference',
                        hintText: 'e.g. ORD-94821',
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: colors.primary,
                              foregroundColor: colors.onPrimary,
                            ),
                            onPressed: (isBillSaved || _isSavingBill)
                                ? null
                                : () async {
                                    setState(() {
                                      _error = null;
                                      _isSavingBill = true;
                                    });
                                    await Future<void>.delayed(
                                      const Duration(milliseconds: 220),
                                    );
                                    if (!mounted) return;
                                    try {
                                      final refText =
                                          _orderRefController.text
                                              .trim()
                                              .isEmpty
                                          ? 'BILL-${DateTime.now().millisecondsSinceEpoch}'
                                          : _orderRefController.text.trim();
                                      ref
                                          .read(
                                            checkoutControllerProvider.notifier,
                                          )
                                          .confirmAndReconcile(
                                            group: group,
                                            actorUid: currentUid,
                                            actualCharges: ChargeBreakdown(
                                              deliveryPaise: _parse(
                                                _deliveryController,
                                              ),
                                              handlingPaise: _parse(
                                                _handlingController,
                                              ),
                                              otherSharedPaise: _parse(
                                                _otherController,
                                              ),
                                              discountPaise: _parse(
                                                _discountController,
                                              ),
                                            ),
                                            orderReference: refText,
                                            splitMethodOverride: effectiveSplit,
                                          );
                                      setState(() {
                                        _orderRefController.text = refText;
                                      });
                                    } catch (error) {
                                      setState(() => _error = error.toString());
                                    } finally {
                                      if (mounted) {
                                        setState(() => _isSavingBill = false);
                                      }
                                    }
                                  },
                            icon: _isSavingBill
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Icon(
                                    isBillSaved
                                        ? Icons.check_circle_outline
                                        : Icons.save_outlined,
                                  ),
                            label: Text(
                              _isSavingBill
                                  ? 'Saving...'
                                  : isBillSaved
                                  ? 'Saved'
                                  : 'Save Final Bill',
                            ),
                          ),
                        ),
                        if (isBillSaved) ...[
                          const SizedBox(width: 10),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 48),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                            ),
                            onPressed: () {
                              ref
                                  .read(checkoutControllerProvider.notifier)
                                  .unsaveFinalBill(group.id);
                            },
                            icon: const Icon(Icons.undo_rounded, size: 18),
                            label: const Text('Unsave'),
                          ),
                        ],
                      ],
                    ),
                    if (isBillSaved) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            size: 16,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Final bill saved. Tap "Final Checkout" below to proceed.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],

          // Split Breakdown after Final Bill is saved
          if (reconciliation != null) ...[
            const SizedBox(height: 20),
            Text(
              'Final Split (Ref: ${reconciliation.orderReference})',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Total: ${CurrencyFormatter.formatPaise(reconciliation.finalPayablePaise)} • Payments are settled directly via UPI outside HostelCart.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: reconciliation.shares.map((share) {
                  final record = payments[share.uid];
                  return ListTile(
                    title: Text(share.displayName),
                    subtitle: Text(
                      record?.status.label ??
                          ExternalPaymentStatus.pending.label,
                    ),
                    trailing: Text(
                      CurrencyFormatter.formatPaise(share.totalDuePaise),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],

          // 4. Final Checkout button (marks group Checked Out -> My Orders + opens installed app picker)
          const SizedBox(height: 22),
          if (group.status == GroupStatus.completed) ...[
            Card(
              color: isDark ? brand.darkBg : brand.lightBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: brand.primary.withValues(alpha: 0.45)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          color: isDark ? brand.darkText : brand.lightText,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Checked Out • Saved to My Orders',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isDark ? brand.darkText : brand.lightText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: brand.primary,
                              foregroundColor: brand.onPrimary,
                            ),
                            onPressed: () => context.go('/orders'),
                            icon: const Icon(Icons.receipt_long_outlined),
                            label: const Text('My Orders'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                          onPressed: () => launchQuickCommerceCheckout(
                            context,
                            group: group,
                            manifest: manifest,
                          ),
                          icon: const Icon(Icons.open_in_new_rounded, size: 18),
                          label: const Text('Apps'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: brand.primary,
                foregroundColor: brand.onPrimary,
              ),
              onPressed: isBillSaved
                  ? () async {
                      ref
                          .read(groupOrdersProvider.notifier)
                          .markCheckedOut(
                            groupId: group.id,
                            sharedChargesPaise:
                                reconciliation.actualCharges.netSharedPaise,
                          );
                      await launchQuickCommerceCheckout(
                        context,
                        group: group,
                        manifest: manifest,
                      );
                    }
                  : null,
              icon: const Icon(Icons.shopping_bag_outlined),
              label: const Text('Final Checkout'),
            ),
            if (!isBillSaved) ...[
              const SizedBox(height: 6),
              Text(
                'Save the final bill above to enable Final Checkout.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: valueColor ?? colors.onSurface,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
