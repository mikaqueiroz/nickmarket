import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/firebase/firebase_providers.dart';
import '../../data/repositories/market_repository_impl.dart';
import '../../domain/entities/market.dart';
import '../../domain/repositories/market_repository.dart';

final marketRepositoryProvider = Provider<MarketRepository>((ref) {
  return MarketRepositoryImpl(ref.watch(firestoreProvider));
});

final householdMarketsProvider = StreamProvider.family<List<Market>, String>((ref, householdId) {
  return ref.watch(marketRepositoryProvider).watchMarkets(householdId);
});
