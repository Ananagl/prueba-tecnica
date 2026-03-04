import 'package:news_app_clean_architecture/core/resources/data_state.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_article.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/entities/geo_article_entity.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/repository/location_repository.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/usecases/save_geo_article_usecase.dart';

/// Fetches NewsAPI articles, runs Gemini NER + Nominatim geocoding on each one,
/// and saves the results to Firestore `article_geo`.
///
/// Designed to be called in the background when the heatmap or local news screen
/// loads. Idempotent — safe to call multiple times; Firestore merge ensures
/// existing articles aren't overwritten.
class GeoEnrichmentService {
  final GetArticleUseCase _getArticle;
  final LocationRepository _locationRepository;
  final SaveGeoArticleUseCase _saveGeoArticle;

  /// Articles already processed this session — avoids repeat Gemini calls.
  final _processedUrls = <String>{};

  GeoEnrichmentService({
    required GetArticleUseCase getArticle,
    required LocationRepository locationRepository,
    required SaveGeoArticleUseCase saveGeoArticle,
  })  : _getArticle = getArticle,
        _locationRepository = locationRepository,
        _saveGeoArticle = saveGeoArticle;

  /// Process up to [batchSize] articles across all categories.
  /// Returns the count of articles successfully geo-tagged and saved.
  Future<int> enrich({int batchSize = 15}) async {
    int saved = 0;

    // Fetch from a mix of categories for broader coverage
    final categories = ['general', 'politics', 'technology', 'health'];

    for (final category in categories) {
      try {
        final result = await _getArticle(params: category);
        if (result is! DataSuccess<List<ArticleEntity>>) continue;

        final articles = result.data ?? [];

        for (final article in articles) {
          if (saved >= batchSize) return saved;

          final url = article.url ?? '';
          if (url.isEmpty || _processedUrls.contains(url)) continue;
          _processedUrls.add(url);

          final title = article.title ?? '';
          final description = article.description ?? '';
          if (title.isEmpty) continue;

          try {
            final location = await _locationRepository.extractLocationFromText(
              title: title,
              description: description,
            );
            if (location == null) continue;

            final id = _urlHash(url);
            await _saveGeoArticle(
              params: GeoArticleEntity(
                id: id,
                title: title,
                description: description.isEmpty ? null : description,
                url: url,
                urlToImage: article.urlToImage,
                author: article.author,
                publishedAt: article.publishedAt,
                lat: location.lat,
                lng: location.lng,
                locationLabel: location.label ?? '',
                viewCount: 0,
              ),
            );
            saved++;
          } catch (_) {
            continue; // Silent fail — one article failing shouldn't stop the batch
          }
        }
      } catch (_) {
        continue;
      }
    }

    return saved;
  }

  /// Simple stable ID from URL (avoids crypto dependency).
  static String _urlHash(String url) =>
      url.hashCode.abs().toRadixString(36).padLeft(8, '0');
}
