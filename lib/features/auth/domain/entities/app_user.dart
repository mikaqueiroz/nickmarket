/// Usuário autenticado, independente de vir do Firebase Auth via Google ou
/// e-mail/senha — o resto do app nunca depende de `firebase_auth.User`.
class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
  });

  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;
}
