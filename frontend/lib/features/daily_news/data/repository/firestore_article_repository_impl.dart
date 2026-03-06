import 'dart:io';
import 'package:news_app_clean_architecture/features/daily_news/data/data_sources/remote/draft_data_source.dart';
import 'package:news_app_clean_architecture/features/daily_news/data/data_sources/remote/firestore_article_data_source.dart';
import 'package:news_app_clean_architecture/features/daily_news/data/models/firestore_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/firestore_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/firestore_article_repository.dart';

/// [Architecture rule 1.4.1] Named {RepositoryInterface}Impl
/// [Architecture rule 1.4.4] Only place to import data_sources.
class FirestoreArticleRepositoryImpl implements FirestoreArticleRepository {
  final FirestoreArticleDataSource _dataSource;
  final DraftDataSource _draftDataSource;

  const FirestoreArticleRepositoryImpl(this._dataSource, this._draftDataSource);

  // ── Published articles ────────────────────────────────────────────────────

  @override
  Future<void> uploadArticle(
    FirestoreArticleEntity article,
    File? thumbnailFile,
  ) {
    return _dataSource.uploadArticle(_toModel(article), thumbnailFile);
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

  // ── Drafts ────────────────────────────────────────────────────────────────

  @override
  Future<String> saveDraft(
    String uid,
    FirestoreArticleEntity article,
    File? thumbnailFile,
  ) {
    return _draftDataSource.saveDraft(uid, _toModel(article), thumbnailFile);
  }

  @override
  Future<void> updateDraft(
    String draftId,
    String uid,
    FirestoreArticleEntity article,
    File? thumbnailFile,
  ) {
    return _draftDataSource.updateDraft(
      draftId,
      uid,
      _toModel(article),
      thumbnailFile,
    );
  }

  @override
  Future<List<FirestoreArticleEntity>> getDrafts(String uid) async {
    final models = await _draftDataSource.getDrafts(uid);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> deleteDraft(String uid, String draftId) {
    return _draftDataSource.deleteDraft(uid, draftId);
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  FirestoreArticleModel _toModel(FirestoreArticleEntity article) {
    return FirestoreArticleModel(
      firestoreId: article.firestoreId,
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
    );
  }
}
