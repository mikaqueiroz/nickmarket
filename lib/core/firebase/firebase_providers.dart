import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ponto único de injeção de dependência para os SDKs do Firebase. Repositórios
/// de feature dependem destes providers (nunca de `FirebaseAuth.instance`
/// diretamente), para que possam ser sobrescritos por fakes nos testes.
final firebaseAuthProvider = Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);

final firestoreProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

final firebaseStorageProvider = Provider<FirebaseStorage>((ref) => FirebaseStorage.instance);

/// Stream do usuário autenticado — base para o roteamento (logado vs. login)
/// que a Fase 1 vai construir em cima.
final authStateChangesProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});
