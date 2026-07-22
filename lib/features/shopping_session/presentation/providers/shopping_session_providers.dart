import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/firebase/firebase_providers.dart';
import '../../../product/presentation/providers/product_providers.dart';
import '../../../purchase_history/presentation/providers/purchase_history_providers.dart';
import '../../../shopping_list/presentation/providers/shopping_list_providers.dart';
import '../../data/repositories/shopping_session_repository_impl.dart';
import '../../domain/entities/shopping_session.dart';
import '../../domain/repositories/shopping_session_repository.dart';
import '../../domain/usecases/register_purchase_usecase.dart';

final shoppingSessionRepositoryProvider = Provider<ShoppingSessionRepository>((ref) {
  return ShoppingSessionRepositoryImpl(ref.watch(firestoreProvider));
});

final activeSessionProvider = StreamProvider.family<ShoppingSession?, String>((ref, householdId) {
  return ref.watch(shoppingSessionRepositoryProvider).watchActiveSession(householdId);
});

final registerPurchaseUseCaseProvider = Provider<RegisterPurchaseUseCase>((ref) {
  return RegisterPurchaseUseCase(
    productRepository: ref.watch(productRepositoryProvider),
    purchaseHistoryRepository: ref.watch(purchaseHistoryRepositoryProvider),
    sessionRepository: ref.watch(shoppingSessionRepositoryProvider),
    shoppingListRepository: ref.watch(shoppingListRepositoryProvider),
  );
});
