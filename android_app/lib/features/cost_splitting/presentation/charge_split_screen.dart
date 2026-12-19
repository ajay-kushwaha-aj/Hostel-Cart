import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../cart_items/data/cart_repository.dart';
import '../../group_orders/domain/group_order_models.dart';
import '../../group_orders/presentation/group_orders_controller.dart';
import '../domain/cost_splitting.dart';

class ChargeSplitScreen extends ConsumerStatefulWidget {
  const ChargeSplitScreen({required this.groupId, super.key});

  final String groupId;

  @override
  ConsumerState<ChargeSplitScreen> createState() => _ChargeSplitScreenState();
}

class _ChargeSplitScreenState extends ConsumerState<ChargeSplitScreen> {
  final _deliveryController = TextEditingController(text: '0');
  final _platformFeeController = TextEditingController(text: '0');
  final _discountController = TextEditingController(text: '0');
  SplitMethod? _selectedMethod;

  @override
  void dispose() {
    _deliveryController.dispose();
    _platformFeeController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  int _parse(TextEditingController controller) {
    return CartValidators.parseRupeesToPaise(controller.text) ?? 0;
  }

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
        appBar: AppBar(title: const Text('Charge Split')),
        body: const Center(child: Text('Group not found.')),
      );
    }

    final method = _selectedMethod ?? group.splitMethod;
    final breakdown = ChargeBreakdown(
      deliveryPaise: _parse(_deliveryController),
      platformFeePaise: _parse(_platformFeeController),
      discountPaise: _parse(_discountController),
    );

    final inputs = group.participants
        .where((p) => p.isActive)
        .map(
          (p) => ParticipantShareInput(
            uid: p.uid,
            displayName: p.displayName,
            itemSubtotalPaise: p.contributionAmountPaise,
          ),
        )
        .toList();

    List<ParticipantShareResult> results = const [];
    String? allocationError;
    try {
      results = CostSplitter.allocate(
        participants: inputs,
        method: method == SplitMethod.custom ? SplitMethod.equal : method,
        sharedChargesPaise: breakdown.netSharedPaise,
        remainderRecipientUid: group.creatorUid,
      );
    } catch (error) {
      allocationError = error.toString().replaceFirst('Bad state: ', '');
    }

    final isCreator = group.creatorUid == currentUid;

    return Scaffold(
      appBar: AppBar(title: const Text('Charge Split & Lock')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Split Method', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          SegmentedButton<SplitMethod>(
            segments: SplitMethod.values
                .map((m) => ButtonSegment(value: m, label: Text(m.label)))
                .toList(),
            selected: {method},
            onSelectionChanged: (s) =>
                setState(() => _selectedMethod = s.first),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Estimated Shared Charges (INR)',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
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
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _platformFeeController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Platform Fee',
                            prefixText: '₹ ',
                          ),
                          onChanged: (_) => setState(() {}),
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
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Net Shared Charges: ${CurrencyFormatter.formatPaise(breakdown.netSharedPaise)}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (allocationError != null)
            Card(
              color: colors.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  allocationError,
                  style: TextStyle(color: colors.onErrorContainer),
                ),
              ),
            )
          else ...[
            Text(
              'Estimated Breakdown (Exact Integer Paise)',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: results.map((r) {
                  return ListTile(
                    title: Text(r.displayName),
                    subtitle: Text(
                      'Items ${CurrencyFormatter.formatPaise(r.itemSubtotalPaise)} • '
                      'Charge ${CurrencyFormatter.formatPaise(r.allocatedSharedChargePaise)}'
                      '${r.roundingRemainderPaise != 0 ? ' (incl. ${r.roundingRemainderPaise}p rounding)' : ''}',
                      style: const TextStyle(
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    trailing: Text(
                      CurrencyFormatter.formatPaise(r.totalDuePaise),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
          const SizedBox(height: 20),
          if (isCreator) ...[
            if (group.status.isEditable)
              FilledButton.icon(
                onPressed: () {
                  ref
                      .read(groupOrdersProvider.notifier)
                      .updateSplitMethod(
                        groupId: group.id,
                        method: method,
                        sharedChargesPaise: breakdown.netSharedPaise,
                      );
                  ref
                      .read(groupOrdersProvider.notifier)
                      .lockGroup(groupId: group.id, actorUid: currentUid);
                },
                icon: const Icon(Icons.lock),
                label: const Text('Lock Group for Checkout'),
              )
            else if (group.status == GroupStatus.locked)
              OutlinedButton.icon(
                onPressed: () => ref
                    .read(groupOrdersProvider.notifier)
                    .unlockGroup(groupId: group.id, actorUid: currentUid),
                icon: const Icon(Icons.lock_open),
                label: const Text('Unlock Group'),
              ),
          ],
        ],
      ),
    );
  }
}
