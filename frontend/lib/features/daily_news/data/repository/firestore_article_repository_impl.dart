import 'dart:io';
import 'package:news_app_clean_architecture/features/daily_news/data/data_sources/remote/firestore_article_data_source.dart';
import 'package:news_app_clean_architecture/features/daily_news/data/models/firestore_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/firestore_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/firestore_article_repository.dart';

/// [Architecture rule 1.4.1] Named {RepositoryInterface}Impl
/// [Architecture rule 1.4.4] Only place to import data_sources.
class FirestoreArticleRepositoryImpl implements FirestoreArticleRepository {
  final FirestoreArticleDataSource _dataSource;
  const FirestoreArticleRepositoryImpl(this._dataSource);

  @override
  Future<void> uploadArticle(
      FirestoreArticleEntity article, File? thumbnailFile) {
    return _dataSource.uploadArticle(
      FirestoreArticleModel(
        title: article.title,
        description: article.description,
        content: article.content,
        author: article.author,
        authorUid: article.authorUid,
        category: article.category,
        thumbnailURL: article.thumbnailURL,
        sourceUrl: article.sourceUrl,
        isApproved: article.isApproved,
        likeCount: article.likeCount,
      ),
      thumbnailFile,
    );
  }

  @override
  Future<List<FirestoreArticleEntity>> getApprovedArticles() async {
    final models = await _dataSource.getApprovedArticles();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<FirestoreArticleEntity>> getMyArticles(String authorUid) async {
    final models = await _dataSource.getMyArticles(authorUid);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> deleteArticle(String firestoreId) {
    return _dataSource.deleteArticle(firestoreId);
  }
}
