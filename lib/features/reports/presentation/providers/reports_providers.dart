import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../product/presentation/providers/product_providers.dart';
import '../../../purchase_history/presentation/providers/purchase_history_providers.dart';
import '../../../shopping_session/domain/entities/shopping_session.dart';
import '../../../shopping_session/presentation/providers/shopping_session_providers.dart';
import '../../domain/reports_analytics.dart';

/// Todas as sessões (qualquer mercado) do household — usada só pra ticket
/// médio geral nos relatórios; o dashboard por mercado (Fase 5) usa
/// `marketSessionsProvider` para um mercado específico.
final householdSessionsProvider = StreamProvider.family<List<ShoppingSession>, String>((ref, householdId) {
  return ref.watch(shoppingSessionRepositoryProvider).watchAllSessions(householdId);
});

final reportsAnalyticsProvider = Provider.family<AsyncValue<ReportsAnalytics>, String>((ref, householdId) {
  final recordsAsync = ref.watch(householdPurchaseHistoryProvider(householdId));
  final sessionsAsync = ref.watch(householdSessionsProvider(householdId));
  final productsAsync = ref.watch(householdProductsProvider(householdId));

  if (recordsAsync.isLoading || sessionsAsync.isLoading || productsAsync.isLoading) {
    return const AsyncValue.loading();
  }
  final error = recordsAsync.error ?? sessionsAsync.error ?? productsAsync.error;
  if (error != null) return AsyncValue.error(error, StackTrace.current);

  final products = productsAsync.value ?? [];
  final categoryLookup = {for (final p in products) p.id: p.categoryId};

  return AsyncValue.data(
    ReportsAnalytics.compute(
      records: recordsAsync.value ?? [],
      sessions: sessionsAsync.value ?? [],
      productIdToCategoryId: categoryLookup,
    ),
  );
});
