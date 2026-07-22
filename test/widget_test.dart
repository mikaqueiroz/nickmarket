import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nickmarket/app.dart';
import 'package:nickmarket/core/error/result.dart';
import 'package:nickmarket/features/auth/domain/entities/app_user.dart';
import 'package:nickmarket/features/auth/domain/repositories/auth_repository.dart';
import 'package:nickmarket/features/auth/presentation/providers/auth_providers.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  Stream<AppUser?> authStateChanges() => Stream.value(null);

  @override
  AppUser? get currentUser => null;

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

/// Envolve [NickMarketApp] com um estado de auth conhecido e um
/// [AuthRepository] falso — sem isso, a árvore real tentaria falar com o
/// Firebase de verdade, que não existe em ambiente de teste.
Widget _appLoggedOut() {
  return ProviderScope(
    overrides: [
      authStateProvider.overrideWithValue(const AsyncValue.data(null)),
      authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
    ],
    child: const NickMarketApp(),
  );
}

void main() {
  testWidgets('Deslogado, mostra a tela de login com a marca do app', (tester) async {
    await tester.pumpWidget(_appLoggedOut());
    await tester.pump();

    expect(find.textContaining('Nick'), findsWidgets);
    expect(find.textContaining('Market'), findsWidgets);
    expect(find.textContaining('Continuar com Google'), findsOneWidget);
  });

  testWidgets('NickMarketApp usa Material 3', (tester) async {
    await tester.pumpWidget(_appLoggedOut());
    await tester.pump();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.useMaterial3, isTrue);
  });
}
