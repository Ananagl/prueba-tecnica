import 'package:news_app_clean_architecture/features/local_news/data/data_sources/location_data_source.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/entities/location_entity.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/repository/location_repository.dart';

/// [Architecture rule 1.4] Repository implementation — bridges data source and domain.
class LocationRepositoryImpl implements LocationRepository {
  final LocationDataSource _dataSource;
  const LocationRepositoryImpl(this._dataSource);

  @override
  Future<LocationEntity> getCurrentLocation() async {
    final position = await _dataSource.getCurrentPosition();
    return LocationEntity(
      lat: position.latitude,
      lng: position.longitude,
      accuracyMeters: position.accuracy,
    );
  }

  @override
  Future<LocationEntity?> extractLocationFromText({
    required String title,
    required String description,
  }) async {
    final placeName =
        await _dataSource.extractPlaceNameFromText(title, description);
    if (placeName == null) return null;

    final geo = await _dataSource.geocodePlace(placeName);
    if (geo == null) return null;

    return LocationEntity(
      lat: geo.lat,
      lng: geo.lng,
      label: geo.label,
    );
  }
}
