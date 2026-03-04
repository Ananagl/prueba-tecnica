import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import 'package:news_app_clean_architecture/core/constants/constants.dart';

// ─── Summary feature ─────────────────────────────────────────────────────────
import 'package:news_app_clean_architecture/features/daily_news/data/data_sources/remote/summary_remote_data_source.dart';
import 'package:news_app_clean_architecture/features/daily_news/data/repository/summary_repository_impl.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/summary_repository.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/summarize_article_usecase.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/summary/summary_bloc.dart';

// ─── Auth feature ─────────────────────────────────────────────────────────────
import 'package:news_app_clean_architecture/features/auth/data/data_sources/auth_data_source.dart';
import 'package:news_app_clean_architecture/features/auth/data/repository/auth_repository_impl.dart';
import 'package:news_app_clean_architecture/features/auth/domain/repository/auth_repository.dart';
import 'package:news_app_clean_architecture/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:news_app_clean_architecture/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:news_app_clean_architecture/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:news_app_clean_architecture/features/auth/domain/usecases/sign_up_usecase.dart';
import 'package:news_app_clean_architecture/features/auth/presentation/bloc/auth_bloc.dart';

// ─── Daily-news feature ───────────────────────────────────────────────────────
import 'package:news_app_clean_architecture/features/daily_news/data/data_sources/local/user_preferences_data_source.dart';
import 'package:news_app_clean_architecture/features/daily_news/data/data_sources/remote/firestore_article_data_source.dart';
import 'package:news_app_clean_architecture/features/daily_news/data/data_sources/remote/news_api_service.dart';
import 'package:news_app_clean_architecture/features/daily_news/data/repository/article_repository_impl.dart';
import 'package:news_app_clean_architecture/features/daily_news/data/repository/firestore_article_repository_impl.dart';
import 'package:news_app_clean_architecture/features/daily_news/data/repository/user_preferences_repository_impl.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/article_repository.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/firestore_article_repository.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/user_preferences_repository.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/complete_onboarding_usecase.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/delete_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_approved_articles.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_my_articles.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_preferences.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_saved_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/record_article_read_usecase.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/remove_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/save_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/save_preferences.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/upload_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/article/local/local_article_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/article/remote/remote_article_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/journalist/journalist_bloc.dart';

// ─── Local News feature ───────────────────────────────────────────────────────
import 'package:news_app_clean_architecture/features/local_news/data/data_sources/geo_article_data_source.dart';
import 'package:news_app_clean_architecture/features/local_news/data/data_sources/location_data_source.dart';
import 'package:news_app_clean_architecture/features/local_news/data/repository/geo_article_repository_impl.dart';
import 'package:news_app_clean_architecture/features/local_news/data/repository/location_repository_impl.dart';
import 'package:news_app_clean_architecture/features/local_news/data/services/geo_enrichment_service.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/repository/geo_article_repository.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/repository/location_repository.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/usecases/extract_article_location_usecase.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/usecases/get_current_location_usecase.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/usecases/get_heatmap_data_usecase.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/usecases/get_nearby_articles_usecase.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/usecases/save_geo_article_usecase.dart';
import 'package:news_app_clean_architecture/features/local_news/presentation/bloc/local_news_bloc.dart';
import 'package:news_app_clean_architecture/features/local_news/presentation/pages/heatmap_screen.dart';

final sl = GetIt.instance;

