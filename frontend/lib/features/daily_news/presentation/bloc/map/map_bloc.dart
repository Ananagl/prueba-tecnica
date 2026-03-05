import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/map_article_entity.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/extract_locations_usecase.dart';

// ── Events ───────────────────────────────────────────────────────────────────

abstract class NewsMapEvent extends Equatable {
  const NewsMapEvent();
  @override
  List<Object?> get props => [];
}

/// Feed articles into the map for location extraction.
class LoadMapArticles extends NewsMapEvent {
  final List<ArticleEntity> articles;
  const LoadMapArticles(this.articles);
  @override
  List<Object?> get props => [articles];
}

/// Fired every time the user pans/zooms the map.
class MapBoundsChanged extends NewsMapEvent {
  final double zoom;
  final double swLat;
  final double swLng;
  final double neLat;
  final double neLng;
  const MapBoundsChanged({
    required this.zoom,
    required this.swLat,
    required this.swLng,
    required this.neLat,
    required this.neLng,
  });
  @override
  List<Object?> get props => [zoom, swLat, swLng, neLat, neLng];
}

// ── States ───────────────────────────────────────────────────────────────────

abstract class MapState extends Equatable {
  const MapState();
  @override
  List<Object?> get props => [];
}

class MapInitial extends MapState {}

class MapLoaded extends MapState {
  /// All extracted articles (full set).
  final List<MapArticleEntity> allArticles;

  /// Subset visible in the current map viewport.
  final List<MapArticleEntity> visibleArticles;

  const MapLoaded({required this.allArticles, required this.visibleArticles});

  @override
  List<Object?> get props => [allArticles, visibleArticles];
}

// ── Bloc ─────────────────────────────────────────────────────────────────────

class MapBloc extends Bloc<NewsMapEvent, MapState> {
  final ExtractLocationsUseCase _extractLocations;

  /// Full set of geo-mapped articles.
  List<MapArticleEntity> _allArticles = [];

  /// Current viewport bounds for filtering.
  double _zoom = 2.0;
  double _swLat = -90, _swLng = -180, _neLat = 90, _neLng = 180;

  MapBloc(this._extractLocations) : super(MapInitial()) {
    on<LoadMapArticles>(_onLoad);
    on<MapBoundsChanged>(_onBoundsChanged);
  }

  void _onLoad(LoadMapArticles event, Emitter<MapState> emit) {
    _allArticles = _extractLocations(event.articles);
    emit(
      MapLoaded(allArticles: _allArticles, visibleArticles: _filterVisible()),
    );
  }

  void _onBoundsChanged(MapBoundsChanged event, Emitter<MapState> emit) {
    _zoom = event.zoom;
    _swLat = event.swLat;
    _swLng = event.swLng;
    _neLat = event.neLat;
    _neLng = event.neLng;

    emit(
      MapLoaded(allArticles: _allArticles, visibleArticles: _filterVisible()),
    );
  }

  /// Progressive loading: at low zoom only show a sample; at high zoom show all.
  List<MapArticleEntity> _filterVisible() {
    // Filter to articles within current viewport bounds.
    final inBounds = _allArticles.where((a) {
      return a.lat >= _swLat &&
          a.lat <= _neLat &&
          a.lng >= _swLng &&
          a.lng <= _neLng;
    }).toList();

    // At very low zoom (world view) limit to avoid clutter.
    if (_zoom < 3) return _limitPerRegion(inBounds, 2);
    if (_zoom < 5) return _limitPerRegion(inBounds, 5);
    return inBounds; // Full detail at zoom >= 5
  }

  /// Groups articles by rough region grid and takes [maxPerCell] per cell.
  List<MapArticleEntity> _limitPerRegion(
    List<MapArticleEntity> articles,
    int maxPerCell,
  ) {
    // 20° grid cells for rough spatial grouping.
    final buckets = <String, List<MapArticleEntity>>{};
    for (final a in articles) {
      final key = '${(a.lat / 20).floor()}_${(a.lng / 20).floor()}';
      buckets.putIfAbsent(key, () => []).add(a);
    }
    return buckets.values.expand((list) => list.take(maxPerCell)).toList();
  }
}
