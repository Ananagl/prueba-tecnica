// Floor disabled — win32 5.x / Dart 3.7 incompatibility.
// Restore to original when floor is re-added to pubspec.yaml:
//
// import 'package:floor/floor.dart';
// import 'package:news_app_clean_architecture/features/daily_news/data/data_sources/local/DAO/article_dao.dart';
// import '../../models/article.dart';
// import 'package:sqflite/sqflite.dart' as sqflite;
// import 'dart:async';
// part 'app_database.g.dart';
//
// @Database(version: 1, entities: [ArticleModel])
// abstract class AppDatabase extends FloorDatabase {
//   ArticleDao get articleDAO;
// }

import 'package:news_app_clean_architecture/features/daily_news/data/data_sources/local/DAO/article_dao.dart';

/// Stub — floor disabled.
class AppDatabase {
  final ArticleDao articleDAO = ArticleDao();
}