import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:news_app_clean_architecture/features/auth/domain/entities/user_entity.dart';

/// Data model for an authenticated user.
/// [Architecture rule 1.3.1] Extends UserEntity (domain entity).
/// [Architecture rule 1.3.2] Contains toEntity() for conversion to entity.
/// [Architecture rule 1.3.3] Contains fromRawData factory for parsing Firebase User.
class UserModel extends UserEntity {
  const UserModel({
    required String uid,
    required String email,
    required String displayName,
  }) : super(uid: uid, email: email, displayName: displayName);

  /// [Architecture rule 1.3.3] Parses a Firebase [fb.User] into a [UserModel].
  factory UserModel.fromRawData(fb.User user) {
    return UserModel(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
    );
  }

  /// [Architecture rule 1.3.2] Converts to the domain [UserEntity].
  UserEntity toEntity() => UserEntity(
        uid: uid,
        email: email,
        displayName: displayName,
      );
}
