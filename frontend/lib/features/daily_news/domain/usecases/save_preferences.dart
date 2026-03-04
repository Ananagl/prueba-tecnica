import 'package:news_app_clean_architecture/core/usecase/usecase.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/user_preferences.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/user_preferences_repository.dart';

class SavePreferencesUseCase
    implements UseCase<void, UserPreferencesEntity> {
  final UserPreferencesRepository _repository;
  const SavePreferencesUseCase(this._repository);

  @override
  Future<void> call({UserPreferencesEntity? params}) {
    return _repository.savePreferences(params!);
  }
}
