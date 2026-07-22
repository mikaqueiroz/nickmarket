import 'dart:math';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nickmarket/core/error/failure.dart';
import 'package:nickmarket/features/household/data/repositories/household_repository_impl.dart';

void main() {
  group('HouseholdRepositoryImpl', () {
    late FakeFirebaseFirestore firestore;
    late HouseholdRepositoryImpl repository;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      // Random determinístico só para os testes não dependerem de aleatoriedade real.
      repository = HouseholdRepositoryImpl(firestore, random: Random(42));
    });

    test('createHousehold grava o dono como único membro e gera um código de convite', () async {
      final result = await repository.createHousehold(
        name: 'Casa Almeida',
        ownerUid: 'nick-uid',
        ownerDisplayName: 'Nick',
      );

      expect(result.isOk, isTrue);
      final household = result.when(ok: (h) => h, err: (_) => throw StateError('esperava Ok'));
      expect(household.memberIds, ['nick-uid']);
      expect(household.members.single.role, 'admin');
      expect(household.inviteCode, hasLength(6));

      final inviteDoc = await firestore.collection('invites').doc(household.inviteCode).get();
      expect(inviteDoc.data()!['householdId'], household.id);
    });

    test('joinViaInviteCode adiciona um novo membro ao household existente', () async {
      final created = await repository.createHousehold(
        name: 'Casa Almeida',
        ownerUid: 'nick-uid',
        ownerDisplayName: 'Nick',
      );
      final household = created.when(ok: (h) => h, err: (_) => throw StateError('esperava Ok'));

      final joined = await repository.joinViaInviteCode(
        household.inviteCode,
        uid: 'marina-uid',
        displayName: 'Marina',
      );

      expect(joined.isOk, isTrue);
      final updated = joined.when(ok: (h) => h, err: (_) => throw StateError('esperava Ok'));
      expect(updated.memberIds, containsAll(['nick-uid', 'marina-uid']));
      expect(updated.members.firstWhere((m) => m.uid == 'marina-uid').role, 'member');
    });

    test('joinViaInviteCode com código inválido retorna ValidationFailure', () async {
      final result = await repository.joinViaInviteCode('ZZZZZZ', uid: 'marina-uid', displayName: 'Marina');

      result.when(
        ok: (_) => fail('esperava um Err'),
        err: (failure) => expect(failure, isA<ValidationFailure>()),
      );
    });

    test('leaveHousehold remove o uid de memberIds e do mapa members', () async {
      final created = await repository.createHousehold(
        name: 'Casa Almeida',
        ownerUid: 'nick-uid',
        ownerDisplayName: 'Nick',
      );
      final household = created.when(ok: (h) => h, err: (_) => throw StateError('esperava Ok'));
      await repository.joinViaInviteCode(household.inviteCode, uid: 'marina-uid', displayName: 'Marina');

      final leftResult = await repository.leaveHousehold(household.id, uid: 'marina-uid');
      expect(leftResult.isOk, isTrue);

      final doc = await firestore.collection('households').doc(household.id).get();
      final data = doc.data()!;
      expect(List<String>.from(data['memberIds'] as List), ['nick-uid']);
      expect((data['members'] as Map).containsKey('marina-uid'), isFalse);
    });

    test('watchUserHouseholds emite os households do usuário em tempo real', () async {
      final created = await repository.createHousehold(
        name: 'Casa Almeida',
        ownerUid: 'nick-uid',
        ownerDisplayName: 'Nick',
      );
      final household = created.when(ok: (h) => h, err: (_) => throw StateError('esperava Ok'));

      final households = await repository.watchUserHouseholds('nick-uid').first;

      expect(households, hasLength(1));
      expect(households.single.id, household.id);
    });
  });
}
