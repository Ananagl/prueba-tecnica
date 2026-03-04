import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/user_preferences.dart';

/// [Architecture rule 1.2.3] ONLY place to connect with SharedPreferences (local storage).
abstract class UserPreferencesDataSource {
  Future<UserPreferencesEntity> getPreferences();
  Future<void> savePreferences(UserPreferencesEntity preferences);
  Future<void> recordArticleRead(String category);
  Future<bool> isOnboardingComplete();
}

class UserPreferencesDataSourceImpl implements UserPreferencesDataSource {
  static const String _categoriesKey = 'preferred_categories';
  static const String _weightsKey = 'category_weights_json';
  static const String _onboardingKey = 'onboarding_complete';

  @override
  Future<UserPreferencesEntity> getPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final categories = prefs.getStringList(_categoriesKey) ?? [];
    final weightsJson = prefs.getString(_weightsKey) ?? '{}';
    final onboardingComplete = prefs.getBool(_onboardingKey) ?? false;

    final weights = _decodeWeights(weightsJson);

    return UserPreferencesEntity(
      preferredCategories: categories,
      categoryWeights: weights,
      onboardingComplete: onboardingComplete,
    );
  }

  @override
  Future<void> savePreferences(UserPreferencesEntity preferences) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_categoriesKey, preferences.preferredCategories);
    await prefs.setString(
        _weightsKey, jsonEncode(preferences.categoryWeights));
    await prefs.setBool(_onboardingKey, preferences.onboardingComplete);
  }

  @override
  Future<void> recordArticleRead(String category) async {
    final prefs = await SharedPreferences.getInstance();
    final weightsJson = prefs.getString(_weightsKey) ?? '{}';
    final weights = _decodeWeights(weightsJson);
    // Increment weight for this category — evolving algorithm
    final current = weights[category] ?? 0.3;
    weights[category] = (current + 0.15).clamp(0.0, 2.0);
    await prefs.setString(_weightsKey, jsonEncode(weights));
  }

  @override
  Future<bool> isOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingKey) ?? false;
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Map<String, double> _decodeWeights(String json) {
    try {
      final decoded = jsonDecode(json) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, (v as num).toDouble()));
    } catch (_) {
      return {};
    }
  }
}
