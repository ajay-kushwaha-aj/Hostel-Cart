enum RetailerPlatform {
  zepto('zepto', 'Zepto', 19900),
  blinkit('blinkit', 'Blinkit', 19900),
  instamart('instamart', 'Swiggy Instamart', 19900),
  flipkartMinutes('flipkart_minutes', 'Flipkart Minutes', 19900),
  amazonNow('amazon_now', 'Amazon Now', 19900),
  other('other', 'Other', 19900);

  const RetailerPlatform(this.id, this.displayName, this.suggestedTargetPaise);

  final String id;
  final String displayName;
  final int suggestedTargetPaise;
}

enum SplitMethod {
  proportional('PROPORTIONAL', 'Proportional'),
  equal('EQUAL', 'Equal'),
  custom('CUSTOM', 'Custom');

  const SplitMethod(this.wireValue, this.label);

  final String wireValue;
  final String label;
}

enum GroupStatus {
  draft('DRAFT', 'Draft'),
  open('OPEN', 'Open'),
  targetReached('TARGET_REACHED', 'Target Reached'),
  locked('LOCKED', 'Locked'),
  awaitingConsents('AWAITING_CONSENTS', 'Awaiting Consents'),
  readyForCheckout('READY_FOR_CHECKOUT', 'Ready for Checkout'),
  checkoutInProgress('CHECKOUT_IN_PROGRESS', 'Checkout in Progress'),
  placed('PLACED', 'Placed'),
  reconciliationRequired('RECONCILIATION_REQUIRED', 'Final Bill Pending'),
  completed('COMPLETED', 'Completed'),
  cancelled('CANCELLED', 'Cancelled'),
  expired('EXPIRED', 'Expired'),
  failed('FAILED', 'Failed');

  const GroupStatus(this.wireValue, this.label);

  final String wireValue;
  final String label;

  bool get isEditable =>
      this == GroupStatus.open || this == GroupStatus.targetReached;
}

enum ParticipantRole { creator, coordinator, participant }

class GroupParticipant {
  const GroupParticipant({
    required this.uid,
    required this.displayName,
    required this.role,
    this.hideProductsFromParticipants = false,
    this.contributionAmountPaise = 0,
    this.isActive = true,
  });

  final String uid;
  final String displayName;
  final ParticipantRole role;
  final bool hideProductsFromParticipants;
  final int contributionAmountPaise;
  final bool isActive;

  GroupParticipant copyWith({
    ParticipantRole? role,
    bool? hideProductsFromParticipants,
    int? contributionAmountPaise,
    bool? isActive,
  }) {
    return GroupParticipant(
      uid: uid,
      displayName: displayName,
      role: role ?? this.role,
      hideProductsFromParticipants:
          hideProductsFromParticipants ?? this.hideProductsFromParticipants,
      contributionAmountPaise:
          contributionAmountPaise ?? this.contributionAmountPaise,
      isActive: isActive ?? this.isActive,
    );
  }
}

class GroupInvite {
  const GroupInvite({
    required this.token,
    required this.tokenHash,
    required this.groupId,
    required this.expiresAt,
    this.isRevoked = false,
  });

  final String token;
  final String tokenHash;
  final String groupId;
  final DateTime expiresAt;
  final bool isRevoked;

  bool isExpiredAt(DateTime now) => now.isAfter(expiresAt);
}

class GroupOrder {
  const GroupOrder({
    required this.id,
    required this.title,
    required this.creatorUid,
    required this.platform,
    required this.targetAmountPaise,
    this.combinedSubtotalPaise = 0,
    this.sharedChargesPaise = 0,
    this.status = GroupStatus.open,
    this.splitMethod = SplitMethod.proportional,
    this.areaLabel,
    this.checkoutCoordinatorUid,
    this.participantLimit = 15,
    this.participants = const [],
    this.activeInvite,
    required this.createdAt,
    required this.expiresAt,
  });

  final String id;
  final String title;
  final String creatorUid;
  final RetailerPlatform platform;
  final int targetAmountPaise;
  final int combinedSubtotalPaise;
  final int sharedChargesPaise;
  final GroupStatus status;
  final SplitMethod splitMethod;
  final String? areaLabel;
  final String? checkoutCoordinatorUid;
  final int participantLimit;
  final List<GroupParticipant> participants;
  final GroupInvite? activeInvite;
  final DateTime createdAt;
  final DateTime expiresAt;

  int get remainingPaise {
    final diff = targetAmountPaise - combinedSubtotalPaise;
    return diff > 0 ? diff : 0;
  }

  double get progressFraction {
    if (targetAmountPaise <= 0) return 0;
    final ratio = combinedSubtotalPaise / targetAmountPaise;
    if (ratio < 0) return 0;
    if (ratio > 1) return 1;
    return ratio;
  }

  bool get isTargetReached => combinedSubtotalPaise >= targetAmountPaise;

  GroupOrder copyWith({
    int? combinedSubtotalPaise,
    int? sharedChargesPaise,
    GroupStatus? status,
    SplitMethod? splitMethod,
    String? checkoutCoordinatorUid,
    List<GroupParticipant>? participants,
    GroupInvite? activeInvite,
    bool clearInvite = false,
  }) {
    return GroupOrder(
      id: id,
      title: title,
      creatorUid: creatorUid,
      platform: platform,
      targetAmountPaise: targetAmountPaise,
      combinedSubtotalPaise:
          combinedSubtotalPaise ?? this.combinedSubtotalPaise,
      sharedChargesPaise: sharedChargesPaise ?? this.sharedChargesPaise,
      status: status ?? this.status,
      splitMethod: splitMethod ?? this.splitMethod,
      areaLabel: areaLabel,
      checkoutCoordinatorUid:
          checkoutCoordinatorUid ?? this.checkoutCoordinatorUid,
      participantLimit: participantLimit,
      participants: participants ?? this.participants,
      activeInvite: clearInvite ? null : (activeInvite ?? this.activeInvite),
      createdAt: createdAt,
      expiresAt: expiresAt,
    );
  }
}
