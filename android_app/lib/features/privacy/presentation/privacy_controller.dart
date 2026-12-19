import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_repository.dart';
import '../domain/privacy_models.dart';

class ConsentController extends Notifier<Map<String, CoordinatorConsent>> {
  @override
  Map<String, CoordinatorConsent> build() => const {};

  String _key(String groupId, String ownerUid, String coordinatorUid) =>
      '$groupId::${ownerUid}_$coordinatorUid';

  CoordinatorConsent? getConsent({
    required String groupId,
    required String ownerUid,
    required String coordinatorUid,
  }) {
    return state[_key(groupId, ownerUid, coordinatorUid)];
  }

  void requestConsent({
    required String groupId,
    required String ownerUid,
    required String coordinatorUid,
  }) {
    final k = _key(groupId, ownerUid, coordinatorUid);
    state = {
      ...state,
      k: CoordinatorConsent(
        groupId: groupId,
        ownerUid: ownerUid,
        coordinatorUid: coordinatorUid,
        policyVersion: LegalVersions.privacyVersion,
        status: ConsentStatus.pending,
        requestedAt: DateTime.now().toUtc(),
      ),
    };
  }

  void grantConsent({
    required String groupId,
    required String ownerUid,
    required String coordinatorUid,
  }) {
    final now = DateTime.now().toUtc();
    final k = _key(groupId, ownerUid, coordinatorUid);
    final existing = state[k];
    state = {
      ...state,
      k:
          (existing ??
                  CoordinatorConsent(
                    groupId: groupId,
                    ownerUid: ownerUid,
                    coordinatorUid: coordinatorUid,
                    policyVersion: LegalVersions.privacyVersion,
                    status: ConsentStatus.pending,
                    requestedAt: now,
                  ))
              .copyWith(status: ConsentStatus.granted, respondedAt: now),
    };
  }

  void withdrawConsent({
    required String groupId,
    required String ownerUid,
    required String coordinatorUid,
  }) {
    final k = _key(groupId, ownerUid, coordinatorUid);
    final existing = state[k];
    if (existing == null) return;
    state = {
      ...state,
      k: existing.copyWith(
        status: ConsentStatus.withdrawn,
        withdrawnAt: DateTime.now().toUtc(),
      ),
    };
  }
}

final consentControllerProvider =
    NotifierProvider<ConsentController, Map<String, CoordinatorConsent>>(
      ConsentController.new,
    );
