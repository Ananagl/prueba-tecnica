import 'package:news_app_clean_architecture/features/local_news/data/data_sources/geo_article_data_source.dart';
import 'package:news_app_clean_architecture/features/local_news/data/data_sources/location_data_source.dart';
import 'package:news_app_clean_architecture/features/local_news/data/models/geo_article_model.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/entities/geo_article_entity.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/repository/geo_article_repository.dart';

/// [Architecture rule 1.4] Bridges GeoArticleDataSource with the domain contract.
class GeoArticleRepositoryImpl implements GeoArticleRepository {
  final GeoArticleDataSource _dataSource;
  const GeoArticleRepositoryImpl(this._dataSource);

  @override
  Future<void> saveGeoArticle(GeoArticleEntity article) async {
    final model = GeoArticleModel(
      id: article.id,
      title: article.title,
      description: article.description,
      url: article.url,
      urlToImage: article.urlToImage,
      source: article.source,
      author: article.author,
      publishedAt: article.publishedAt,
      lat: article.lat,
      lng: article.lng,
      locationLabel: article.locationLabel,
      viewCount: article.viewCount,
    );
    await _dataSource.saveGeoArticle(model);
  }

  @override
  Future<List<GeoArticleEntity>> getNearbyArticles({
    required double lat,
    required double lng,
    required double radiusKm,
  }) async {
    final models = await _dataSource.getNearbyArticles(lat, lng, radiusKm);
    // Annotate each article with its distance from the reader
    final results = models.map((m) {
      final dist = LocationDataSourceImpl.distanceBetweenKm(
        lat, lng, m.lat, m.lng,
      );
      return m.copyWith(distanceKm: dist);
    }).toList();
    results.sort((a, b) => (a.distanceKm ?? 0).compareTo(b.distanceKm ?? 0));
    return results;
  }

  @override
  Future<List<GeoArticleEntity>> getAllGeoArticles() async {
    final models = await _dataSource.getAllGeoArticles();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> incrementViewCount(String articleId) =>
      _dataSource.incrementViewCount(articleId);
}
