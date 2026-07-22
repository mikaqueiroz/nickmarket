import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/shopping_session.dart';
import '../../domain/repositories/shopping_session_repository.dart';
import '../models/shopping_session_model.dart';

class ShoppingSessionRepositoryImpl implements ShoppingSessionRepository {
  ShoppingSessionRepositoryImpl(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _sessions(String householdId) =>
      _firestore.collection('households').doc(householdId).collection('shoppingSessions');

  @override
  Stream<ShoppingSession?> watchActiveSession(String householdId) {
    return _sessions(householdId).where('status', isEqualTo: 'active').limit(1).snapshots().map(
      (snap) => snap.docs.isEmpty ? null : ShoppingSessionModel.fromDoc(snap.docs.first).toEntity(),
    );
  }

  @override
  Stream<List<ShoppingSession>> watchAllSessions(String householdId) {
    return _sessions(householdId).snapshots().map(
      (snap) => snap.docs.map((doc) => ShoppingSessionModel.fromDoc(doc).toEntity()).toList(),
    );
  }

  @override
  Stream<List<ShoppingSession>> watchForMarket(String householdId, String marketId) {
    return _sessions(householdId).where('marketId', isEqualTo: marketId).snapshots().map(
      (snap) => snap.docs.map((doc) => ShoppingSessionModel.fromDoc(doc).toEntity()).toList(),
    );
  }

  @override
  Future<Result<ShoppingSession>> startSession(
    String householdId, {
    required String marketId,
    required String marketName,
    String? listId,
  }) async {
    try {
      final docRef = await _sessions(householdId).add({
        'marketId': marketId,
        'marketName': marketName,
        'listId': listId,
        'status': 'active',
        'totalSpent': 0.0,
        'totalSaved': 0.0,
        'itemCount': 0,
        'startedAt': FieldValue.serverTimestamp(),
      });
      return Result.ok(
        ShoppingSession(
          id: docRef.id,
          marketId: marketId,
          marketName: marketName,
          status: SessionStatus.active,
          totalSpent: 0,
          totalSaved: 0,
          itemCount: 0,
          listId: listId,
        ),
      );
    } on FirebaseException catch (e) {
      return Result.err(UnknownFailure(e.message ?? 'Falha ao iniciar sessão.'));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> completeSession(String householdId, String sessionId) async {
    try {
      await _sessions(
        householdId,
      ).doc(sessionId).update({'status': 'completed', 'endedAt': FieldValue.serverTimestamp()});
      return const Result.ok(null);
    } on FirebaseException catch (e) {
      return Result.err(UnknownFailure(e.message ?? 'Falha ao concluir sessão.'));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> addToTotals(
    String householdId,
    String sessionId, {
    required double spent,
    required double saved,
  }) async {
    try {
      await _sessions(householdId).doc(sessionId).update({
        'totalSpent': FieldValue.increment(spent),
        'totalSaved': FieldValue.increment(saved),
        'itemCount': FieldValue.increment(1),
      });
      return const Result.ok(null);
    } on FirebaseException catch (e) {
      return Result.err(UnknownFailure(e.message ?? 'Falha ao atualizar totais da sessão.'));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }
}
