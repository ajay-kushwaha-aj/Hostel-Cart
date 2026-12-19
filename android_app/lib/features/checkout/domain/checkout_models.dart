import '../../cost_splitting/domain/cost_splitting.dart';
import '../../group_orders/domain/group_order_models.dart';

enum ExternalPaymentStatus {
  pending('PENDING', 'Pending'),
  paidReported('PAID_REPORTED', 'Paid (Self-Reported)'),
  acknowledged('ACKNOWLEDGED', 'Acknowledged'),
  disputed('DISPUTED', 'Disputed'),
  waived('WAIVED', 'Waived');

  const ExternalPaymentStatus(this.wireValue, this.label);

  final String wireValue;
  final String label;
}

class PaymentCoordinationRecord {
  const PaymentCoordinationRecord({
    required this.uid,
    required this.amountDuePaise,
    this.status = ExternalPaymentStatus.pending,
    this.referenceNote,
    this.updatedAt,
  });

  final String uid;
  final int amountDuePaise;
  final ExternalPaymentStatus status;
  final String? referenceNote;
  final DateTime? updatedAt;

  PaymentCoordinationRecord copyWith({
    ExternalPaymentStatus? status,
    String? referenceNote,
    DateTime? updatedAt,
  }) {
    return PaymentCoordinationRecord(
      uid: uid,
      amountDuePaise: amountDuePaise,
      status: status ?? this.status,
      referenceNote: referenceNote ?? this.referenceNote,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class BillReconciliation {
  const BillReconciliation({
    required this.groupId,
    required this.originalSubtotalPaise,
    required this.actualCharges,
    required this.finalPayablePaise,
    required this.shares,
    required this.orderReference,
    required this.recordedByUid,
    required this.recordedAt,
  });

  final String groupId;
  final int originalSubtotalPaise;
  final ChargeBreakdown actualCharges;
  final int finalPayablePaise;
  final List<ParticipantShareResult> shares;
  final String orderReference;
  final String recordedByUid;
  final DateTime recordedAt;
}

/// Official retailer entry points — manual handoff only.
/// Never claims automatic combined cart transfer.
abstract final class RetailerHandoffUrls {
  static const Map<RetailerPlatform, String> _knownUrls = {
    RetailerPlatform.zepto: 'https://www.zeptonow.com/',
    RetailerPlatform.blinkit: 'https://blinkit.com/',
    RetailerPlatform.instamart: 'https://www.swiggy.com/instamart',
    RetailerPlatform.flipkartMinutes: 'https://www.flipkart.com/',
    RetailerPlatform.amazonNow: 'https://www.amazon.in/',
  };

  static const Set<String> _allowedHosts = {
    'www.zeptonow.com',
    'zeptonow.com',
    'blinkit.com',
    'www.blinkit.com',
    'www.swiggy.com',
    'swiggy.com',
    'www.flipkart.com',
    'flipkart.com',
    'www.amazon.in',
    'amazon.in',
  };

  static String? safeLaunchUrlFor(RetailerPlatform platform) =>
      _knownUrls[platform];

  static bool isValidRetailerUrl(String rawUrl) {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return false;
    }
    return _allowedHosts.contains(uri.host.toLowerCase());
  }
}

/// Trusted checkout & final bill reconciliation rules.
abstract final class CheckoutService {
  static BillReconciliation reconcileFinalBill({
    required GroupOrder group,
    required String actorUid,
    required ChargeBreakdown actualCharges,
    required String orderReference,
    Map<String, int>? customSharedChargesPaise,
  }) {
    final authorized =
        actorUid == group.creatorUid ||
        (group.checkoutCoordinatorUid != null &&
            actorUid == group.checkoutCoordinatorUid);
    if (!authorized) {
      throw StateError(
        'Only the Checkout Coordinator or creator can reconcile the final bill.',
      );
    }

    final cleanRef = orderReference.trim();
    if (cleanRef.isEmpty) {
      throw ArgumentError('A non-sensitive order reference is required.');
    }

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

    final shares = CostSplitter.allocate(
      participants: inputs,
      method: group.splitMethod,
      sharedChargesPaise: actualCharges.netSharedPaise,
      customSharedChargesPaise: customSharedChargesPaise,
      remainderRecipientUid: group.creatorUid,
    );

    final finalPayable = shares.fold<int>(0, (sum, s) => sum + s.totalDuePaise);

    return BillReconciliation(
      groupId: group.id,
      originalSubtotalPaise: group.combinedSubtotalPaise,
      actualCharges: actualCharges,
      finalPayablePaise: finalPayable,
      shares: shares,
      orderReference: cleanRef,
      recordedByUid: actorUid,
      recordedAt: DateTime.now().toUtc(),
    );
  }
}
