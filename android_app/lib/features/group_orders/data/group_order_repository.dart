import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import '../domain/group_order_models.dart';

abstract final class GroupValidators {
  static String? validateTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Group title is required.';
    if (trimmed.length < 3) return 'Enter at least 3 characters.';
    if (trimmed.length > 60) return 'Title must be under 60 characters.';
    return null;
  }

  static String? validateTargetRupees(String? value) {
    final parsed = int.tryParse(value?.trim() ?? '');
    if (parsed == null || parsed <= 0) {
      return 'Enter a valid whole rupee target greater than ₹0.';
    }
    if (parsed > 50000) {
      return 'Target cannot exceed ₹50,000.';
    }
    return null;
  }

  static String? validateInviteCode(String? value) {
    final cleaned = (value ?? '').trim();
    if (cleaned.length < 6) return 'Enter a valid invite code or token.';
    return null;
  }

  /// Validates an optional UPI VPA (e.g. `name@upi`, `9876543210@ybl`).
  static String? validateUpiId(String? value) {
    final cleaned = (value ?? '').trim();
    if (cleaned.isEmpty) return null;
    final regex = RegExp(r'^[a-zA-Z0-9._-]{2,256}@[a-zA-Z]{2,64}$');
    if (!regex.hasMatch(cleaned)) {
      return 'Enter a valid UPI ID (e.g. name@upi or mobile@ybl).';
    }
    return null;
  }
}

abstract final class InviteTokenHelper {
  static final Random _secureRandom = Random.secure();
  static const String _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  /// Generates a high-entropy token for group invitations.
  static String generateToken({int length = 12}) {
    return List.generate(
      length,
      (_) => _alphabet[_secureRandom.nextInt(_alphabet.length)],
    ).join();
  }

  /// Stores only the SHA-256 hash of the invite token server-side.
  static String hashToken(String rawToken) {
    final bytes = utf8.encode(rawToken.trim().toUpperCase());
    return sha256.convert(bytes).toString();
  }
}

abstract class GroupOrderRepository {
  List<GroupOrder> getGroups();

  void upsertGroups(List<GroupOrder> groups);

  Future<GroupOrder> createGroup({
    required String creatorUid,
    required String creatorName,
    required String title,
    required RetailerPlatform platform,
    required int targetAmountPaise,
    required SplitMethod splitMethod,
    String? areaLabel,
    String? organizerUpiId,
    int participantLimit = 15,
    Duration expiryDuration = const Duration(hours: 2),
  });

  Future<GroupOrder> joinByToken({
    required String rawToken,
    required String uid,
    required String displayName,
  });

  Future<GroupOrder> revokeAndRotateInvite({
    required String groupId,
    required String actorUid,
  });

  Future<void> deleteGroup({required String groupId, required String actorUid});
}

/// Local in-memory repository for Phase 4 dev & automated tests.
/// Production writes will execute exclusively via trusted Cloud Functions.
class InMemoryGroupOrderRepository implements GroupOrderRepository {
  final List<GroupOrder> _groups = [];
  final Map<String, GroupInvite> _invitesByHash = {};

  @override
  List<GroupOrder> getGroups() => List.unmodifiable(_groups);

