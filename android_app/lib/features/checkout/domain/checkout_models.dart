import '../../cart_items/domain/cart_item_models.dart';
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
    RetailerPlatform.bigbasket: 'https://www.bigbasket.com/',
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
    'www.bigbasket.com',
    'bigbasket.com',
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

/// Aggregated product entry inside the organizer's checkout manifest.
class CheckoutManifestItem {
  const CheckoutManifestItem({
    required this.key,
    required this.productName,
    required this.totalQuantity,
    required this.subtotalPaise,
    required this.contributorNames,
    this.notes = const [],
  });

  final String key;
  final String productName;
  final int totalQuantity;
  final int subtotalPaise;
  final List<String> contributorNames;
  final List<String> notes;
}

/// Complete list of approved group products and quantities prepared for
/// external checkout (official authorized integration when available, or
/// manual addition inside the retailer app).
class CheckoutManifest {
  const CheckoutManifest({
    required this.groupId,
    required this.platform,
    required this.items,
    required this.subtotalPaise,
    required this.targetAmountPaise,
    required this.hasOfficialIntegration,
    required this.preparedAt,
  });

  final String groupId;
  final RetailerPlatform platform;
  final List<CheckoutManifestItem> items;
  final int subtotalPaise;
  final int targetAmountPaise;
  final bool hasOfficialIntegration;
  final DateTime preparedAt;

  bool get isTargetReached => subtotalPaise >= targetAmountPaise;
  int get totalUnits =>
      items.fold<int>(0, (sum, item) => sum + item.totalQuantity);

  /// Plain-text manifest the organizer can copy alongside the retailer app.
  String toClipboardText() {
    final buffer = StringBuffer()
      ..writeln('${platform.displayName} Checkout List ($totalUnits items)');
    for (final item in items) {
      final who = item.contributorNames.join(', ');
      buffer.writeln('- ${item.productName} × ${item.totalQuantity} ($who)');
    }
    return buffer.toString().trimRight();
  }
}

/// Trusted checkout & final bill reconciliation rules.
abstract final class CheckoutService {
  /// Builds the full checkout manifest of all group products and quantities.
  /// Currently no official authorized third-party retailer cart-populate API
  /// is configured, so [hasOfficialIntegration] is always false.
  static CheckoutManifest buildManifest({
    required GroupOrder group,
    required List<CartItem> items,
  }) {
    final participantNames = <String, String>{
      for (final p in group.participants) p.uid: p.displayName,
    };

    final grouped = <String, List<CartItem>>{};
    for (final item in items) {
      final normalized = item.productName.trim().toLowerCase();
      grouped.putIfAbsent(normalized, () => []).add(item);
    }

    final manifestItems = grouped.entries.map((entry) {
      final groupItems = entry.value;
      final first = groupItems.first;
      final totalQty = groupItems.fold<int>(0, (sum, i) => sum + i.quantity);
      final subtotal = groupItems.fold<int>(
        0,
        (sum, i) => sum + i.subtotalPaise,
      );
      final contributors = <String>{
        for (final i in groupItems) participantNames[i.ownerUid] ?? 'Member',
      }.toList();
      final notes = <String>{
        for (final i in groupItems)
          if (i.note != null && i.note!.trim().isNotEmpty) i.note!.trim(),
      }.toList();

      return CheckoutManifestItem(
        key: entry.key,
        productName: first.productName.trim(),
        totalQuantity: totalQty,
        subtotalPaise: subtotal,
        contributorNames: contributors,
        notes: notes,
      );
    }).toList();

    final manifestSubtotal = manifestItems.fold<int>(
      0,
      (sum, i) => sum + i.subtotalPaise,
    );

    return CheckoutManifest(
      groupId: group.id,
      platform: group.platform,
      items: manifestItems,
      subtotalPaise: manifestSubtotal,
      targetAmountPaise: group.targetAmountPaise,
      hasOfficialIntegration: false,
      preparedAt: DateTime.now().toUtc(),
    );
  }

  static BillReconciliation reconcileFinalBill({
    required GroupOrder group,
    required String actorUid,
    required ChargeBreakdown actualCharges,
    required String orderReference,
    SplitMethod? splitMethodOverride,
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
      method: splitMethodOverride ?? group.splitMethod,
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
