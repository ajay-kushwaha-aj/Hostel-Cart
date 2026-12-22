import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../cost_splitting/domain/cost_splitting.dart';
import '../../group_orders/domain/group_order_models.dart';
import '../domain/checkout_models.dart';

class CheckoutState {
  const CheckoutState({
    this.reconciliationsByGroup = const {},
    this.paymentsByGroup = const {},
    this.confirmedOrderRefsByGroup = const {},
  });

  final Map<String, BillReconciliation> reconciliationsByGroup;
  final Map<String, Map<String, PaymentCoordinationRecord>> paymentsByGroup;
  final Map<String, String> confirmedOrderRefsByGroup;

  CheckoutState copyWith({
    Map<String, BillReconciliation>? reconciliationsByGroup,
    Map<String, Map<String, PaymentCoordinationRecord>>? paymentsByGroup,
    Map<String, String>? confirmedOrderRefsByGroup,
  }) {
    return CheckoutState(
      reconciliationsByGroup:
          reconciliationsByGroup ?? this.reconciliationsByGroup,
      paymentsByGroup: paymentsByGroup ?? this.paymentsByGroup,
      confirmedOrderRefsByGroup:
          confirmedOrderRefsByGroup ?? this.confirmedOrderRefsByGroup,
    );
  }
}

class CheckoutController extends Notifier<CheckoutState> {
  @override
  CheckoutState build() => const CheckoutState();

  /// Idempotent external order confirmation: duplicate calls with the same
  /// reference return the existing reconciliation without creating duplicates.
  BillReconciliation confirmAndReconcile({
    required GroupOrder group,
    required String actorUid,
    required ChargeBreakdown actualCharges,
    required String orderReference,
    SplitMethod? splitMethodOverride,
  }) {
    final existing = state.reconciliationsByGroup[group.id];
    final cleanRef = orderReference.trim();
    if (existing != null && existing.orderReference == cleanRef) {
      return existing;
    }

    final reconciliation = CheckoutService.reconcileFinalBill(
      group: group,
      actorUid: actorUid,
      actualCharges: actualCharges,
      orderReference: cleanRef,
      splitMethodOverride: splitMethodOverride,
    );

    final paymentMap = <String, PaymentCoordinationRecord>{
      for (final s in reconciliation.shares)
        s.uid: PaymentCoordinationRecord(
          uid: s.uid,
          amountDuePaise: s.totalDuePaise,
          status: ExternalPaymentStatus.pending,
        ),
    };

    state = state.copyWith(
      reconciliationsByGroup: {
        ...state.reconciliationsByGroup,
        group.id: reconciliation,
      },
      paymentsByGroup: {...state.paymentsByGroup, group.id: paymentMap},
      confirmedOrderRefsByGroup: {
        ...state.confirmedOrderRefsByGroup,
        group.id: cleanRef,
      },
    );
    return reconciliation;
  }

  /// Participant self-reports payment made externally (e.g. UPI outside app).
  void reportOwnPayment({
    required String groupId,
    required String uid,
    String? referenceNote,
  }) {
    final groupPayments = Map<String, PaymentCoordinationRecord>.from(
      state.paymentsByGroup[groupId] ?? const {},
    );
    final existing = groupPayments[uid];
    if (existing == null) {
      throw StateError('No reconciled payment record found for participant.');
    }

    groupPayments[uid] = existing.copyWith(
      status: ExternalPaymentStatus.paidReported,
      referenceNote: referenceNote?.trim(),
      updatedAt: DateTime.now().toUtc(),
    );

    state = state.copyWith(
      paymentsByGroup: {...state.paymentsByGroup, groupId: groupPayments},
    );
  }

  /// Coordinator acknowledges receipt (self-reported / manual confirmation only).
  void acknowledgePayment({
    required String groupId,
    required String targetUid,
    required String coordinatorUid,
    required GroupOrder group,
  }) {
    final authorized =
        coordinatorUid == group.creatorUid ||
        coordinatorUid == group.checkoutCoordinatorUid;
    if (!authorized) {
      throw StateError(
        'Only the Checkout Coordinator or creator can acknowledge payments.',
      );
    }

    final groupPayments = Map<String, PaymentCoordinationRecord>.from(
      state.paymentsByGroup[groupId] ?? const {},
    );
    final existing = groupPayments[targetUid];
    if (existing == null) return;

    groupPayments[targetUid] = existing.copyWith(
      status: ExternalPaymentStatus.acknowledged,
      updatedAt: DateTime.now().toUtc(),
    );

    state = state.copyWith(
      paymentsByGroup: {...state.paymentsByGroup, groupId: groupPayments},
    );
  }

  /// Clears a saved final bill so the organizer can edit and re-save it.
  void unsaveFinalBill(String groupId) {
    final nextRecs = Map<String, BillReconciliation>.from(
      state.reconciliationsByGroup,
    )..remove(groupId);
    final nextPayments =
        Map<String, Map<String, PaymentCoordinationRecord>>.from(
          state.paymentsByGroup,
        )..remove(groupId);
    final nextRefs = Map<String, String>.from(state.confirmedOrderRefsByGroup)
      ..remove(groupId);
    state = state.copyWith(
      reconciliationsByGroup: nextRecs,
      paymentsByGroup: nextPayments,
      confirmedOrderRefsByGroup: nextRefs,
    );
  }
}

final checkoutControllerProvider =
    NotifierProvider<CheckoutController, CheckoutState>(CheckoutController.new);