Future<void> initializeDependencies() async {
  // ─── Firebase SDK singletons (explicit types — GetIt cannot infer platform types) ──
  sl.registerSingleton<FirebaseAuth>(FirebaseAuth.instance);
  sl.registerSingleton<FirebaseFirestore>(FirebaseFirestore.instance);
  sl.registerSingleton<FirebaseStorage>(FirebaseStorage.instance);

  // ─── Networking ───────────────────────────────────────────────────────────
  sl.registerSingleton<Dio>(Dio());
  sl.registerSingleton<NewsApiService>(NewsApiService(sl<Dio>()));

  // ─── Data Sources ─────────────────────────────────────────────────────────
  sl.registerSingleton<AuthDataSource>(
    AuthDataSourceImpl(sl<FirebaseAuth>()),
  );
  sl.registerSingleton<UserPreferencesDataSource>(
    UserPreferencesDataSourceImpl(),
  );
  sl.registerSingleton<FirestoreArticleDataSource>(
    FirestoreArticleDataSourceImpl(sl<FirebaseFirestore>(), sl<FirebaseStorage>()),
  );

  // ─── Repositories ─────────────────────────────────────────────────────────
  sl.registerSingleton<AuthRepository>(
    AuthRepositoryImpl(sl<AuthDataSource>()),
  );
  sl.registerSingleton<ArticleRepository>(
    ArticleRepositoryImpl(sl<NewsApiService>()),
  );
  sl.registerSingleton<FirestoreArticleRepository>(
    FirestoreArticleRepositoryImpl(sl<FirestoreArticleDataSource>()),
  );
  sl.registerSingleton<UserPreferencesRepository>(
    UserPreferencesRepositoryImpl(sl<UserPreferencesDataSource>()),
  );

  // ─── Use Cases — Auth ─────────────────────────────────────────────────────
  sl.registerSingleton<SignInUseCase>(SignInUseCase(sl<AuthRepository>()));
  sl.registerSingleton<SignUpUseCase>(SignUpUseCase(sl<AuthRepository>()));
  sl.registerSingleton<SignOutUseCase>(SignOutUseCase(sl<AuthRepository>()));
  sl.registerSingleton<GetCurrentUserUseCase>(
    GetCurrentUserUseCase(sl<AuthRepository>()),
  );

  // ─── Use Cases — News API ─────────────────────────────────────────────────
  sl.registerSingleton<GetArticleUseCase>(
    GetArticleUseCase(sl<ArticleRepository>()),
  );
  sl.registerSingleton<GetPreferencesUseCase>(
    GetPreferencesUseCase(sl<UserPreferencesRepository>()),
  );
  sl.registerSingleton<SavePreferencesUseCase>(
    SavePreferencesUseCase(sl<UserPreferencesRepository>()),
  );
  sl.registerSingleton<CompleteOnboardingUseCase>(
    CompleteOnboardingUseCase(sl<UserPreferencesRepository>()),
  );
  sl.registerSingleton<RecordArticleReadUseCase>(
    RecordArticleReadUseCase(sl<UserPreferencesRepository>()),
  );

  // ─── Use Cases — Summarization ──────────────────────────────────────────
  sl.registerSingleton<SummaryRemoteDataSource>(
    SummaryRemoteDataSource(sl<GenerativeModel>()),
  );
  sl.registerSingleton<SummaryRepository>(
    SummaryRepositoryImpl(sl<SummaryRemoteDataSource>()),
  );
  sl.registerSingleton<SummarizeArticleUseCase>(
    SummarizeArticleUseCase(sl<SummaryRepository>()),
  );

  // ─── Use Cases — Local saved articles ────────────────────────────────────
  sl.registerSingleton<GetSavedArticleUseCase>(
    GetSavedArticleUseCase(sl<ArticleRepository>()),
  );
  sl.registerSingleton<SaveArticleUseCase>(
    SaveArticleUseCase(sl<ArticleRepository>()),
  );
  sl.registerSingleton<RemoveArticleUseCase>(
    RemoveArticleUseCase(sl<ArticleRepository>()),
  );

  // ─── Use Cases — Journalist (Firestore) ──────────────────────────────────
  sl.registerSingleton<UploadArticleUseCase>(
    UploadArticleUseCase(sl<FirestoreArticleRepository>()),
  );
  sl.registerSingleton<GetApprovedArticlesUseCase>(
    GetApprovedArticlesUseCase(sl<FirestoreArticleRepository>()),
  );
  sl.registerSingleton<GetMyArticlesUseCase>(
    GetMyArticlesUseCase(sl<FirestoreArticleRepository>()),
  );
  sl.registerSingleton<DeleteArticleUseCase>(
    DeleteArticleUseCase(sl<FirestoreArticleRepository>()),
  );

  // ─── BLoCs (factory — new instance per injection) ─────────────────────────
  sl.registerFactory<AuthBloc>(
    () => AuthBloc(
      sl<SignInUseCase>(),
      sl<SignUpUseCase>(),
      sl<SignOutUseCase>(),
      sl<GetCurrentUserUseCase>(),
      needsOnboarding: () async {
        // Returns true when the user HAS NOT completed onboarding.
        // Inverted so the callback name reads naturally at the call site.
        return !(await sl<UserPreferencesRepository>().isOnboardingComplete());
      },
    ),
  );
  sl.registerFactory<RemoteArticlesBloc>(
    () => RemoteArticlesBloc(
      sl<GetArticleUseCase>(),
      sl<GetPreferencesUseCase>(),
    ),
  );
  sl.registerFactory<LocalArticleBloc>(
    () => LocalArticleBloc(
      sl<GetSavedArticleUseCase>(),
      sl<SaveArticleUseCase>(),
      sl<RemoveArticleUseCase>(),
    ),
  );
  sl.registerFactory<JournalistBloc>(
    () => JournalistBloc(
      sl<UploadArticleUseCase>(),
      sl<GetMyArticlesUseCase>(),
      sl<DeleteArticleUseCase>(),
      sl<GetApprovedArticlesUseCase>(),
    ),
  );

  sl.registerFactory<SummaryBloc>(
    () => SummaryBloc(sl<SummarizeArticleUseCase>()),
  );

  // ─── Local News feature ────────────────────────────────────────────────────
  // Infrastructure
  sl.registerSingleton<GenerativeModel>(
    GenerativeModel(model: 'gemini-1.5-flash', apiKey: geminiApiKey),
  );
  sl.registerSingleton<http.Client>(http.Client());

  // Data Sources
  sl.registerSingleton<LocationDataSource>(
    LocationDataSourceImpl(
      gemini: sl<GenerativeModel>(),
      httpClient: sl<http.Client>(),
    ),
  );
  sl.registerSingleton<GeoArticleDataSource>(
    GeoArticleDataSourceImpl(sl<FirebaseFirestore>()),
  );

  // Repositories
  sl.registerSingleton<LocationRepository>(
    LocationRepositoryImpl(sl<LocationDataSource>()),
  );
  sl.registerSingleton<GeoArticleRepository>(
    GeoArticleRepositoryImpl(sl<GeoArticleDataSource>()),
  );

  // Use Cases
  sl.registerSingleton<GetCurrentLocationUseCase>(
    GetCurrentLocationUseCase(sl<LocationRepository>()),
  );
  sl.registerSingleton<ExtractArticleLocationUseCase>(
    ExtractArticleLocationUseCase(sl<LocationRepository>()),
  );
  sl.registerSingleton<GetNearbyArticlesUseCase>(
    GetNearbyArticlesUseCase(sl<GeoArticleRepository>()),
  );
  sl.registerSingleton<GetHeatmapDataUseCase>(
    GetHeatmapDataUseCase(sl<GeoArticleRepository>()),
  );
  sl.registerSingleton<SaveGeoArticleUseCase>(
    SaveGeoArticleUseCase(sl<GeoArticleRepository>()),
  );

  // Enrichment service (singleton so in-memory dedup cache persists across screens)
  sl.registerSingleton<GeoEnrichmentService>(
    GeoEnrichmentService(
      getArticle: sl<GetArticleUseCase>(),
      locationRepository: sl<LocationRepository>(),
      saveGeoArticle: sl<SaveGeoArticleUseCase>(),
    ),
  );

  // BLoCs (factories — new instance per screen)
  sl.registerFactory<LocalNewsBloc>(
    () => LocalNewsBloc(
      sl<GetCurrentLocationUseCase>(),
      sl<GetNearbyArticlesUseCase>(),
      sl<GeoEnrichmentService>(),
    ),
  );
  sl.registerFactory<HeatmapBlocImpl>(
    () => HeatmapBlocImpl(
      sl<GetHeatmapDataUseCase>().call,
      sl<GeoEnrichmentService>(),
    ),
  );
}