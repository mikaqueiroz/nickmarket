import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/household.dart';
import '../../domain/repositories/household_repository.dart';
import '../models/household_model.dart';

// Sem 0/O/1/I: evita confusão ao digitar um código de convite à mão.
const _inviteCodeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

String _generateInviteCode(Random random) {
  return List.generate(
    6,
    (_) => _inviteCodeAlphabet[random.nextInt(_inviteCodeAlphabet.length)],
  ).join();
}

class HouseholdRepositoryImpl implements HouseholdRepository {
  HouseholdRepositoryImpl(this._firestore, {Random? random}) : _random = random ?? Random.secure();

  final FirebaseFirestore _firestore;
  final Random _random;

  CollectionReference<Map<String, dynamic>> get _households =>
      _firestore.collection('households');

  CollectionReference<Map<String, dynamic>> get _invites => _firestore.collection('invites');

  @override
  Stream<List<Household>> watchUserHouseholds(String uid) {
    return _households.where('memberIds', arrayContains: uid).snapshots().map(
      (snap) => snap.docs.map((doc) => HouseholdModel.fromDoc(doc).toEntity()).toList(),
    );
  }

  @override
  Stream<Household?> watchHousehold(String householdId) {
    return _households.doc(householdId).snapshots().map(
      (doc) => doc.exists ? HouseholdModel.fromDoc(doc).toEntity() : null,
    );
  }

  @override
  Future<Result<Household>> createHousehold({
    required String name,
    required String ownerUid,
    required String ownerDisplayName,
    String? ownerPhotoUrl,
  }) async {
    try {
      final docRef = _households.doc();
      String inviteCode = _generateInviteCode(_random);
      // Colisão de código de convite é rara (33^6 combinações), mas confere antes de gravar.
      for (var attempt = 0; attempt < 5 && (await _invites.doc(inviteCode).get()).exists; attempt++) {
        inviteCode = _generateInviteCode(_random);
      }

      final now = FieldValue.serverTimestamp();
      // Gravações sequenciais (não em batch): a regra de segurança de `invites` exige que o
      // household já exista e tenha o usuário como membro no momento da escrita — em um batch,
      // as duas escritas são avaliadas contra o estado do banco antes do commit, então o
      // household ainda "não existiria" na hora de validar a criação do invite.
      await docRef.set({
        'name': name,
        'ownerId': ownerUid,
        'memberIds': [ownerUid],
        'members': {
          ownerUid: {
            'displayName': ownerDisplayName,
            'photoUrl': ownerPhotoUrl,
            'role': 'admin',
            'joinedAt': now,
          },
        },
        'inviteCode': inviteCode,
        'createdAt': now,
        'updatedAt': now,
      });
      await _invites.doc(inviteCode).set({'householdId': docRef.id, 'createdAt': now});

      return Result.ok(
        Household(
          id: docRef.id,
          name: name,
          ownerId: ownerUid,
          memberIds: [ownerUid],
          inviteCode: inviteCode,
          members: [
            HouseholdMember(
              uid: ownerUid,
              displayName: ownerDisplayName,
              role: 'admin',
              photoUrl: ownerPhotoUrl,
            ),
          ],
        ),
      );
    } on FirebaseException catch (e) {
      return Result.err(_mapFirestoreFailure(e));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }

  @override
  Future<Result<Household>> joinViaInviteCode(
    String inviteCode, {
    required String uid,
    required String displayName,
    String? photoUrl,
  }) async {
    try {
      final normalizedCode = inviteCode.trim().toUpperCase();
      final inviteDoc = await _invites.doc(normalizedCode).get();
      if (!inviteDoc.exists) {
        return const Result.err(ValidationFailure('Código de convite inválido.'));
      }
      final householdId = inviteDoc.data()!['householdId'] as String;
      final householdRef = _households.doc(householdId);

      // Não lê o household antes de entrar: a regra de leitura só libera pra quem já é
      // membro, e quem está entrando via convite ainda não é. A autorização de entrar
      // é checada pela própria regra de `update` (isSelfJoinViaInvite), não por um
      // `get()` prévio no client — inclusive cobre o caso de já ser membro (a regra
      // aceita reenviar o mesmo `arrayUnion`, que não muda nada).
      await householdRef.update({
        'memberIds': FieldValue.arrayUnion([uid]),
        'members.$uid': {
          'displayName': displayName,
          'photoUrl': photoUrl,
          'role': 'member',
          'joinedAt': FieldValue.serverTimestamp(),
        },
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final updated = await householdRef.get();
      return Result.ok(HouseholdModel.fromDoc(updated).toEntity());
    } on FirebaseException catch (e) {
      return Result.err(_mapFirestoreFailure(e));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> leaveHousehold(String householdId, {required String uid}) async {
    try {
      await _households.doc(householdId).update({
        'memberIds': FieldValue.arrayRemove([uid]),
        'members.$uid': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return const Result.ok(null);
    } on FirebaseException catch (e) {
      return Result.err(_mapFirestoreFailure(e));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }

  Failure _mapFirestoreFailure(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return const PermissionFailure();
      case 'unavailable':
        return const NetworkFailure();
      case 'not-found':
        return const NotFoundFailure();
      default:
        return UnknownFailure(e.message ?? 'Falha ao acessar o household.');
    }
  }
}
