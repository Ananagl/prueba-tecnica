import 'package:equatable/equatable.dart';

/// Business representation of an authenticated user.
/// [Architecture rule 2.2.1] No data-fetching or presentation logic.
/// [Architecture rule 2.1.1] Pure Dart — no imports from data or presentation layers.
class UserEntity extends Equatable {
  final String uid;
  final String email;
  final String displayName;

  const UserEntity({
    required this.uid,
    required this.email,
    required this.displayName,
  });

  @override
  List<Object?> get props => [uid, email, displayName];
}
