import 'package:news_app_clean_architecture/core/usecase/usecase.dart';
import 'package:news_app_clean_architecture/features/auth/domain/repository/auth_repository.dart';

/// [Architecture rule 2.3.1] Single operation: sign out the current user.
class SignOutUseCase implements UseCase<void, void> {
  final AuthRepository _authRepository;
  SignOutUseCase(this._authRepository);

  @override
  Future<void> call({void params}) {
    return _authRepository.signOut();
  }
}
