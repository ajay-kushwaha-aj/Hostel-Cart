import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_controller.dart';
import '../../cost_splitting/domain/cost_splitting.dart';
import '../data/group_firestore_sync.dart';
import '../data/group_order_repository.dart';
import '../domain/group_order_models.dart';

final groupOrderRepositoryProvider = Provider<GroupOrderRepository>((ref) {
  return InMemoryGroupOrderRepository();
});

final groupFirestoreSyncProvider = Provider<GroupFirestoreSync>((ref) {
  return GroupFirestoreSync();
});

class GroupOrdersController extends Notifier<List<GroupOrder>> {
  @override
  List<GroupOrder> build() {
    // Whenever a user logs in, restore their saved groups from Firestore so
    // groups always stay visible across login sessions and Order History.
    ref.listen<String?>(authControllerProvider.select((s) => s.user?.uid), (
      prev,
      next,
    ) {
      if (next != null && next != prev) {
        unawaited(loadGroupsForUser(next));
      }
    });

    final currentUid = ref.read(authControllerProvider).user?.uid;
    if (currentUid != null) {
      unawaited(Future.microtask(() => loadGroupsForUser(currentUid)));
    }
    return ref.read(groupOrderRepositoryProvider).getGroups();
  }

  Future<void> loadGroupsForUser(String uid) async {
    final remote = await ref
        .read(groupFirestoreSyncProvider)
        .fetchGroupsForUser(uid);
    if (remote.isEmpty) return;

    final merged = <String, GroupOrder>{};
    for (final g in state) {
      merged[g.id] = g;
    }
    for (final g in remote) {
      merged.putIfAbsent(g.id, () => g);
    }
    final list = merged.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    ref.read(groupOrderRepositoryProvider).upsertGroups(remote);
    state = list;
  }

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
          organizerUpiId: organizerUpiId,
          participantLimit: participantLimit,
        );
    final merged = <String, GroupOrder>{
      for (final g in state) g.id: g,
      created.id: created,
    };
    state = merged.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    unawaited(ref.read(groupFirestoreSyncProvider).saveGroup(created));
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
    final merged = <String, GroupOrder>{
      for (final g in state) g.id: g,
      joined.id: joined,
    };
    state = merged.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    unawaited(ref.read(groupFirestoreSyncProvider).saveGroup(joined));
    return joined;
  }

  Future<GroupOrder> rotateInvite({
    required String groupId,
    required String actorUid,
  }) async {
    final updated = await ref
        .read(groupOrderRepositoryProvider)
        .revokeAndRotateInvite(groupId: groupId, actorUid: actorUid);
    state = state.map((g) => g.id == updated.id ? updated : g).toList();
    unawaited(ref.read(groupFirestoreSyncProvider).saveGroup(updated));
    return updated;
  }

  Future<void> deleteGroup({
    required String groupId,
    required String actorUid,
  }) async {
    await ref
        .read(groupOrderRepositoryProvider)
        .deleteGroup(groupId: groupId, actorUid: actorUid);
    state = state.where((g) => g.id != groupId).toList();
    unawaited(ref.read(groupFirestoreSyncProvider).deleteGroup(groupId));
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
    GroupOrder? changed;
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
      final next = group.copyWith(
        combinedSubtotalPaise: combinedSubtotalPaise,
        status: nextStatus,
        participants: updatedParticipants,
      );
      changed = next;
      return next;
    }).toList();
    if (changed != null) {
      unawaited(ref.read(groupFirestoreSyncProvider).saveGroup(changed!));
    }
  }

  /// Updates the calling participant's Private Cart Mode preference.
  void setParticipantPrivacy({
    required String groupId,
    required String uid,
    required bool hideProducts,
  }) {
    GroupOrder? changed;
    state = state.map((group) {
      if (group.id != groupId) return group;
      final updatedParticipants = group.participants.map((p) {
        if (p.uid != uid) return p;
        return p.copyWith(hideProductsFromParticipants: hideProducts);
      }).toList();
      final next = group.copyWith(participants: updatedParticipants);
      changed = next;
      return next;
    }).toList();
    if (changed != null) {
      unawaited(ref.read(groupFirestoreSyncProvider).saveGroup(changed!));
    }
  }

  void lockGroup({required String groupId, required String actorUid}) {
    GroupOrder? changed;
    state = state.map((group) {
      if (group.id != groupId) return group;
      final next = GroupLockService.lock(group: group, actorUid: actorUid);
      changed = next;
      return next;
    }).toList();
    if (changed != null) {
      unawaited(ref.read(groupFirestoreSyncProvider).saveGroup(changed!));
    }
  }

  void unlockGroup({required String groupId, required String actorUid}) {
    GroupOrder? changed;
    state = state.map((group) {
      if (group.id != groupId) return group;
      final next = GroupLockService.unlock(group: group, actorUid: actorUid);
      changed = next;
      return next;
    }).toList();
    if (changed != null) {
      unawaited(ref.read(groupFirestoreSyncProvider).saveGroup(changed!));
    }
  }

  void updateSplitMethod({
    required String groupId,
    required SplitMethod method,
    required int sharedChargesPaise,
  }) {
    GroupOrder? changed;
    state = state.map((group) {
      if (group.id != groupId) return group;
      final next = group.copyWith(
        splitMethod: method,
        sharedChargesPaise: sharedChargesPaise,
      );
      changed = next;
      return next;
    }).toList();
    if (changed != null) {
      unawaited(ref.read(groupFirestoreSyncProvider).saveGroup(changed!));
    }
  }

  /// Marks the group as Checked Out (completed) so it locks and moves into
  /// Order History inside My Orders with the final bill total.
  void markCheckedOut({
    required String groupId,
    required int sharedChargesPaise,
  }) {
    GroupOrder? changed;
    state = state.map((group) {
      if (group.id != groupId) return group;
      final next = group.copyWith(
        status: GroupStatus.completed,
        sharedChargesPaise: sharedChargesPaise,
      );
      changed = next;
      return next;
    }).toList();
    if (changed != null) {
      ref.read(groupOrderRepositoryProvider).upsertGroups([changed!]);
      unawaited(ref.read(groupFirestoreSyncProvider).saveGroup(changed!));
    }
  }
}

final groupOrdersProvider =
    NotifierProvider<GroupOrdersController, List<GroupOrder>>(
      GroupOrdersController.new,
    );
