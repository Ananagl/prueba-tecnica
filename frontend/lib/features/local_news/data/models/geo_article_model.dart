import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/entities/geo_article_entity.dart';

/// Firestore data model for the `article_geo` collection.
/// [Architecture rule 1.3] Extends domain entity; has fromRawData() + toFirestoreMap().
class GeoArticleModel extends GeoArticleEntity {
  const GeoArticleModel({
    required String id,
    required String title,
    String? description,
    required String url,
    String? urlToImage,
    String? source,
    String? author,
    String? publishedAt,
    required double lat,
    required double lng,
    required String locationLabel,
    int viewCount = 0,
    double? distanceKm,
  }) : super(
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
          distanceKm: distanceKm,
        );

  factory GeoArticleModel.fromRawData(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    final GeoPoint? gp = d['geopoint'] as GeoPoint?;
    return GeoArticleModel(
      id: doc.id,
      title: d['title'] as String? ?? '',
      description: d['description'] as String?,
      url: d['url'] as String? ?? '',
      urlToImage: d['urlToImage'] as String?,
      source: d['source'] as String?,
      author: d['author'] as String?,
      publishedAt: (d['publishedAt'] as Timestamp?)?.toDate().toIso8601String(),
      lat: gp?.latitude ?? (d['lat'] as num? ?? 0).toDouble(),
      lng: gp?.longitude ?? (d['lng'] as num? ?? 0).toDouble(),
      locationLabel: d['locationLabel'] as String? ?? '',
      viewCount: d['viewCount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toFirestoreMap() => {
        'title': title,
        'description': description ?? '',
        'url': url,
        'urlToImage': urlToImage ?? '',
        'source': source ?? '',
        'author': author ?? '',
        'publishedAt': publishedAt != null
            ? Timestamp.fromDate(DateTime.parse(publishedAt!))
            : FieldValue.serverTimestamp(),
        'geopoint': GeoPoint(lat, lng), // stored as GeoPoint for Firestore geo queries
        'lat': lat,                      // also stored flat for bounding-box queries
        'lng': lng,
        'locationLabel': locationLabel,
        'viewCount': viewCount,
      };

  GeoArticleEntity toEntity() => GeoArticleEntity(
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
      );
}
