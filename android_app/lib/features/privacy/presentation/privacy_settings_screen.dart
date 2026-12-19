import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/presentation/auth_controller.dart';
import '../../group_orders/presentation/group_orders_controller.dart';
import '../domain/privacy_models.dart';
import 'privacy_controller.dart';

class PrivacySettingsScreen extends ConsumerWidget {
  const PrivacySettingsScreen({required this.groupId, super.key});

  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(groupOrdersProvider);
    final group = groups.where((g) => g.id == groupId).firstOrNull;
    final currentUid =
        ref.watch(authControllerProvider).user?.uid ?? 'local_dev_user';
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (group == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Private Cart Mode')),
        body: const Center(child: Text('Group not found.')),
      );
    }

    final me = group.participants.where((p) => p.uid == currentUid).firstOrNull;
    final hidesProducts = me?.hideProductsFromParticipants ?? true;
    final coordinatorUid = group.checkoutCoordinatorUid;

    final consents = ref.watch(consentControllerProvider);
    final currentConsent = coordinatorUid == null
        ? null
        : consents['$groupId::${currentUid}_$coordinatorUid'];

    return Scaffold(
      appBar: AppBar(title: const Text('Private Cart Mode')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: SwitchListTile(
              value: hidesProducts,
              onChanged: (value) {
                ref
                    .read(groupOrdersProvider.notifier)
                    .setParticipantPrivacy(
                      groupId: groupId,
                      uid: currentUid,
                      hideProducts: value,
                    );
              },
              secondary: Icon(
                hidesProducts ? Icons.lock : Icons.lock_open_outlined,
                color: colors.primary,
              ),
              title: const Text('Hide my products from participants'),
              subtitle: Text(
                hidesProducts
                    ? 'Other participants see only Your Contribution total. Names, quantities, item count, links, and notes stay hidden.'
                    : 'Other active members in this group can see your product details.',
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
                  Icon(Icons.info_outline, size: 20, color: colors.secondary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Important: When an order is placed on ${group.platform.displayName}, the retailer and delivery personnel may see products entered into the retailer app.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Checkout Coordinator Consent',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: coordinatorUid == null
                  ? Text(
                      'No Checkout Coordinator has been assigned yet. Consent is order-specific and will only be requested once a coordinator is assigned.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Status: ${currentConsent?.status.name.toUpperCase() ?? 'NOT GRANTED'}',
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Granting consent allows only this group’s Checkout Coordinator to view your items during checkout.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (currentConsent?.status == ConsentStatus.granted)
                          OutlinedButton.icon(
                            onPressed: () {
                              ref
                                  .read(consentControllerProvider.notifier)
                                  .withdrawConsent(
                                    groupId: groupId,
                                    ownerUid: currentUid,
                                    coordinatorUid: coordinatorUid,
                                  );
                            },
                            icon: const Icon(Icons.block),
                            label: const Text('Withdraw Consent'),
                          )
                        else
                          FilledButton.icon(
                            onPressed: () {
                              ref
                                  .read(consentControllerProvider.notifier)
                                  .grantConsent(
                                    groupId: groupId,
                                    ownerUid: currentUid,
                                    coordinatorUid: coordinatorUid,
                                  );
                            },
                            icon: const Icon(Icons.verified_user_outlined),
                            label: const Text('Grant Consent for This Order'),
                          ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
