import 'package:equatable/equatable.dart';

/// Represents a news article that has been geo-tagged with a real-world location.
/// This is the domain entity for the Local News + Heatmap feature.
///
/// [Architecture rule 2.1] Pure Dart, no external imports beyond equatable.
/// Both journalist-uploaded articles and API articles resolve to this entity.
class GeoArticleEntity extends Equatable {
  /// Unique identifier — SHA-like hash of the article URL for API articles,
  /// or the Firestore document ID for journalist-uploaded articles.
  final String id;

  final String title;
  final String? description;
  final String url;
  final String? urlToImage;
  final String? source;
  final String? author;
  final String? publishedAt;

  /// Latitude of where the NEWS HAPPENED (not the author's location).
  final double lat;

  /// Longitude of where the NEWS HAPPENED (not the author's location).
  final double lng;

  /// Human-readable location label, e.g. "Tehran, Iran" or "Kyiv, Ukraine".
  final String locationLabel;

  /// How many times this article has been viewed via the local news tab.
  /// Used to drive heatmap intensity — hotter = more reader interest.
  final int viewCount;

  /// Populated at query time by computing distance from reader's position.
  /// NOT stored in Firestore.
  final double? distanceKm;

  const GeoArticleEntity({
    required this.id,
    required this.title,
    this.description,
    required this.url,
    this.urlToImage,
    this.source,
    this.author,
    this.publishedAt,
    required this.lat,
    required this.lng,
    required this.locationLabel,
    this.viewCount = 0,
    this.distanceKm,
  });

  GeoArticleEntity copyWith({double? distanceKm}) => GeoArticleEntity(
        id: id,
        title: title,
        description: description,
        url: url,
        urlToImage: urlToImage,
        source: source,
        author: author,
        publishedAt: publishedAt,
        lat: lat,
        lng: lng,
        locationLabel: locationLabel,
        viewCount: viewCount,
        distanceKm: distanceKm ?? this.distanceKm,
      );

  @override
  List<Object?> get props => [id, url, lat, lng];
}
