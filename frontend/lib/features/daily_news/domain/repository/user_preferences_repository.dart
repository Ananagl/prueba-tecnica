import 'package:news_app_clean_architecture/features/daily_news/domain/entities/user_preferences.dart';

/// Abstract repository for reading and persisting user preferences locally.
abstract class UserPreferencesRepository {
  /// Returns the saved user preferences. Returns defaults if none saved.
  Future<UserPreferencesEntity> getPreferences();

  /// Persists the full user preferences object.
  Future<void> savePreferences(UserPreferencesEntity preferences);

  /// Increments the read-weight for [category] by +0.15, capped at 2.0.
  /// Called each time the user opens an article — drives the evolving algorithm.
  Future<void> recordArticleRead(String category);

  /// Fast check for routing — true after first onboarding completion.
  Future<bool> isOnboardingComplete();
}
