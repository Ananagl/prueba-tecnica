import 'package:equatable/equatable.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/article.dart';

/// An article pinned to a specific location on the map.
///
/// [Architecture rule 2.1] Pure Dart, no Flutter dependencies (domain layer).
class MapArticleEntity extends Equatable {
  /// The original article (from NewsAPI or journalist upload).
  final ArticleEntity article;

  /// The latitude where the news event occurred.
  final double lat;

  /// The longitude where the news event occurred.
  final double lng;

  /// Human-readable location label, e.g. "Kyiv" or "New York".
  final String locationLabel;

  const MapArticleEntity({
    required this.article,
    required this.lat,
    required this.lng,
    required this.locationLabel,
  });

  @override
  List<Object?> get props => [article, lat, lng];
}
