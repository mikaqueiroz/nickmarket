import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nickmarket/features/category/data/models/category_model.dart';
import 'package:nickmarket/features/category/data/repositories/category_repository_impl.dart';

void main() {
  group('CategoryRepositoryImpl', () {
    late FakeFirebaseFirestore firestore;
    late CategoryRepositoryImpl repository;
    const householdId = 'casa-almeida';

    setUp(() {
      firestore = FakeFirebaseFirestore();
      repository = CategoryRepositoryImpl(firestore);
    });

    test('seedDefaultsIfEmpty cria as categorias padrão quando não há nenhuma', () async {
      final result = await repository.seedDefaultsIfEmpty(householdId);
      expect(result.isOk, isTrue);

      final categories = await repository.watchCategories(householdId).first;
      expect(categories.length, defaultCategories.length);
      expect(categories.map((c) => c.name), contains('Hortifruti'));
    });

    test('seedDefaultsIfEmpty não duplica se já houver categorias', () async {
      await repository.seedDefaultsIfEmpty(householdId);
      await repository.seedDefaultsIfEmpty(householdId);

      final categories = await repository.watchCategories(householdId).first;
      expect(categories.length, defaultCategories.length);
    });

    test('watchCategories retorna em ordem de `order`', () async {
      await repository.seedDefaultsIfEmpty(householdId);

      final categories = await repository.watchCategories(householdId).first;
      final orders = categories.map((c) => c.order).toList();
      expect(orders, List<int>.from(orders)..sort());
    });
  });
}
