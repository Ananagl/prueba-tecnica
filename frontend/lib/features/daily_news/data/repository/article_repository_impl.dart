import 'dart:io';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:news_app_clean_architecture/core/constants/constants.dart';
import 'package:news_app_clean_architecture/features/daily_news/data/data_sources/remote/saved_article_data_source.dart';
import 'package:news_app_clean_architecture/features/daily_news/data/models/article.dart';
import 'package:news_app_clean_architecture/core/resources/data_state.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/article_repository.dart';
import '../data_sources/remote/news_api_service.dart';

class ArticleRepositoryImpl implements ArticleRepository {
  final NewsApiService _newsApiService;
  final SavedArticleDataSource _savedArticleDataSource;
  final FirebaseAuth _firebaseAuth;

  ArticleRepositoryImpl(
    this._newsApiService,
    this._savedArticleDataSource,
    this._firebaseAuth,
  );

  /// Returns the UID of the currently authenticated user.
  String get _uid => _firebaseAuth.currentUser!.uid;

  @override
  Future<DataState<List<ArticleModel>>> getNewsArticles({
    String category = 'general',
  }) async {
    try {
      final httpResponse = await _newsApiService.getNewsArticles(
        apiKey: newsAPIKey,
        country: countryQuery,
        category: category,
        pageSize: 50,
      );

      if (httpResponse.response.statusCode == HttpStatus.ok) {
        return DataSuccess(httpResponse.data);
      } else {
        return DataFailed(
          DioException(
            error: httpResponse.response.statusMessage,
            response: httpResponse.response,
            type: DioExceptionType.badResponse,
            requestOptions: httpResponse.response.requestOptions,
          ),
        );
      }
    } on DioException catch (e) {
      return DataFailed(e);
    }
  }

  @override
  Future<List<ArticleModel>> getSavedArticles() async {
    return _savedArticleDataSource.getSavedArticles(_uid);
  }

  @override
  Future<void> saveArticle(ArticleEntity article) async {
    await _savedArticleDataSource.saveArticle(
      _uid,
      ArticleModel.fromEntity(article),
    );
  }

  @override
  Future<void> removeArticle(ArticleEntity article) async {
    await _savedArticleDataSource.removeArticle(_uid, article);
  }
}
