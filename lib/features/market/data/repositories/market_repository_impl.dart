import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/market.dart';
import '../../domain/repositories/market_repository.dart';
import '../models/market_model.dart';

class MarketRepositoryImpl implements MarketRepository {
  MarketRepositoryImpl(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _markets(String householdId) =>
      _firestore.collection('households').doc(householdId).collection('markets');

  @override
  Stream<List<Market>> watchMarkets(String householdId) {
    return _markets(householdId).orderBy('name').snapshots().map(
      (snap) => snap.docs.map((doc) => MarketModel.fromDoc(doc).toEntity()).toList(),
    );
  }

  @override
  Future<Result<Market>> findOrCreateByName(
    String householdId,
    String name, {
    required String createdBy,
  }) async {
    try {
      final normalized = name.trim();
      final existing = await _markets(
        householdId,
      ).where('normalizedName', isEqualTo: normalized.toLowerCase()).limit(1).get();
      if (existing.docs.isNotEmpty) {
        return Result.ok(MarketModel.fromDoc(existing.docs.first).toEntity());
      }

      final docRef = await _markets(householdId).add({
        'name': normalized,
        'normalizedName': normalized.toLowerCase(),
        'createdBy': createdBy,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return Result.ok(Market(id: docRef.id, name: normalized));
    } on FirebaseException catch (e) {
      return Result.err(UnknownFailure(e.message ?? 'Falha ao acessar mercados.'));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }
}
