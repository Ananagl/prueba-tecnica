import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app_clean_architecture/core/resources/data_state.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/user_preferences.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_preferences.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_approved_articles.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/article/remote/remote_article_event.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/article/remote/remote_article_state.dart';

class RemoteArticlesBloc
    extends Bloc<RemoteArticlesEvent, RemoteArticlesState> {
  final GetArticleUseCase _getArticleUseCase;
  final GetPreferencesUseCase _getPreferencesUseCase;
  final GetApprovedArticlesUseCase _getApprovedArticlesUseCase;

  RemoteArticlesBloc(
    this._getArticleUseCase,
    this._getPreferencesUseCase,
    this._getApprovedArticlesUseCase,
  ) : super(const RemoteArticlesLoading()) {
    on<GetArticles>(_onGetArticles);
    on<GetPersonalizedFeed>(_onGetPersonalizedFeed);
  }

  // ── Single category (manual chip selection) ───────────────────────────────

  Future<void> _onGetArticles(
    GetArticles event,
    Emitter<RemoteArticlesState> emit,
  ) async {
    emit(const RemoteArticlesLoading());
    final dataState = await _getArticleUseCase(params: event.category);

    if (dataState is DataSuccess && dataState.data != null) {
      final List<ArticleEntity> apiArticles = dataState.data!
          .map((a) => a.withCategory(event.category))
          .toList();

      // Fetch Firestore articles
      final firestoreArticles = await _getApprovedArticlesUseCase();
      final mappedFirestore = firestoreArticles
          .where(
            (f) =>
                f.category?.toLowerCase() == event.category.toLowerCase() ||
                event.category.toLowerCase() == 'general',
          )
          .map(
            (f) => ArticleEntity(
              title: f.title,
              description: f.description,
              content: f.content,
              author: f.author,
              urlToImage: f.thumbnailURL,
              publishedAt: f.publishedAt,
              category: f.category ?? event.category,
              url: f.sourceUrl,
            ),
          )
          .toList();

      final allArticles = [...mappedFirestore, ...apiArticles];

      emit(RemoteArticlesDone(allArticles));
    } else if (dataState is DataFailed) {
      emit(RemoteArticlesError(dataState.error!));
    }
  }

  // ── Personalized feed (home screen init) ─────────────────────────────────

  Future<void> _onGetPersonalizedFeed(
    GetPersonalizedFeed event,
    Emitter<RemoteArticlesState> emit,
  ) async {
    emit(const RemoteArticlesLoading());

    try {
      final prefs = await _getPreferencesUseCase();
      final categories = prefs.preferredCategories.isEmpty
          ? ['general']
          : prefs.preferredCategories;

      // Fetch all preferred categories in parallel
      final results = await Future.wait(
        categories.map((cat) => _getArticleUseCase(params: cat)),
      );

      // Merge + annotate with category
      final all = <ArticleEntity>[];
      for (int i = 0; i < categories.length; i++) {
        final result = results[i];
        if (result is DataSuccess && result.data != null) {
          for (final article in result.data!) {
            all.add(article.withCategory(categories[i]));
          }
        }
      }

      // Fetch ALL Firestore articles
      final firestoreArticles = await _getApprovedArticlesUseCase();
      final mappedFirestore = firestoreArticles
          .map(
            (f) => ArticleEntity(
              title: f.title,
              description: f.description,
              content: f.content,
              author: f.author,
              urlToImage: f.thumbnailURL,
              publishedAt: f.publishedAt,
              category: f.category ?? 'general',
              url: f.sourceUrl,
            ),
          )
          .toList();
      all.addAll(mappedFirestore);

      // Deduplicate by URL/Title (articles may appear in multiple categories)
      final seenUrls = <String>{};
      final seenTitles = <String>{};
      final deduped = all.where((a) {
        final isNewUrl = a.url == null || seenUrls.add(a.url!);
        final isNewTitle = a.title == null || seenTitles.add(a.title!);
        return isNewUrl && isNewTitle;
      }).toList();

      // Score and sort — preferred + recently-read categories bubble up
      deduped.sort((a, b) => _score(b, prefs).compareTo(_score(a, prefs)));

      if (deduped.isNotEmpty) {
        emit(RemoteArticlesDone(deduped));
      } else {
        // Fallback: empty list with no error
        emit(const RemoteArticlesDone([]));
      }
    } catch (e) {
      // Fall back to single general fetch
      final fallback = await _getArticleUseCase(params: 'general');
      if (fallback is DataSuccess && fallback.data!.isNotEmpty) {
        emit(RemoteArticlesDone(fallback.data!));
      } else if (fallback is DataFailed) {
        emit(RemoteArticlesError(fallback.error!));
      }
    }
  }

  // ── Scoring algorithm ─────────────────────────────────────────────────────

  /// score = categoryWeight × 0.7  +  recencyBonus × 0.3
  ///
  /// categoryWeight: 0.3 (not preferred) → 1.0 (selected) → 2.0 (frequently read)
  /// recencyBonus:   1.0 (just published) → 0.0 (48h+ old)
  double _score(ArticleEntity article, UserPreferencesEntity prefs) {
    final weight = prefs.categoryWeights[article.category] ?? 0.3;

    double recency = 0.5; // default when we can't parse date
    if (article.publishedAt != null && article.publishedAt!.isNotEmpty) {
      try {
        final published = DateTime.parse(article.publishedAt!);
        final hoursOld = DateTime.now().difference(published).inHours;
        recency = 1.0 - (hoursOld / 48.0).clamp(0.0, 1.0);
      } catch (_) {}
    }

    return weight * 0.7 + recency * 0.3;
  }
}
