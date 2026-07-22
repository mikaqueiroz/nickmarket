import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/firebase/firebase_providers.dart';
import '../../data/repositories/purchase_history_repository_impl.dart';
import '../../domain/entities/purchase_record.dart';
import '../../domain/product_analytics.dart';
import '../../domain/repositories/purchase_history_repository.dart';

final purchaseHistoryRepositoryProvider = Provider<PurchaseHistoryRepository>((ref) {
  return PurchaseHistoryRepositoryImpl(ref.watch(firestoreProvider));
});

class ProductHistoryArg {
  const ProductHistoryArg(this.householdId, this.productId);
  final String householdId;
  final String productId;

  @override
  bool operator ==(Object other) =>
      other is ProductHistoryArg && other.householdId == householdId && other.productId == productId;

  @override
  int get hashCode => Object.hash(householdId, productId);
}

final productAnalyticsProvider = StreamProvider.family<ProductAnalytics, ProductHistoryArg>((ref, arg) {
  return ref
      .watch(purchaseHistoryRepositoryProvider)
      .watchForProduct(arg.householdId, arg.productId)
      .map(ProductAnalytics.compute);
});

final householdPurchaseHistoryProvider = StreamProvider.family<List<PurchaseRecord>, String>((ref, householdId) {
  return ref.watch(purchaseHistoryRepositoryProvider).watchAll(householdId);
});

class MarketHistoryArg {
  const MarketHistoryArg(this.householdId, this.marketId);
  final String householdId;
  final String marketId;

  @override
  bool operator ==(Object other) =>
      other is MarketHistoryArg && other.householdId == householdId && other.marketId == marketId;

  @override
  int get hashCode => Object.hash(householdId, marketId);
}

final marketPurchaseHistoryProvider = StreamProvider.family<List<PurchaseRecord>, MarketHistoryArg>((ref, arg) {
  return ref.watch(purchaseHistoryRepositoryProvider).watchForMarket(arg.householdId, arg.marketId);
});
