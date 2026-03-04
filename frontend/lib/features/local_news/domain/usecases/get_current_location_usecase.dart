import 'package:news_app_clean_architecture/core/usecase/usecase.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/entities/location_entity.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/repository/location_repository.dart';

/// Returns the device's current GPS position.
class GetCurrentLocationUseCase implements UseCase<LocationEntity, void> {
  final LocationRepository _locationRepository;
  const GetCurrentLocationUseCase(this._locationRepository);

  @override
  Future<LocationEntity> call({void params}) =>
      _locationRepository.getCurrentLocation();
}
