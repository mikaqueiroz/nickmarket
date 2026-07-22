import '../../../../core/error/result.dart';
import '../entities/category.dart';

abstract class CategoryRepository {
  Stream<List<Category>> watchCategories(String householdId);

  /// Cria o conjunto padrão de categorias caso o household ainda não tenha
  /// nenhuma — chamado uma vez, logo após a criação do household.
  Future<Result<void>> seedDefaultsIfEmpty(String householdId);
}
