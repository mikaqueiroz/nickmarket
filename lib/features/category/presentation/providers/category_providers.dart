import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/firebase/firebase_providers.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepositoryImpl(ref.watch(firestoreProvider));
});

final householdCategoriesProvider = StreamProvider.family<List<Category>, String>((ref, householdId) {
  return ref.watch(categoryRepositoryProvider).watchCategories(householdId);
});
