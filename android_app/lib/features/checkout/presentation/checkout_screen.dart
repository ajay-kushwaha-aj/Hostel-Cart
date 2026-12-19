import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../cart_items/data/cart_repository.dart';
import '../../cart_items/presentation/cart_controller.dart';
import '../../cost_splitting/domain/cost_splitting.dart';
import '../../group_orders/presentation/group_orders_controller.dart';
import '../../privacy/domain/privacy_models.dart';
import '../../privacy/presentation/privacy_controller.dart';
import '../domain/checkout_models.dart';
import 'checkout_controller.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({required this.groupId, super.key});

  final String groupId;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _deliveryController = TextEditingController(text: '0');
  final _feeController = TextEditingController(text: '0');
  final _discountController = TextEditingController(text: '0');
  final _orderRefController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _deliveryController.dispose();
    _feeController.dispose();
    _discountController.dispose();
    _orderRefController.dispose();
    super.dispose();
  }

  int _parse(TextEditingController c) =>
      CartValidators.parseRupeesToPaise(c.text) ?? 0;

  @override
  Widget build(BuildContext context) {
    final groups = ref.watch(groupOrdersProvider);
    final group = groups.where((g) => g.id == widget.groupId).firstOrNull;
    final currentUid =
        ref.watch(authControllerProvider).user?.uid ?? 'local_dev_user';
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (group == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: const Center(child: Text('Group not found.')),
      );
    }

    final allItems =
        ref.watch(cartControllerProvider)[widget.groupId] ?? const [];
    final rawConsents = ref.watch(consentControllerProvider);
    final groupConsents = <String, CoordinatorConsent>{
      for (final entry in rawConsents.entries)
        if (entry.key.startsWith('${widget.groupId}::'))
          entry.value.id: entry.value,
    };

    // Consent-filtered checklist — never leaks hidden items!
    final visibleItems = PrivacyAccessService.filterVisibleItems(
      items: allItems,
      viewerUid: currentUid,
      group: group,
      consentsById: groupConsents,
    );

    final checkoutState = ref.watch(checkoutControllerProvider);
    final reconciliation = checkoutState.reconciliationsByGroup[group.id];
    final payments = checkoutState.paymentsByGroup[group.id] ?? const {};
    final handoffUrl = RetailerHandoffUrls.safeLaunchUrlFor(group.platform);
    final isCoordinatorOrCreator =
        currentUid == group.creatorUid ||
        currentUid == group.checkoutCoordinatorUid;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout & Final Bill')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: colors.surfaceContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.open_in_new,
                        size: 18,
                        color: colors.secondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Manual Retailer Checkout (${group.platform.displayName})',
                          style: theme.textTheme.labelLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'HostelCart does not automatically transfer your cart. Add consented items manually in the retailer app and record the Final Bill below.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  if (handoffUrl != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Official site: $handoffUrl',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Checkout Checklist (${visibleItems.length} visible items)',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: visibleItems.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'No items visible. Private items remain hidden unless owners grant consent.',
                    ),
                  )
                : Column(
                    children: visibleItems.map((item) {
                      return CheckboxListTile(
                        value: false,
                        onChanged: (_) {},
                        title: Text(item.productName),
                        subtitle: Text(
                          'Qty ${item.quantity} • ${CurrencyFormatter.formatPaise(item.subtotalPaise)}',
                          style: const TextStyle(
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          ),
          const SizedBox(height: 20),
          if (isCoordinatorOrCreator) ...[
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
                            decoration: const InputDecoration(
                              labelText: 'Delivery',
                              prefixText: '₹ ',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _feeController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Fees',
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
                            decoration: const InputDecoration(
                              labelText: 'Discount',
                              prefixText: '-₹ ',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _orderRefController,
                      decoration: const InputDecoration(
                        labelText: 'Non-sensitive Order Reference',
                        hintText: 'e.g. ORD-94821',
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () {
                        setState(() => _error = null);
                        try {
                          ref
                              .read(checkoutControllerProvider.notifier)
                              .confirmAndReconcile(
                                group: group,
                                actorUid: currentUid,
                                actualCharges: ChargeBreakdown(
                                  deliveryPaise: _parse(_deliveryController),
                                  platformFeePaise: _parse(_feeController),
                                  discountPaise: _parse(_discountController),
                                ),
                                orderReference: _orderRefController.text,
                              );
                        } catch (error) {
                          setState(() => _error = error.toString());
                        }
                      },
                      child: const Text('Save Final Bill'),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (reconciliation != null) ...[
            const SizedBox(height: 20),
            Text(
              'Final Bill (Ref: ${reconciliation.orderReference})',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Total: ${CurrencyFormatter.formatPaise(reconciliation.finalPayablePaise)} • Payments are coordinated directly outside HostelCart.',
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
        ],
      ),
    );
  }
}
