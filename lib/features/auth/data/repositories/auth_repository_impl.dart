import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

AppUser _toAppUser(fb_auth.User user) => AppUser(
  uid: user.uid,
  email: user.email,
  displayName: user.displayName,
  photoUrl: user.photoURL,
);

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._firebaseAuth, this._googleSignIn);

  final fb_auth.FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  bool _googleSignInInitialized = false;

  @override
  Stream<AppUser?> authStateChanges() {
    return _firebaseAuth.authStateChanges().map((u) => u == null ? null : _toAppUser(u));
  }

  @override
  AppUser? get currentUser {
    final user = _firebaseAuth.currentUser;
    return user == null ? null : _toAppUser(user);
  }

  Future<void> _ensureGoogleSignInInitialized() async {
    if (_googleSignInInitialized) return;
    await _googleSignIn.initialize();
    _googleSignInInitialized = true;
  }

  @override
  Future<Result<AppUser>> signInWithGoogle() async {
    try {
      await _ensureGoogleSignInInitialized();
      final account = await _googleSignIn.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        return const Result.err(UnknownFailure('Não foi possível obter o token do Google.'));
      }
      final credential = fb_auth.GoogleAuthProvider.credential(idToken: idToken);
      final userCredential = await _firebaseAuth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) {
        return const Result.err(UnknownFailure());
      }
      return Result.ok(_toAppUser(user));
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const Result.err(ValidationFailure('Login cancelado.'));
      }
      return Result.err(UnknownFailure(e.description ?? 'Falha ao entrar com Google.'));
    } on fb_auth.FirebaseAuthException catch (e) {
      return Result.err(_mapFirebaseAuthFailure(e));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }

  @override
  Future<Result<AppUser>> signInWithEmail({required String email, required String password}) async {
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = userCredential.user;
      if (user == null) return const Result.err(UnknownFailure());
      return Result.ok(_toAppUser(user));
    } on fb_auth.FirebaseAuthException catch (e) {
      return Result.err(_mapFirebaseAuthFailure(e));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }

  @override
  Future<Result<AppUser>> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = userCredential.user;
      if (user == null) return const Result.err(UnknownFailure());
      await user.updateDisplayName(displayName);
      return Result.ok(AppUser(uid: user.uid, email: user.email, displayName: displayName));
    } on fb_auth.FirebaseAuthException catch (e) {
      return Result.err(_mapFirebaseAuthFailure(e));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }

  @override
  Future<void> signOut() async {
    await Future.wait([
      _firebaseAuth.signOut(),
      _googleSignInInitialized ? _googleSignIn.signOut() : Future.value(),
    ]);
  }

  Failure _mapFirebaseAuthFailure(fb_auth.FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return const ValidationFailure('E-mail inválido.');
      case 'user-disabled':
        return const ValidationFailure('Esta conta foi desativada.');
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return const ValidationFailure('E-mail ou senha incorretos.');
      case 'email-already-in-use':
        return const ValidationFailure('Já existe uma conta com este e-mail.');
      case 'weak-password':
        return const ValidationFailure('Senha muito fraca — use ao menos 6 caracteres.');
      case 'network-request-failed':
        return const NetworkFailure();
      default:
        return UnknownFailure(e.message ?? 'Falha na autenticação.');
    }
  }
}
