import 'package:equatable/equatable.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/entities/geo_article_entity.dart';

abstract class HeatmapState extends Equatable {
  const HeatmapState();
  @override
  List<Object?> get props => [];
}

class HeatmapInitial extends HeatmapState {
  const HeatmapInitial();
}

class HeatmapLoading extends HeatmapState {
  const HeatmapLoading();
}

class HeatmapLoaded extends HeatmapState {
  final List<GeoArticleEntity> articles;
  const HeatmapLoaded(this.articles);
  @override
  List<Object?> get props => [articles];
}

class HeatmapError extends HeatmapState {
  final String message;
  const HeatmapError(this.message);
  @override
  List<Object?> get props => [message];
}

// ── Events ────────────────────────────────────────────────────────────────────

abstract class HeatmapEvent extends Equatable {
  const HeatmapEvent();
  @override
  List<Object?> get props => [];
}

class LoadHeatmapEvent extends HeatmapEvent {
  const LoadHeatmapEvent();
}
