import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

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
import 'package:news_app_clean_architecture/features/daily_news/data/data_sources/remote/saved_article_data_source.dart';
import 'package:news_app_clean_architecture/features/daily_news/data/data_sources/remote/draft_data_source.dart';
import 'package:news_app_clean_architecture/features/daily_news/data/repository/article_repository_impl.dart';
import 'package:news_app_clean_architecture/features/daily_news/data/repository/firestore_article_repository_impl.dart';
import 'package:news_app_clean_architecture/features/daily_news/data/repository/user_preferences_repository_impl.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/article_repository.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/firestore_article_repository.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/user_preferences_repository.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/complete_onboarding_usecase.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/delete_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/delete_draft.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_approved_articles.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_drafts.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_my_articles.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_preferences.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_saved_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/record_article_read_usecase.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/remove_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/save_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/save_draft.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/save_preferences.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/update_draft.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/upload_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/article/local/local_article_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/article/remote/remote_article_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/journalist/journalist_bloc.dart';

// ─── Map / Heatmap feature ───────────────────────────────────────────────────
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/extract_locations_usecase.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/map/map_bloc.dart';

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
  sl.registerSingleton<AuthDataSource>(AuthDataSourceImpl(sl<FirebaseAuth>()));
  sl.registerSingleton<UserPreferencesDataSource>(
    UserPreferencesDataSourceImpl(),
  );
  sl.registerSingleton<FirestoreArticleDataSource>(
    FirestoreArticleDataSourceImpl(
      sl<FirebaseFirestore>(),
      sl<FirebaseStorage>(),
    ),
  );
  sl.registerSingleton<SavedArticleDataSource>(
    SavedArticleDataSourceImpl(sl<FirebaseFirestore>()),
  );
  sl.registerSingleton<DraftDataSource>(
    DraftDataSourceImpl(sl<FirebaseFirestore>(), sl<FirebaseStorage>()),
  );

  // ─── Repositories ─────────────────────────────────────────────────────────
  sl.registerSingleton<AuthRepository>(
    AuthRepositoryImpl(sl<AuthDataSource>()),
  );
  sl.registerSingleton<ArticleRepository>(
    ArticleRepositoryImpl(
      sl<NewsApiService>(),
      sl<SavedArticleDataSource>(),
      sl<FirebaseAuth>(),
    ),
  );
  sl.registerSingleton<FirestoreArticleRepository>(
    FirestoreArticleRepositoryImpl(
      sl<FirestoreArticleDataSource>(),
      sl<DraftDataSource>(),
    ),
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

  // ─── Use Cases — Drafts ──────────────────────────────────────────────────
  sl.registerSingleton<SaveDraftUseCase>(
    SaveDraftUseCase(sl<FirestoreArticleRepository>()),
  );
  sl.registerSingleton<UpdateDraftUseCase>(
    UpdateDraftUseCase(sl<FirestoreArticleRepository>()),
  );
  sl.registerSingleton<GetDraftsUseCase>(
    GetDraftsUseCase(sl<FirestoreArticleRepository>()),
  );
  sl.registerSingleton<DeleteDraftUseCase>(
    DeleteDraftUseCase(sl<FirestoreArticleRepository>()),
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
      sl<GetApprovedArticlesUseCase>(),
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
      sl<SaveDraftUseCase>(),
      sl<UpdateDraftUseCase>(),
      sl<GetDraftsUseCase>(),
      sl<DeleteDraftUseCase>(),
    ),
  );

  // ─── Map / Heatmap feature ──────────────────────────────────────────────────
  sl.registerSingleton<http.Client>(http.Client());

  // ─── Summarization ──────────────────────────────────────────────────────────
  sl.registerSingleton<SummaryRemoteDataSource>(
    SummaryRemoteDataSource(sl<http.Client>()),
  );
  sl.registerSingleton<SummaryRepository>(
    SummaryRepositoryImpl(sl<SummaryRemoteDataSource>()),
  );
  sl.registerSingleton<SummarizeArticleUseCase>(
    SummarizeArticleUseCase(sl<SummaryRepository>()),
  );
  sl.registerFactory<SummaryBloc>(
    () => SummaryBloc(sl<SummarizeArticleUseCase>()),
  );

  // ─── Map use cases & BLoC ───────────────────────────────────────────────────
  sl.registerSingleton<ExtractLocationsUseCase>(
    const ExtractLocationsUseCase(),
  );
  sl.registerFactory<MapBloc>(() => MapBloc(sl<ExtractLocationsUseCase>()));
}
