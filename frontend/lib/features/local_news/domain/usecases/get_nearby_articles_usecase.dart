import 'package:news_app_clean_architecture/core/usecase/usecase.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/entities/geo_article_entity.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/repository/geo_article_repository.dart';

class NearbyArticlesParams {
  final double lat;
  final double lng;
  final double radiusKm;
  const NearbyArticlesParams({
    required this.lat,
    required this.lng,
    required this.radiusKm,
  });
}

/// Returns geo-tagged articles within [radiusKm] of the reader's location,
/// sorted nearest-first.
class GetNearbyArticlesUseCase
    implements UseCase<List<GeoArticleEntity>, NearbyArticlesParams> {
  final GeoArticleRepository _geoArticleRepository;
  const GetNearbyArticlesUseCase(this._geoArticleRepository);

  @override
  Future<List<GeoArticleEntity>> call({NearbyArticlesParams? params}) =>
      _geoArticleRepository.getNearbyArticles(
        lat: params!.lat,
        lng: params.lng,
        radiusKm: params.radiusKm,
      );
}
