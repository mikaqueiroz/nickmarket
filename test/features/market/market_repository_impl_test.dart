import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nickmarket/features/market/data/repositories/market_repository_impl.dart';

void main() {
  group('MarketRepositoryImpl', () {
    late FakeFirebaseFirestore firestore;
    late MarketRepositoryImpl repository;
    const householdId = 'casa-almeida';

    setUp(() {
      firestore = FakeFirebaseFirestore();
      repository = MarketRepositoryImpl(firestore);
    });

    test('findOrCreateByName cria um mercado novo', () async {
      final result = await repository.findOrCreateByName(householdId, 'Extra', createdBy: 'nick-uid');

      expect(result.isOk, isTrue);
      final market = result.when(ok: (m) => m, err: (_) => throw StateError('esperava Ok'));
      expect(market.name, 'Extra');
    });

    test('findOrCreateByName não duplica com capitalização diferente', () async {
      final first = await repository.findOrCreateByName(householdId, 'Extra', createdBy: 'nick-uid');
      final second = await repository.findOrCreateByName(householdId, 'extra', createdBy: 'marina-uid');

      final firstId = first.when(ok: (m) => m.id, err: (_) => throw StateError('esperava Ok'));
      final secondId = second.when(ok: (m) => m.id, err: (_) => throw StateError('esperava Ok'));
      expect(secondId, firstId);

      final markets = await repository.watchMarkets(householdId).first;
      expect(markets, hasLength(1));
    });
  });
}