  @override
  void upsertGroups(List<GroupOrder> groups) {
    for (final group in groups) {
      final index = _groups.indexWhere((g) => g.id == group.id);
      if (index >= 0) {
        _groups[index] = group;
      } else {
        _groups.add(group);
      }
      final invite = group.activeInvite;
      if (invite != null) {
        _invitesByHash.putIfAbsent(invite.tokenHash, () => invite);
      }
    }
    _groups.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<GroupOrder> createGroup({
    required String creatorUid,
    required String creatorName,
    required String title,
    required RetailerPlatform platform,
    required int targetAmountPaise,
    required SplitMethod splitMethod,
    String? areaLabel,
    String? organizerUpiId,
    int participantLimit = 15,
    Duration expiryDuration = const Duration(hours: 2),
  }) async {
    if (targetAmountPaise <= 0) {
      throw ArgumentError('targetAmountPaise must be positive.');
    }
    if (participantLimit < 2 || participantLimit > 50) {
      throw ArgumentError('participantLimit must be between 2 and 50.');
    }

    final now = DateTime.now().toUtc();
    final uniqueSuffix = InviteTokenHelper.generateToken(length: 6)
        .toLowerCase();
    final groupId = 'grp_${now.microsecondsSinceEpoch}_$uniqueSuffix';
    final token = InviteTokenHelper.generateToken();
    final invite = GroupInvite(
      token: token,
      tokenHash: InviteTokenHelper.hashToken(token),
      groupId: groupId,
      expiresAt: now.add(expiryDuration),
    );
    _invitesByHash[invite.tokenHash] = invite;

    final group = GroupOrder(
      id: groupId,
      title: title.trim(),
      creatorUid: creatorUid,
      platform: platform,
      targetAmountPaise: targetAmountPaise,
      splitMethod: splitMethod,
      areaLabel: (areaLabel?.trim().isEmpty ?? true) ? null : areaLabel!.trim(),
      organizerUpiId: (organizerUpiId?.trim().isEmpty ?? true)
          ? null
          : organizerUpiId!.trim(),
      participantLimit: participantLimit,
      participants: [
        GroupParticipant(
          uid: creatorUid,
          displayName: creatorName,
          role: ParticipantRole.creator,
        ),
      ],
      activeInvite: invite,
      createdAt: now,
      expiresAt: now.add(expiryDuration),
    );
    _groups.insert(0, group);
    return group;
  }

  @override
  Future<GroupOrder> joinByToken({
    required String rawToken,
    required String uid,
    required String displayName,
  }) async {
    final hash = InviteTokenHelper.hashToken(rawToken);
    final invite = _invitesByHash[hash];
    if (invite == null) {
      throw StateError('Invite code not found.');
    }
    if (invite.isRevoked) {
      throw StateError('This invite link has been revoked.');
    }
    if (invite.isExpiredAt(DateTime.now().toUtc())) {
      throw StateError('This invite link has expired.');
    }

    final index = _groups.indexWhere((g) => g.id == invite.groupId);
    if (index < 0) {
      throw StateError('Group not found.');
    }

    final group = _groups[index];
    if (!group.status.isEditable) {
      throw StateError('This group is no longer accepting new members.');
    }

    // Idempotent duplicate join
    if (group.participants.any((p) => p.uid == uid && p.isActive)) {
      return group;
    }

    if (group.participants.where((p) => p.isActive).length >=
        group.participantLimit) {
      throw StateError('This group has reached its participant limit.');
    }

    final updated = group.copyWith(
      participants: [
        ...group.participants,
        GroupParticipant(
          uid: uid,
          displayName: displayName,
          role: ParticipantRole.participant,
        ),
      ],
    );
    _groups[index] = updated;
    return updated;
  }

  @override
  Future<GroupOrder> revokeAndRotateInvite({
    required String groupId,
    required String actorUid,
  }) async {
    final index = _groups.indexWhere((g) => g.id == groupId);
    if (index < 0) throw StateError('Group not found.');

    final group = _groups[index];
    if (group.creatorUid != actorUid) {
      throw StateError('Only the group creator can rotate invite links.');
    }

    final previous = group.activeInvite;
    if (previous != null) {
      _invitesByHash[previous.tokenHash] = GroupInvite(
        token: previous.token,
        tokenHash: previous.tokenHash,
        groupId: previous.groupId,
        expiresAt: previous.expiresAt,
        isRevoked: true,
      );
    }

    final newToken = InviteTokenHelper.generateToken();
    final newInvite = GroupInvite(
      token: newToken,
      tokenHash: InviteTokenHelper.hashToken(newToken),
      groupId: groupId,
      expiresAt: group.expiresAt,
    );
    _invitesByHash[newInvite.tokenHash] = newInvite;

    final updated = group.copyWith(activeInvite: newInvite);
    _groups[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteGroup({
    required String groupId,
    required String actorUid,
  }) async {
    final index = _groups.indexWhere((g) => g.id == groupId);
    if (index < 0) return;

    final group = _groups[index];
    if (group.creatorUid != actorUid) {
      throw StateError('Only the group creator can delete this group.');
    }

    _groups.removeAt(index);
    _invitesByHash.removeWhere((_, invite) => invite.groupId == groupId);
  }
}
