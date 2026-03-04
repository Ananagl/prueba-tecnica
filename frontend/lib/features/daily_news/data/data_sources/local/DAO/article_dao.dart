// Floor disabled — win32 5.x / Dart 3.7 incompatibility.
// Restore to original when floor is re-added to pubspec.yaml:
//
// import 'package:floor/floor.dart';
// import 'package:news_app_clean_architecture/features/daily_news/data/models/article.dart';
//
// @dao
// abstract class ArticleDao {
//   @Insert()
//   Future<void> insertArticle(ArticleModel article);
//   @delete
//   Future<void> deleteArticle(ArticleModel articleModel);
//   @Query('SELECT * FROM article')
//   Future<List<ArticleModel>> getArticles();
// }

import 'package:news_app_clean_architecture/features/daily_news/data/models/article.dart';

/// Stub — floor disabled.
class ArticleDao {
  Future<void> insertArticle(ArticleModel article) async {}
  Future<void> deleteArticle(ArticleModel article) async {}
  Future<List<ArticleModel>> getArticles() async => [];
}