import 'package:news_app_clean_architecture/features/daily_news/domain/repository/user_preferences_repository.dart';

/// Increments the read-weight for [category] by +0.15 whenever the user
/// opens an article. Capped at 2.0 inside the data source.
/// This is the engine of the evolving personalization algorithm.
class RecordArticleReadUseCase {
  final UserPreferencesRepository _repository;
  const RecordArticleReadUseCase(this._repository);

  Future<void> call(String category) => _repository.recordArticleRead(category);
}
