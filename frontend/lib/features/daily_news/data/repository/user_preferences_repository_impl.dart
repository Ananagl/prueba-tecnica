import 'package:news_app_clean_architecture/features/daily_news/data/data_sources/local/user_preferences_data_source.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/user_preferences.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/user_preferences_repository.dart';

class UserPreferencesRepositoryImpl implements UserPreferencesRepository {
  final UserPreferencesDataSource _dataSource;
  const UserPreferencesRepositoryImpl(this._dataSource);

  @override
  Future<UserPreferencesEntity> getPreferences() =>
      _dataSource.getPreferences();

  @override
  Future<void> savePreferences(UserPreferencesEntity preferences) =>
      _dataSource.savePreferences(preferences);

  @override
  Future<void> recordArticleRead(String category) =>
      _dataSource.recordArticleRead(category);

  @override
  Future<bool> isOnboardingComplete() =>
      _dataSource.isOnboardingComplete();
}
