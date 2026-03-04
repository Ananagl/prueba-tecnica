import 'package:news_app_clean_architecture/core/usecase/usecase.dart';
import 'package:news_app_clean_architecture/features/auth/domain/entities/user_entity.dart';
import 'package:news_app_clean_architecture/features/auth/domain/repository/auth_repository.dart';

/// [Architecture rule 2.3.1] Single operation: retrieve the currently signed-in user.
/// Returns null when unauthenticated.
class GetCurrentUserUseCase implements UseCase<UserEntity?, void> {
  final AuthRepository _authRepository;
  GetCurrentUserUseCase(this._authRepository);

  @override
  Future<UserEntity?> call({void params}) {
    return _authRepository.getCurrentUser();
  }
}
