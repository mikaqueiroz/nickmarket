import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nickmarket/features/product/data/repositories/product_repository_impl.dart';

void main() {
  group('ProductRepositoryImpl', () {
    late FakeFirebaseFirestore firestore;
    late ProductRepositoryImpl repository;
    const householdId = 'casa-almeida';

    setUp(() {
      firestore = FakeFirebaseFirestore();
      repository = ProductRepositoryImpl(firestore);
    });

    test('findOrCreateByName não duplica produtos com o mesmo nome', () async {
      final first = await repository.findOrCreateByName(
        householdId,
        'Arroz Tio João 5kg',
        unit: 'un',
        createdBy: 'nick-uid',
      );
      final second = await repository.findOrCreateByName(
        householdId,
        'arroz tio joão 5kg',
        unit: 'un',
        createdBy: 'nick-uid',
      );

      final firstId = first.when(ok: (p) => p.id, err: (_) => throw StateError('esperava Ok'));
      final secondId = second.when(ok: (p) => p.id, err: (_) => throw StateError('esperava Ok'));
      expect(secondId, firstId);
    });

    test('registerPurchaseStats mantém min/max/média corretos ao longo de compras', () async {
      final created = await repository.findOrCreateByName(
        householdId,
        'Café Melitta 500g',
        unit: 'un',
        createdBy: 'nick-uid',
      );
      final productId = created.when(ok: (p) => p.id, err: (_) => throw StateError('esperava Ok'));

      await repository.registerPurchaseStats(householdId, productId, effectivePricePerUnit: 12.0, marketId: 'm1');
      await repository.registerPurchaseStats(householdId, productId, effectivePricePerUnit: 10.0, marketId: 'm2');
      await repository.registerPurchaseStats(householdId, productId, effectivePricePerUnit: 14.0, marketId: 'm1');

      final product = (await repository.watchProduct(householdId, productId).first)!;
      expect(product.stats.purchaseCount, 3);
      expect(product.stats.minPrice, 10.0);
      expect(product.stats.maxPrice, 14.0);
      expect(product.stats.avgPrice, closeTo(12.0, 0.001));
      expect(product.stats.lastPrice, 14.0);
      expect(product.stats.lastMarketId, 'm1');
    });
  });
}
