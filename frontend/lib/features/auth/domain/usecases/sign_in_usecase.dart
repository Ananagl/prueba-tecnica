import 'package:news_app_clean_architecture/core/usecase/usecase.dart';
import 'package:news_app_clean_architecture/features/auth/domain/entities/user_entity.dart';
import 'package:news_app_clean_architecture/features/auth/domain/repository/auth_repository.dart';

/// Params for the [SignInUseCase].
class SignInParams {
  final String email;
  final String password;
  const SignInParams({required this.email, required this.password});
}

/// [Architecture rule 2.3.1] Single operation: sign in an existing user.
/// [Architecture rule 2.3.2] Uses AuthRepository interface, not data layer directly.
class SignInUseCase implements UseCase<UserEntity, SignInParams> {
  final AuthRepository _authRepository;
  SignInUseCase(this._authRepository);

  @override
  Future<UserEntity> call({SignInParams? params}) {
    return _authRepository.signIn(params!.email, params.password);
  }
}
