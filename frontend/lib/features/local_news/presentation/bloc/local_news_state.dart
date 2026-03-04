import 'package:equatable/equatable.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/entities/geo_article_entity.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/entities/location_entity.dart';

abstract class LocalNewsState extends Equatable {
  const LocalNewsState();
  @override
  List<Object?> get props => [];
}

class LocalNewsInitial extends LocalNewsState {
  const LocalNewsInitial();
}

class LocalNewsLoading extends LocalNewsState {
  /// Progress 0.0-1.0 (location detected = 0.3, articles fetching = 0.6, done = 1.0)
  final double progress;
  final String statusMessage;
  const LocalNewsLoading({this.progress = 0.0, this.statusMessage = ''});
  @override
  List<Object?> get props => [progress, statusMessage];
}

class LocalNewsLoaded extends LocalNewsState {
  final List<GeoArticleEntity> articles;
  final LocationEntity userLocation;
  final double radiusKm;
  const LocalNewsLoaded({
    required this.articles,
    required this.userLocation,
    required this.radiusKm,
  });
  @override
  List<Object?> get props => [articles, userLocation, radiusKm];
}

class LocalNewsError extends LocalNewsState {
  final String message;
  const LocalNewsError(this.message);
  @override
  List<Object?> get props => [message];
}

class LocationPermissionDeniedState extends LocalNewsState {
  const LocationPermissionDeniedState();
}
