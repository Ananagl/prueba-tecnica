import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app_clean_architecture/features/local_news/data/services/geo_enrichment_service.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/repository/location_repository.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/usecases/get_current_location_usecase.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/usecases/get_nearby_articles_usecase.dart';
import 'package:news_app_clean_architecture/features/local_news/presentation/bloc/local_news_event.dart';
import 'package:news_app_clean_architecture/features/local_news/presentation/bloc/local_news_state.dart';

class LocalNewsBloc extends Bloc<LocalNewsEvent, LocalNewsState> {
  final GetCurrentLocationUseCase _getCurrentLocation;
  final GetNearbyArticlesUseCase _getNearbyArticles;
  final GeoEnrichmentService _enrichment;

  LocalNewsBloc(
    this._getCurrentLocation,
    this._getNearbyArticles,
    this._enrichment,
  ) : super(const LocalNewsInitial()) {
    on<LoadLocalNewsEvent>(_onLoad);
    on<ChangeRadiusEvent>(_onChangeRadius);
  }

  Future<void> _onLoad(
      LoadLocalNewsEvent event, Emitter<LocalNewsState> emit) async {
    emit(const LocalNewsLoading(progress: 0.1, statusMessage: 'Getting your location…'));

    try {
      final location = await _getCurrentLocation();

      emit(const LocalNewsLoading(
          progress: 0.35,
          statusMessage: 'Tagging news with locations via AI…'));

      // Run enrichment in background — populate article_geo from NewsAPI
      _enrichment.enrich(batchSize: 20).ignore();

      emit(const LocalNewsLoading(
          progress: 0.7, statusMessage: 'Finding nearby articles…'));

      final articles = await _getNearbyArticles(
        params: NearbyArticlesParams(
          lat: location.lat,
          lng: location.lng,
          radiusKm: event.radiusKm,
        ),
      );

      emit(LocalNewsLoaded(
        articles: articles,
        userLocation: location,
        radiusKm: event.radiusKm,
      ));
    } on LocationPermissionDeniedException {
      emit(const LocationPermissionDeniedState());
    } catch (e) {
      emit(LocalNewsError(e.toString()));
    }
  }

  Future<void> _onChangeRadius(
      ChangeRadiusEvent event, Emitter<LocalNewsState> emit) async {
    final current = state;
    if (current is! LocalNewsLoaded) return;

    emit(const LocalNewsLoading(
        progress: 0.5, statusMessage: 'Updating radius…'));
    try {
      final articles = await _getNearbyArticles(
        params: NearbyArticlesParams(
          lat: current.userLocation.lat,
          lng: current.userLocation.lng,
          radiusKm: event.radiusKm,
        ),
      );
      emit(LocalNewsLoaded(
        articles: articles,
        userLocation: current.userLocation,
        radiusKm: event.radiusKm,
      ));
    } catch (e) {
      emit(LocalNewsError(e.toString()));
    }
  }
}
