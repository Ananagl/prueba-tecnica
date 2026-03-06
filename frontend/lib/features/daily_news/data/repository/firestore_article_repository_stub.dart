import 'dart:io';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/firestore_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/firestore_article_repository.dart';

/// No-op stub used while Firebase is not yet configured.
/// Satisfies the [FirestoreArticleRepository] contract so all dependent
/// use-cases and blocs can be registered — screens simply show empty states.
///
/// [Architecture rule 1.4.1] Named as {Interface}Stub (impl variant for stubs).
/// [Architecture rule 1.4.2] Implements abstract class in domain/repository.
class FirestoreArticleRepositoryStub implements FirestoreArticleRepository {
  @override
  Future<void> uploadArticle(
    FirestoreArticleEntity article,
    File? thumbnailFile,
  ) async {}

  @override
  Future<List<FirestoreArticleEntity>> getApprovedArticles() async => [];

  @override
  Future<List<FirestoreArticleEntity>> getMyArticles(String authorUid) async =>
      [];

  @override
  Future<void> deleteArticle(String firestoreId) async {}

  @override
  Future<String> saveDraft(
    String uid,
    FirestoreArticleEntity article,
    File? thumbnailFile,
  ) async => '';

  @override
  Future<void> updateDraft(
    String draftId,
    String uid,
    FirestoreArticleEntity article,
    File? thumbnailFile,
  ) async {}

  @override
  Future<List<FirestoreArticleEntity>> getDrafts(String uid) async => [];

  @override
  Future<void> deleteDraft(String uid, String draftId) async {}
}
