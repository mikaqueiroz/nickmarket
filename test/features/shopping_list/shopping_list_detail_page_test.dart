import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nickmarket/core/error/result.dart';
import 'package:nickmarket/core/firebase/firebase_providers.dart';
import 'package:nickmarket/core/theme/app_theme.dart';
import 'package:nickmarket/features/auth/domain/entities/app_user.dart';
import 'package:nickmarket/features/auth/domain/repositories/auth_repository.dart';
import 'package:nickmarket/features/auth/presentation/providers/auth_providers.dart';
import 'package:nickmarket/features/shopping_list/data/repositories/shopping_list_repository_impl.dart';
import 'package:nickmarket/features/shopping_list/domain/entities/shopping_item.dart';
import 'package:nickmarket/features/shopping_list/presentation/pages/shopping_list_detail_page.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  Stream<AppUser?> authStateChanges() => Stream.value(const AppUser(uid: 'nick-uid', email: 'nick@casa.com'));

  @override
  AppUser? get currentUser => const AppUser(uid: 'nick-uid', email: 'nick@casa.com');

  @override
  Future<Result<AppUser>> signInWithGoogle() async => throw UnimplementedError();

  @override
  Future<Result<AppUser>> signInWithEmail({required String email, required String password}) async =>
      throw UnimplementedError();

  @override
  Future<Result<AppUser>> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async => throw UnimplementedError();

  @override
  Future<void> signOut() async {}
}

void main() {
  const householdId = 'casa-almeida';
  const listName = 'Compra da semana';

  testWidgets(
    'regra crítica #3: marcar um item como comprado exige preencher o preço no bottom sheet',
    (tester) async {
      final firestore = FakeFirebaseFirestore();
      final repo = ShoppingListRepositoryImpl(firestore);
      final listResult = await repo.createList(householdId, name: listName, createdBy: 'nick-uid');
      final list = listResult.when(ok: (l) => l, err: (_) => throw StateError('esperava Ok'));
      await repo.addItem(
        householdId,
        list.id,
        name: 'Leite Integral',
        quantity: 2,
        unit: 'un',
        priority: ItemPriority.normal,
        addedBy: 'nick-uid',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            firestoreProvider.overrideWithValue(firestore),
            authStateProvider.overrideWith(
              (ref) => Stream.value(const AppUser(uid: 'nick-uid', email: 'nick@casa.com')),
            ),
            authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Consumer(
              builder: (context, ref, _) {
                // "Esquenta" o StreamProvider assistindo-o já no primeiro
                // build: se a primeira leitura acontecesse só dentro do
                // handler do checkbox, o valor ainda estaria `null` (stream
                // recém-inscrito, evento não chegou) e o handler abortaria
                // silenciosamente sem marcar o item como comprado.
                ref.watch(authStateProvider);
                return ShoppingListDetailPage(householdId: householdId, listId: list.id, listName: listName);
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Ainda pendente, sem preço.
      expect(find.text('Leite Integral'), findsOneWidget);
      expect(find.textContaining('Registrado:'), findsNothing);

      // Toca no checkbox -> deve abrir o bottom sheet de captura de preço, não
      // marcar como comprado direto.
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();

      expect(find.text('Confirmar e marcar como comprado'), findsOneWidget);

      await tester.enterText(find.byType(TextField).last, '5,49');
      await tester.tap(find.text('Confirmar e marcar como comprado'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Registrado: R\$ 5,49'), findsOneWidget);
    },
  );
}
