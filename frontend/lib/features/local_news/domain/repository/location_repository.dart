import 'package:news_app_clean_architecture/features/local_news/domain/entities/location_entity.dart';

/// [Architecture rule 2.2] Abstract repository — implemented in data layer only.
/// The domain layer depends on this interface, never on the implementation.
abstract class LocationRepository {
  /// Returns the device's current GPS position.
  /// Throws [LocationPermissionDeniedException] if permission is refused.
  Future<LocationEntity> getCurrentLocation();

  /// Uses Gemini AI to extract the story location from article text, then
  /// geocodes the result via Nominatim.
  /// Returns null if no clear location is found.
  Future<LocationEntity?> extractLocationFromText({
    required String title,
    required String description,
  });
}

/// Thrown when the user has denied location permission.
class LocationPermissionDeniedException implements Exception {
  const LocationPermissionDeniedException();
  @override
  String toString() => 'Location permission denied.';
}
