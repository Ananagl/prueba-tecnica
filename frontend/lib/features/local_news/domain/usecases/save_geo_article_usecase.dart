import 'package:news_app_clean_architecture/core/usecase/usecase.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/entities/geo_article_entity.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/repository/geo_article_repository.dart';

/// Saves a geo-tagged article to Firestore `article_geo`. Idempotent — safe
/// to call multiple times for the same article URL.
class SaveGeoArticleUseCase implements UseCase<void, GeoArticleEntity> {
  final GeoArticleRepository _geoArticleRepository;
  const SaveGeoArticleUseCase(this._geoArticleRepository);

  @override
  Future<void> call({GeoArticleEntity? params}) =>
      _geoArticleRepository.saveGeoArticle(params!);
}
