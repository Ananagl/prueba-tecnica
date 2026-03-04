import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:news_app_clean_architecture/core/constants/constants.dart';
import 'package:news_app_clean_architecture/features/local_news/data/data_sources/location_data_source.dart';
import 'package:news_app_clean_architecture/features/local_news/data/models/geo_article_model.dart';

/// [Architecture rule 1.2.3] ONLY place that reads/writes the `article_geo`
/// Firestore collection.
abstract class GeoArticleDataSource {
  Future<void> saveGeoArticle(GeoArticleModel model);
  Future<List<GeoArticleModel>> getNearbyArticles(
      double lat, double lng, double radiusKm);
  Future<List<GeoArticleModel>> getAllGeoArticles();
  Future<void> incrementViewCount(String articleId);
}

class GeoArticleDataSourceImpl implements GeoArticleDataSource {
  final FirebaseFirestore _firestore;

  const GeoArticleDataSourceImpl(this._firestore);

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(kGeoArticlesCollection);

  @override
  Future<void> saveGeoArticle(GeoArticleModel model) async {
    // Merge so view counts aren't reset if article already exists
    await _col.doc(model.id).set(model.toFirestoreMap(), SetOptions(merge: true));
  }

  @override
  Future<List<GeoArticleModel>> getNearbyArticles(
      double lat, double lng, double radiusKm) async {
    // Bounding box pre-filter (server-side) to reduce data transfer.
    // 1 degree lat ≈ 111 km; lng degree varies by latitude.
    final latDelta = radiusKm / 111.0;
    final minLat = lat - latDelta;
    final maxLat = lat + latDelta;

    final snapshot = await _col
        .where('lat', isGreaterThanOrEqualTo: minLat)
        .where('lat', isLessThanOrEqualTo: maxLat)
        .limit(300)
        .get();

    // Client-side exact radius filter using Haversine distance.
    return snapshot.docs
        .map((doc) => GeoArticleModel.fromRawData(doc))
        .where((article) {
          final dist = LocationDataSourceImpl.distanceBetweenKm(
            lat, lng, article.lat, article.lng,
          );
          return dist <= radiusKm;
        })
        .toList();
  }

  @override
  Future<List<GeoArticleModel>> getAllGeoArticles() async {
    final snapshot = await _col.orderBy('viewCount', descending: true).limit(500).get();
    return snapshot.docs.map((doc) => GeoArticleModel.fromRawData(doc)).toList();
  }

  @override
  Future<void> incrementViewCount(String articleId) async {
    await _col.doc(articleId).update({
      'viewCount': FieldValue.increment(1),
    });
  }
}
