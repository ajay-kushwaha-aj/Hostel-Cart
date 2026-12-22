import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../domain/group_order_models.dart';

/// Persists and restores public-safe `GroupOrder` metadata in Cloud Firestore
/// so created and joined groups stay visible across restarts, logins, and
/// Order History. Never stores private cart item names, URLs, or notes.
///
/// Gracefully no-ops when Firebase is uninitialized (e.g. unit tests) or
/// temporarily offline so UI flows never crash or hang.
class GroupFirestoreSync {
  static const _collection = 'groupOrders';
  static const _timeout = Duration(seconds: 5);

  bool get _isAvailable {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<void> saveGroup(GroupOrder group) async {
    if (!_isAvailable || group.id.isEmpty) return;
    try {
      await FirebaseFirestore.instance
          .collection(_collection)
          .doc(group.id)
          .set(group.toMap(), SetOptions(merge: true))
          .timeout(_timeout);
    } on TimeoutException {
      // Queued locally by Firestore persistence when offline.
    } on FirebaseException {
      // Best-effort sync; keep local state responsive.
    } catch (_) {
      // Ignore unexpected platform errors in non-Firebase test runs.
    }
  }

  Future<void> deleteGroup(String groupId) async {
    if (!_isAvailable || groupId.isEmpty) return;
    try {
      await FirebaseFirestore.instance
          .collection(_collection)
          .doc(groupId)
          .delete()
          .timeout(_timeout);
    } on TimeoutException {
      // Queued locally when offline.
    } on FirebaseException {
      // Best-effort delete; keep local UI responsive.
    } catch (_) {
      // Ignore unexpected platform errors in non-Firebase test runs.
    }
  }

  Future<List<GroupOrder>> fetchGroupsForUser(String uid) async {
    if (!_isAvailable || uid.isEmpty) return const [];
    try {
      final snap = await FirebaseFirestore.instance
          .collection(_collection)
          .where('participantUids', arrayContains: uid)
          .get(const GetOptions(source: Source.serverAndCache))
          .timeout(_timeout);

      final loaded = snap.docs
          .map((doc) => GroupOrder.fromMap({...doc.data(), 'id': doc.id}))
          .where((g) => g.id.isNotEmpty)
          .toList();
      loaded.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return loaded;
    } on TimeoutException {
      return const [];
    } on FirebaseException {
      return const [];
    } catch (_) {
      return const [];
    }
  }
}
