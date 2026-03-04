import 'package:news_app_clean_architecture/features/daily_news/domain/entities/user_preferences.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/user_preferences_repository.dart';

/// Saves the user's onboarding selections, builds initial category weights,
/// and marks onboarding as complete. Run once at the end of the swipe flow.
class CompleteOnboardingUseCase {
  final UserPreferencesRepository _repository;
  const CompleteOnboardingUseCase(this._repository);

  Future<void> call(List<String> selectedCategories) async {
    // Build initial weight map:
    //   selected → 1.0  (the user wants this)
    //   others   → 0.3  (doesn't mean they dislike it — algorithm will adjust)
    final weights = <String, double>{};
    for (final cat in UserPreferencesEntity.allCategories) {
      weights[cat] = selectedCategories.contains(cat) ? 1.0 : 0.3;
    }

    await _repository.savePreferences(
      UserPreferencesEntity(
        preferredCategories: selectedCategories.isEmpty
            ? ['general'] // fallback if user skipped everything
            : selectedCategories,
        categoryWeights: weights,
        onboardingComplete: true,
      ),
    );
  }
}
