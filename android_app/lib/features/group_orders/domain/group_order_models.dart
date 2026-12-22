enum RetailerPlatform {
  zepto('zepto', 'Zepto', 19900),
  blinkit('blinkit', 'Blinkit', 19900),
  instamart('instamart', 'Swiggy Instamart', 19900),
  bigbasket('bigbasket', 'BigBasket', 19900),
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

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'displayName': displayName,
    'role': role.name,
    'hideProductsFromParticipants': hideProductsFromParticipants,
    'contributionAmountPaise': contributionAmountPaise,
    'isActive': isActive,
  };

  factory GroupParticipant.fromMap(Map<String, dynamic> map) {
    final roleName = map['role'] as String? ?? 'participant';
    final role = ParticipantRole.values.firstWhere(
      (r) => r.name == roleName,
      orElse: () => ParticipantRole.participant,
    );
    return GroupParticipant(
      uid: map['uid'] as String? ?? '',
      displayName: map['displayName'] as String? ?? 'Member',
      role: role,
      hideProductsFromParticipants:
          map['hideProductsFromParticipants'] as bool? ?? false,
      contributionAmountPaise:
          (map['contributionAmountPaise'] as num?)?.toInt() ?? 0,
      isActive: map['isActive'] as bool? ?? true,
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

  Map<String, dynamic> toMap() => {
    'token': token,
    'tokenHash': tokenHash,
    'groupId': groupId,
    'expiresAt': expiresAt.toUtc().toIso8601String(),
    'isRevoked': isRevoked,
  };

  factory GroupInvite.fromMap(Map<String, dynamic> map) {
    return GroupInvite(
      token: map['token'] as String? ?? '',
      tokenHash: map['tokenHash'] as String? ?? '',
      groupId: map['groupId'] as String? ?? '',
      expiresAt:
          DateTime.tryParse(map['expiresAt'] as String? ?? '')?.toUtc() ??
          DateTime.now().toUtc().add(const Duration(hours: 24)),
      isRevoked: map['isRevoked'] as bool? ?? false,
    );
  }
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
    this.organizerUpiId,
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
  final String? organizerUpiId;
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
      organizerUpiId: organizerUpiId,
      checkoutCoordinatorUid:
          checkoutCoordinatorUid ?? this.checkoutCoordinatorUid,
      participantLimit: participantLimit,
      participants: participants ?? this.participants,
      activeInvite: clearInvite ? null : (activeInvite ?? this.activeInvite),
      createdAt: createdAt,
      expiresAt: expiresAt,
    );
  }

  /// Public-safe Firestore document representation (zero private cart items).
  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'creatorUid': creatorUid,
    'platform': platform.id,
    'targetAmountPaise': targetAmountPaise,
    'combinedSubtotalPaise': combinedSubtotalPaise,
    'sharedChargesPaise': sharedChargesPaise,
    'status': status.wireValue,
    'splitMethod': splitMethod.wireValue,
    'areaLabel': areaLabel,
    'organizerUpiId': organizerUpiId,
    'checkoutCoordinatorUid': checkoutCoordinatorUid,
    'participantLimit': participantLimit,
    'participants': participants.map((p) => p.toMap()).toList(),
    'participantUids': participants.map((p) => p.uid).toSet().toList(),
    'activeInvite': activeInvite?.toMap(),
    'createdAt': createdAt.toUtc().toIso8601String(),
    'expiresAt': expiresAt.toUtc().toIso8601String(),
  };

  factory GroupOrder.fromMap(Map<String, dynamic> map) {
    final platformId = map['platform'] as String? ?? 'other';
    final platform = RetailerPlatform.values.firstWhere(
      (p) => p.id == platformId,
      orElse: () => RetailerPlatform.other,
    );
    final statusWire = map['status'] as String? ?? 'OPEN';
    final status = GroupStatus.values.firstWhere(
      (s) => s.wireValue == statusWire,
      orElse: () => GroupStatus.open,
    );
    final splitWire = map['splitMethod'] as String? ?? 'PROPORTIONAL';
    final splitMethod = SplitMethod.values.firstWhere(
      (m) => m.wireValue == splitWire,
      orElse: () => SplitMethod.proportional,
    );
    final rawParticipants = map['participants'] as List<dynamic>? ?? const [];
    final participants = rawParticipants
        .whereType<Map<dynamic, dynamic>>()
        .map((p) => GroupParticipant.fromMap(Map<String, dynamic>.from(p)))
        .toList();
    final rawInvite = map['activeInvite'];
    final invite = rawInvite is Map<dynamic, dynamic>
        ? GroupInvite.fromMap(Map<String, dynamic>.from(rawInvite))
        : null;

    return GroupOrder(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? 'Group Order',
      creatorUid: map['creatorUid'] as String? ?? '',
      platform: platform,
      targetAmountPaise: (map['targetAmountPaise'] as num?)?.toInt() ?? 19900,
      combinedSubtotalPaise:
          (map['combinedSubtotalPaise'] as num?)?.toInt() ?? 0,
      sharedChargesPaise: (map['sharedChargesPaise'] as num?)?.toInt() ?? 0,
      status: status,
      splitMethod: splitMethod,
      areaLabel: map['areaLabel'] as String?,
      organizerUpiId: map['organizerUpiId'] as String?,
      checkoutCoordinatorUid: map['checkoutCoordinatorUid'] as String?,
      participantLimit: (map['participantLimit'] as num?)?.toInt() ?? 15,
      participants: participants,
      activeInvite: invite,
      createdAt:
          DateTime.tryParse(map['createdAt'] as String? ?? '')?.toUtc() ??
          DateTime.now().toUtc(),
      expiresAt:
          DateTime.tryParse(map['expiresAt'] as String? ?? '')?.toUtc() ??
          DateTime.now().toUtc().add(const Duration(hours: 24)),
    );
  }
}
