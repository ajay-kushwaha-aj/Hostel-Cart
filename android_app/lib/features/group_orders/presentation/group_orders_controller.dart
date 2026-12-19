import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../cost_splitting/domain/cost_splitting.dart';
import '../data/group_order_repository.dart';
import '../domain/group_order_models.dart';

final groupOrderRepositoryProvider = Provider<GroupOrderRepository>((ref) {
  return InMemoryGroupOrderRepository();
});

class GroupOrdersController extends Notifier<List<GroupOrder>> {
  @override
  List<GroupOrder> build() {
    return ref.read(groupOrderRepositoryProvider).getGroups();
  }

  Future<GroupOrder> createGroup({
    required String creatorUid,
    required String creatorName,
    required String title,
    required RetailerPlatform platform,
    required int targetAmountPaise,
    required SplitMethod splitMethod,
    String? areaLabel,
    int participantLimit = 15,
  }) async {
    final created = await ref
        .read(groupOrderRepositoryProvider)
        .createGroup(
          creatorUid: creatorUid,
          creatorName: creatorName,
          title: title,
          platform: platform,
          targetAmountPaise: targetAmountPaise,
          splitMethod: splitMethod,
          areaLabel: areaLabel,
          participantLimit: participantLimit,
        );
    state = ref.read(groupOrderRepositoryProvider).getGroups();
    return created;
  }

  Future<GroupOrder> joinByToken({
    required String rawToken,
    required String uid,
    required String displayName,
  }) async {
    final joined = await ref
        .read(groupOrderRepositoryProvider)
        .joinByToken(rawToken: rawToken, uid: uid, displayName: displayName);
    state = ref.read(groupOrderRepositoryProvider).getGroups();
    return joined;
  }

  Future<GroupOrder> rotateInvite({
    required String groupId,
    required String actorUid,
  }) async {
    final updated = await ref
        .read(groupOrderRepositoryProvider)
        .revokeAndRotateInvite(groupId: groupId, actorUid: actorUid);
    state = ref.read(groupOrderRepositoryProvider).getGroups();
    return updated;
  }

  GroupOrder? findById(String groupId) {
    for (final group in state) {
      if (group.id == groupId) return group;
    }
    return null;
  }

  /// Applies server-derived group subtotal, per-participant public totals,
  /// and OPEN <-> TARGET_REACHED transition while editable.
  void syncTotals({
    required String groupId,
    required int combinedSubtotalPaise,
    required Map<String, int> subtotalByOwnerPaise,
  }) {
    state = state.map((group) {
      if (group.id != groupId) return group;
      final nextStatus = group.status.isEditable
          ? (combinedSubtotalPaise >= group.targetAmountPaise
                ? GroupStatus.targetReached
                : GroupStatus.open)
          : group.status;
      final updatedParticipants = group.participants.map((p) {
        return p.copyWith(
          contributionAmountPaise: subtotalByOwnerPaise[p.uid] ?? 0,
        );
      }).toList();
      return group.copyWith(
        combinedSubtotalPaise: combinedSubtotalPaise,
        status: nextStatus,
        participants: updatedParticipants,
      );
    }).toList();
  }

  /// Updates the calling participant's Private Cart Mode preference.
  void setParticipantPrivacy({
    required String groupId,
    required String uid,
    required bool hideProducts,
  }) {
    state = state.map((group) {
      if (group.id != groupId) return group;
      final updatedParticipants = group.participants.map((p) {
        if (p.uid != uid) return p;
        return p.copyWith(hideProductsFromParticipants: hideProducts);
      }).toList();
      return group.copyWith(participants: updatedParticipants);
    }).toList();
  }

  void lockGroup({required String groupId, required String actorUid}) {
    state = state.map((group) {
      if (group.id != groupId) return group;
      return GroupLockService.lock(group: group, actorUid: actorUid);
    }).toList();
  }

  void unlockGroup({required String groupId, required String actorUid}) {
    state = state.map((group) {
      if (group.id != groupId) return group;
      return GroupLockService.unlock(group: group, actorUid: actorUid);
    }).toList();
  }

  void updateSplitMethod({
    required String groupId,
    required SplitMethod method,
    required int sharedChargesPaise,
  }) {
    state = state.map((group) {
      if (group.id != groupId) return group;
      return group.copyWith(
        splitMethod: method,
        sharedChargesPaise: sharedChargesPaise,
      );
    }).toList();
  }
}

final groupOrdersProvider =
    NotifierProvider<GroupOrdersController, List<GroupOrder>>(
      GroupOrdersController.new,
    );
