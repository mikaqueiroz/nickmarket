import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/firebase/firebase_providers.dart';
import '../../data/repositories/household_repository_impl.dart';
import '../../domain/entities/household.dart';
import '../../domain/repositories/household_repository.dart';

final householdRepositoryProvider = Provider<HouseholdRepository>((ref) {
  return HouseholdRepositoryImpl(ref.watch(firestoreProvider));
});

/// Households do usuário logado. `null` como uid (deslogado) nunca deveria
/// chegar aqui — quem monta a árvore de widgets garante isso via authStateProvider.
final userHouseholdsProvider = StreamProvider.family<List<Household>, String>((ref, uid) {
  return ref.watch(householdRepositoryProvider).watchUserHouseholds(uid);
});

final activeHouseholdIdProvider = StateProvider<String?>((ref) => null);

final activeHouseholdProvider = StreamProvider<Household?>((ref) {
  final householdId = ref.watch(activeHouseholdIdProvider);
  if (householdId == null) return const Stream.empty();
  return ref.watch(householdRepositoryProvider).watchHousehold(householdId);
});
