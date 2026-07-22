import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/firebase/firebase_providers.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

final googleSignInProvider = Provider<GoogleSignIn>((ref) => GoogleSignIn.instance);

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(firebaseAuthProvider), ref.watch(googleSignInProvider));
});

/// Fonte única de verdade de "quem está logado" — usada pelo roteamento raiz
/// (app.dart) para decidir entre Login / seleção de household / Home.
final authStateProvider = StreamProvider<AppUser?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});
