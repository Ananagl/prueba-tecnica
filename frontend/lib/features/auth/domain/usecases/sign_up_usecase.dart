import 'package:news_app_clean_architecture/core/usecase/usecase.dart';
import 'package:news_app_clean_architecture/features/auth/domain/entities/user_entity.dart';
import 'package:news_app_clean_architecture/features/auth/domain/repository/auth_repository.dart';

/// Params for the [SignUpUseCase].
class SignUpParams {
  final String email;
  final String password;
  final String displayName;
  const SignUpParams({
    required this.email,
    required this.password,
    required this.displayName,
  });
}

/// [Architecture rule 2.3.1] Single operation: create a new user account.
/// [Architecture rule 2.3.2] Uses AuthRepository interface, not data layer directly.
class SignUpUseCase implements UseCase<UserEntity, SignUpParams> {
  final AuthRepository _authRepository;
  SignUpUseCase(this._authRepository);

  @override
  Future<UserEntity> call({SignUpParams? params}) {
    return _authRepository.signUp(
      params!.email,
      params.password,
      params.displayName,
    );
  }
}
