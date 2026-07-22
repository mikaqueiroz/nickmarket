import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:nickmarket/core/error/failure.dart';
import 'package:nickmarket/core/error/result.dart';
import 'package:nickmarket/features/auth/data/repositories/auth_repository_impl.dart';

void main() {
  group('AuthRepositoryImpl (e-mail/senha)', () {
    late MockFirebaseAuth mockAuth;
    late AuthRepositoryImpl repository;

    setUp(() {
      mockAuth = MockFirebaseAuth();
      repository = AuthRepositoryImpl(mockAuth, GoogleSignIn.instance);
    });

    test('signUpWithEmail cria o usuário e reflete no currentUser', () async {
      final result = await repository.signUpWithEmail(
        email: 'nick@casa.com',
        password: 'segredo123',
        displayName: 'Nick',
      );

      expect(result, isA<Ok<Object?>>());
      final user = (result as Ok).value;
      expect(user.email, 'nick@casa.com');
      expect(repository.currentUser?.uid, isNotNull);
    });

    test('signInWithEmail com credenciais corretas retorna o usuário', () async {
      await repository.signUpWithEmail(
        email: 'nick@casa.com',
        password: 'segredo123',
        displayName: 'Nick',
      );
      await repository.signOut();

      final result = await repository.signInWithEmail(email: 'nick@casa.com', password: 'segredo123');

      expect(result.isOk, isTrue);
    });

    test('signInWithEmail mapeia FirebaseAuthException para ValidationFailure', () async {
      whenCalling(Invocation.method(#signInWithEmailAndPassword, null))
          .on(mockAuth)
          .thenThrow(fb_auth.FirebaseAuthException(code: 'wrong-password'));

      final result = await repository.signInWithEmail(email: 'nick@casa.com', password: 'errada');

      result.when(
        ok: (_) => fail('esperava um Err'),
        err: (failure) => expect(failure, isA<ValidationFailure>()),
      );
    });

    test('authStateChanges emite null após signOut', () async {
      await repository.signUpWithEmail(
        email: 'nick@casa.com',
        password: 'segredo123',
        displayName: 'Nick',
      );

      expect(repository.currentUser, isNotNull);
      await repository.signOut();
      expect(repository.currentUser, isNull);
    });
  });
}
