import 'package:news_app_clean_architecture/features/auth/domain/entities/user_entity.dart';

/// [Architecture rule 2.4.1] Abstract definitions only — no implementation details.
/// [Architecture rule 2.4.2] Returns domain entities, never data models.
abstract class AuthRepository {
  /// Authenticates an existing user. Throws on failure.
  Future<UserEntity> signIn(String email, String password);

  /// Creates a new account and returns the new user. Throws on failure.
  Future<UserEntity> signUp(String email, String password, String displayName);

  /// Signs out the currently authenticated user.
  Future<void> signOut();

  /// Returns the currently signed-in user, or null if unauthenticated.
  Future<UserEntity?> getCurrentUser();
}
