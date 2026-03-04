import 'package:news_app_clean_architecture/core/usecase/usecase.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/user_preferences.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/user_preferences_repository.dart';

class GetPreferencesUseCase
    implements UseCase<UserPreferencesEntity, void> {
  final UserPreferencesRepository _repository;
  const GetPreferencesUseCase(this._repository);

  @override
  Future<UserPreferencesEntity> call({void params}) {
    return _repository.getPreferences();
  }
}
