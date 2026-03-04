import 'package:equatable/equatable.dart';

/// Represents the user's stored news preferences.
/// [categoryWeights] evolves over time as the user reads articles.
class UserPreferencesEntity extends Equatable {
  final List<String> preferredCategories;

  /// Evolving per-category weights:
  /// - Starts at 1.0 if chosen during onboarding, 0.3 otherwise
  /// - Incremented by +0.15 each time the user reads an article in that category
  /// - Capped at 2.0 to prevent runaway inflation
  final Map<String, double> categoryWeights;

  /// True after the user completes the onboarding swipe flow.
  /// Used to gate routing: if false → show /Onboarding instead of /Home.
  final bool onboardingComplete;

  const UserPreferencesEntity({
    this.preferredCategories = const [],
    this.categoryWeights = const {},
    this.onboardingComplete = false,
  });

  /// All NewsAPI top-headlines categories supported by the app.
  static const List<String> allCategories = [
    'general',
    'technology',
    'sports',
    'health',
    'science',
    'entertainment',
    'business',
  ];

  UserPreferencesEntity copyWith({
    List<String>? preferredCategories,
    Map<String, double>? categoryWeights,
    bool? onboardingComplete,
  }) {
    return UserPreferencesEntity(
      preferredCategories: preferredCategories ?? this.preferredCategories,
      categoryWeights: categoryWeights ?? this.categoryWeights,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
    );
  }

  @override
  List<Object?> get props =>
      [preferredCategories, categoryWeights, onboardingComplete];
}
