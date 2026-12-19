import '../../cart_items/domain/cart_item_models.dart';
import '../../group_orders/domain/group_order_models.dart';

enum ConsentStatus { pending, granted, declined, withdrawn }

class CoordinatorConsent {
  const CoordinatorConsent({
    required this.groupId,
    required this.ownerUid,
    required this.coordinatorUid,
    this.scope = 'CHECKOUT_ITEM_DETAILS',
    required this.policyVersion,
    required this.status,
    required this.requestedAt,
    this.respondedAt,
    this.withdrawnAt,
  });

  final String groupId;
  final String ownerUid;
  final String coordinatorUid;
  final String scope;
  final String policyVersion;
  final ConsentStatus status;
  final DateTime requestedAt;
  final DateTime? respondedAt;
  final DateTime? withdrawnAt;

  /// Deterministic document ID matching firebase/firestore.rules:
  /// `{ownerUid}_{coordinatorUid}`.
  String get id => '${ownerUid}_$coordinatorUid';

  CoordinatorConsent copyWith({
    ConsentStatus? status,
    DateTime? respondedAt,
    DateTime? withdrawnAt,
  }) {
    return CoordinatorConsent(
      groupId: groupId,
      ownerUid: ownerUid,
      coordinatorUid: coordinatorUid,
      scope: scope,
      policyVersion: policyVersion,
      status: status ?? this.status,
      requestedAt: requestedAt,
      respondedAt: respondedAt ?? this.respondedAt,
      withdrawnAt: withdrawnAt ?? this.withdrawnAt,
    );
  }
}

/// Authoritative client-side mirror of firebase/firestore.rules Private Cart Mode.
/// Security is ALWAYS enforced server-side in Firestore Rules & Cloud Functions;
/// this service prevents accidental UI leakage and powers negative unit tests.
abstract final class PrivacyAccessService {
  static const Set<GroupStatus> checkoutReadStates = {
    GroupStatus.awaitingConsents,
    GroupStatus.readyForCheckout,
    GroupStatus.checkoutInProgress,
    GroupStatus.placed,
    GroupStatus.reconciliationRequired,
  };

  static bool canReadItems({
    required String viewerUid,
    required String ownerUid,
    required GroupOrder group,
    required bool ownerHidesProducts,
    CoordinatorConsent? consent,
    bool isSupportOrRoutineAdmin = false,
  }) {
    // Support agents and routine admins have NO blanket private item access.
    if (isSupportOrRoutineAdmin) {
      return false;
    }

    // Owner always sees their own items.
    if (viewerUid == ownerUid) {
      return true;
    }

    // Non-members can never read anything.
    final isMember = group.participants.any(
      (p) => p.uid == viewerUid && p.isActive,
    );
    if (!isMember) {
      return false;
    }

    // When Private Cart Mode is OFF, active group members can view items.
    if (!ownerHidesProducts) {
      return true;
    }

    // Private Cart Mode is ON: creator does NOT get an automatic bypass.
    // Only the assigned checkout coordinator in an allowed checkout state
    // with an explicit, order-specific GRANTED consent may view item details.
    if (group.checkoutCoordinatorUid != viewerUid) {
      return false;
    }
    if (!checkoutReadStates.contains(group.status)) {
      return false;
    }
    if (consent == null) {
      return false;
    }

    return consent.groupId == group.id &&
        consent.ownerUid == ownerUid &&
        consent.coordinatorUid == viewerUid &&
        consent.status == ConsentStatus.granted;
  }

  /// Filters an item list strictly according to Private Cart Mode rules.
  static List<CartItem> filterVisibleItems({
    required List<CartItem> items,
    required String viewerUid,
    required GroupOrder group,
    required Map<String, CoordinatorConsent> consentsById,
    bool isSupportOrRoutineAdmin = false,
  }) {
    return items.where((item) {
      final ownerParticipant = group.participants
          .where((p) => p.uid == item.ownerUid)
          .firstOrNull;
      final hidesProducts =
          ownerParticipant?.hideProductsFromParticipants ?? true;
      final consentId = '${item.ownerUid}_$viewerUid';
      return canReadItems(
        viewerUid: viewerUid,
        ownerUid: item.ownerUid,
        group: group,
        ownerHidesProducts: hidesProducts,
        consent: consentsById[consentId],
        isSupportOrRoutineAdmin: isSupportOrRoutineAdmin,
      );
    }).toList();
  }
}

/// Guarantees notifications, public events, and analytics NEVER leak
/// private product names, quantities, item counts, URLs, or notes.
abstract final class PrivacySafeMessages {
  static String contributionUpdated() =>
      'A participant updated their contribution.';

  static String privacyPreferenceChanged() =>
      'A participant updated their privacy preference.';

  static String consentRequested() =>
      'The Checkout Coordinator requested access to your item list for checkout.';

  static String consentUpdated({required bool granted}) => granted
      ? 'A participant granted checkout disclosure consent.'
      : 'A participant withdrew checkout disclosure consent.';

  /// Strips forbidden private keys from analytics/event payloads.
  static Map<String, Object> sanitizeAnalyticsParams(Map<String, Object> raw) {
    const forbiddenKeys = {
      'productName',
      'productUrl',
      'note',
      'itemCount',
      'quantity',
      'unitPricePaise',
      'email',
      'phone',
    };
    return Map.fromEntries(
      raw.entries.where((entry) => !forbiddenKeys.contains(entry.key)),
    );
  }
}
