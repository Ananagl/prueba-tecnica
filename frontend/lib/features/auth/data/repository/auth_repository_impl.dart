import 'package:news_app_clean_architecture/features/auth/data/data_sources/auth_data_source.dart';
import 'package:news_app_clean_architecture/features/auth/data/models/user_model.dart';
import 'package:news_app_clean_architecture/features/auth/domain/entities/user_entity.dart';
import 'package:news_app_clean_architecture/features/auth/domain/repository/auth_repository.dart';

/// [Architecture rule 1.4.1] Named {AuthRepository}Impl.
/// [Architecture rule 1.4.4] ONLY place to import AuthDataSource.
class AuthRepositoryImpl implements AuthRepository {
  final AuthDataSource _dataSource;
  const AuthRepositoryImpl(this._dataSource);

  @override
  Future<UserEntity> signIn(String email, String password) async {
    final user = await _dataSource.signIn(email, password);
    return UserModel.fromRawData(user).toEntity();
  }

  @override
  Future<UserEntity> signUp(
      String email, String password, String displayName) async {
    final user = await _dataSource.signUp(email, password, displayName);
    return UserModel.fromRawData(user).toEntity();
  }

  @override
  Future<void> signOut() => _dataSource.signOut();

  @override
  Future<UserEntity?> getCurrentUser() async {
    final user = await _dataSource.getCurrentUser();
    if (user == null) return null;
    return UserModel.fromRawData(user).toEntity();
  }
}
