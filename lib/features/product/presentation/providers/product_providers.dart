import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/firebase/firebase_providers.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepositoryImpl(ref.watch(firestoreProvider));
});

final householdProductsProvider = StreamProvider.family<List<Product>, String>((ref, householdId) {
  return ref.watch(productRepositoryProvider).watchProducts(householdId);
});
