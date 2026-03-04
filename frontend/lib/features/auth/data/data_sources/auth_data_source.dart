import 'package:firebase_auth/firebase_auth.dart' as fb;

/// [Architecture rule 1.2.3] ONLY place that connects with Firebase Authentication.
/// [Architecture rule 1.2.4] ONLY place to import firebase_auth.
abstract class AuthDataSource {
  Future<fb.User> signIn(String email, String password);
  Future<fb.User> signUp(String email, String password, String displayName);
  Future<void> signOut();
  Future<fb.User?> getCurrentUser();
}

class AuthDataSourceImpl implements AuthDataSource {
  final fb.FirebaseAuth _firebaseAuth;
  const AuthDataSourceImpl(this._firebaseAuth);

  @override
  Future<fb.User> signIn(String email, String password) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user!;
  }

  @override
  Future<fb.User> signUp(
      String email, String password, String displayName) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await credential.user!.updateDisplayName(displayName);
    // Reload so displayName is immediately available
    await credential.user!.reload();
    return _firebaseAuth.currentUser!;
  }

  @override
  Future<void> signOut() => _firebaseAuth.signOut();

  @override
  Future<fb.User?> getCurrentUser() async => _firebaseAuth.currentUser;
}
