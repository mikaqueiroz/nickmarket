import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/firebase/firebase_providers.dart';
import '../../data/repositories/purchase_history_repository_impl.dart';
import '../../domain/repositories/purchase_history_repository.dart';

final purchaseHistoryRepositoryProvider = Provider<PurchaseHistoryRepository>((ref) {
  return PurchaseHistoryRepositoryImpl(ref.watch(firestoreProvider));
});
