import 'package:news_app_clean_architecture/core/usecase/usecase.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/entities/location_entity.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/repository/location_repository.dart';

class ExtractLocationParams {
  final String title;
  final String description;
  const ExtractLocationParams({required this.title, required this.description});
}

/// Uses Gemini AI + Nominatim geocoder to extract WHERE a news story happened.
/// The result is the *story* location, not the journalist's location.
class ExtractArticleLocationUseCase
    implements UseCase<LocationEntity?, ExtractLocationParams> {
  final LocationRepository _locationRepository;
  const ExtractArticleLocationUseCase(this._locationRepository);

  @override
  Future<LocationEntity?> call({ExtractLocationParams? params}) =>
      _locationRepository.extractLocationFromText(
        title: params!.title,
        description: params.description,
      );
}
