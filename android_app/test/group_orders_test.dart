import 'package:flutter_test/flutter_test.dart';
import 'package:hostelcart/features/group_orders/data/group_order_repository.dart';
import 'package:hostelcart/features/group_orders/domain/group_order_models.dart';

void main() {
  group('GroupValidators', () {
    test('validates group title and target rupees', () {
      expect(GroupValidators.validateTitle(''), isNotNull);
      expect(GroupValidators.validateTitle('Hi'), isNotNull);
      expect(GroupValidators.validateTitle('Block A Cart'), isNull);

      expect(GroupValidators.validateTargetRupees('0'), isNotNull);
      expect(GroupValidators.validateTargetRupees('-50'), isNotNull);
      expect(GroupValidators.validateTargetRupees('199'), isNull);
    });
  });

  group('InMemoryGroupOrderRepository', () {
    late InMemoryGroupOrderRepository repo;

    setUp(() {
      repo = InMemoryGroupOrderRepository();
    });

    test(
      'creates group with hashed invite token and creator as member',
      () async {
        final group = await repo.createGroup(
          creatorUid: 'u1',
          creatorName: 'Ajay',
          title: 'Midnight Snacks',
          platform: RetailerPlatform.blinkit,
          targetAmountPaise: 19900,
          splitMethod: SplitMethod.proportional,
        );

        expect(group.activeInvite, isNotNull);
        expect(group.activeInvite!.tokenHash.length, 64); // SHA-256 hex
        expect(group.participants.length, 1);
        expect(group.participants.first.role, ParticipantRole.creator);
      },
    );

    test(
      'supports idempotent join and rejects revoked/invalid tokens',
      () async {
        final group = await repo.createGroup(
          creatorUid: 'u1',
          creatorName: 'Ajay',
          title: 'Block A Essentials',
          platform: RetailerPlatform.zepto,
          targetAmountPaise: 19900,
          splitMethod: SplitMethod.equal,
        );
        final oldToken = group.activeInvite!.token;

        // Join new participant
        final joined = await repo.joinByToken(
          rawToken: oldToken,
          uid: 'u2',
          displayName: 'Rohan',
        );
        expect(joined.participants.length, 2);

        // Duplicate join is idempotent
        final duplicate = await repo.joinByToken(
          rawToken: oldToken,
          uid: 'u2',
          displayName: 'Rohan',
        );
        expect(duplicate.participants.length, 2);

        // Non-creator cannot rotate invite
        expect(
          () => repo.revokeAndRotateInvite(groupId: group.id, actorUid: 'u2'),
          throwsStateError,
        );

        // Creator rotates invite -> old token revoked
        final rotated = await repo.revokeAndRotateInvite(
          groupId: group.id,
          actorUid: 'u1',
        );
        expect(rotated.activeInvite!.token, isNot(oldToken));
        expect(
          () => repo.joinByToken(
            rawToken: oldToken,
            uid: 'u3',
            displayName: 'Sneha',
          ),
          throwsStateError,
        );

        // New token works
        final joinedWithNew = await repo.joinByToken(
          rawToken: rotated.activeInvite!.token,
          uid: 'u3',
          displayName: 'Sneha',
        );
        expect(joinedWithNew.participants.length, 3);
      },
    );

    test('rejects expired invite tokens', () async {
      final group = await repo.createGroup(
        creatorUid: 'u1',
        creatorName: 'Ajay',
        title: 'Expired Group',
        platform: RetailerPlatform.instamart,
        targetAmountPaise: 19900,
        splitMethod: SplitMethod.proportional,
        expiryDuration: const Duration(seconds: -1),
      );

      expect(
        () => repo.joinByToken(
          rawToken: group.activeInvite!.token,
          uid: 'u2',
          displayName: 'Rohan',
        ),
        throwsStateError,
      );
    });

    test(
      'allows only creator to delete group and invalidates invite',
      () async {
        final group = await repo.createGroup(
          creatorUid: 'u1',
          creatorName: 'Ajay',
          title: 'Finished Order',
          platform: RetailerPlatform.zepto,
          targetAmountPaise: 19900,
          splitMethod: SplitMethod.proportional,
        );
        final token = group.activeInvite!.token;

        // Non-creator cannot delete
        expect(
          () => repo.deleteGroup(groupId: group.id, actorUid: 'u2'),
          throwsStateError,
        );
        expect(repo.getGroups().length, 1);

        // Creator deletes cleanly
        await repo.deleteGroup(groupId: group.id, actorUid: 'u1');
        expect(repo.getGroups(), isEmpty);
        expect(
          () => repo.joinByToken(
            rawToken: token,
            uid: 'u3',
            displayName: 'Sneha',
          ),
          throwsStateError,
        );
      },
    );

    test(
      'allows only creator to delete group and invalidates invite',
      () async {
        final group = await repo.createGroup(
          creatorUid: 'u1',
          creatorName: 'Ajay',
          title: 'Finished Order',
          platform: RetailerPlatform.zepto,
          targetAmountPaise: 19900,
          splitMethod: SplitMethod.proportional,
        );
        final token = group.activeInvite!.token;

        // Non-creator cannot delete
        expect(
          () => repo.deleteGroup(groupId: group.id, actorUid: 'u2'),
          throwsStateError,
        );
        expect(repo.getGroups().length, 1);

        // Creator deletes cleanly
        await repo.deleteGroup(groupId: group.id, actorUid: 'u1');
        expect(repo.getGroups(), isEmpty);
        expect(
          () => repo.joinByToken(
            rawToken: token,
            uid: 'u3',
            displayName: 'Sneha',
          ),
          throwsStateError,
        );
      },
    );
  });
}
