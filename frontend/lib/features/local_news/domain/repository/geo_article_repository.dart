import 'package:news_app_clean_architecture/features/local_news/domain/entities/geo_article_entity.dart';

/// [Architecture rule 2.2] Abstract repository for the `article_geo` Firestore
/// collection. Owns all reads and writes of geo-tagged articles.
abstract class GeoArticleRepository {
  /// Saves a geo-tagged article to Firestore `article_geo` collection.
  /// Uses [article.id] as the document ID (idempotent).
  Future<void> saveGeoArticle(GeoArticleEntity article);

  /// Returns articles within [radiusKm] of ([lat], [lng]), sorted by distance.
  /// Fetches all approved geo-articles and filters client-side for demo scale.
  Future<List<GeoArticleEntity>> getNearbyArticles({
    required double lat,
    required double lng,
    required double radiusKm,
  });

  /// Returns ALL geo-tagged articles for heatmap display.
  Future<List<GeoArticleEntity>> getAllGeoArticles();

  /// Increments the view count for [articleId]. Called when a user opens
  /// a local news article — makes the heatmap intensity reflect reader interest.
  Future<void> incrementViewCount(String articleId);
}
