import 'package:news_app_clean_architecture/features/daily_news/domain/entities/article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/location_dictionary.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/map_article_entity.dart';

/// Scans article metadata (title + description) against a static
/// location dictionary and returns geo-located articles.
///
/// No network calls, no AI — pure synchronous string matching.
///
/// [Architecture rule] Domain use case, pure Dart.
class ExtractLocationsUseCase {
  const ExtractLocationsUseCase();

  /// Returns only articles whose title or description mention a known location.
  List<MapArticleEntity> call(List<ArticleEntity> articles) {
    final results = <MapArticleEntity>[];

    for (final article in articles) {
      final searchText = '${article.title ?? ''} ${article.description ?? ''}';
      final match = LocationDictionary.extractFrom(searchText);
      if (match != null) {
        results.add(
          MapArticleEntity(
            article: article,
            lat: match.lat,
            lng: match.lng,
            locationLabel: match.label,
          ),
        );
      }
    }

    return results;
  }
}
