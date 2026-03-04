import 'package:news_app_clean_architecture/core/usecase/usecase.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/entities/geo_article_entity.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/repository/geo_article_repository.dart';

/// Returns ALL geo-tagged articles — used to populate the global news heatmap.
class GetHeatmapDataUseCase implements UseCase<List<GeoArticleEntity>, void> {
  final GeoArticleRepository _geoArticleRepository;
  const GetHeatmapDataUseCase(this._geoArticleRepository);

  @override
  Future<List<GeoArticleEntity>> call({void params}) =>
      _geoArticleRepository.getAllGeoArticles();
}
