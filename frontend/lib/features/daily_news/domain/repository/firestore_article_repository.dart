import 'dart:io';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/firestore_article.dart';

/// Abstract repository for journalist-uploaded articles backed by Firestore.
/// Implemented by [FirestoreArticleRepositoryImpl] in the data layer.
abstract class FirestoreArticleRepository {
  /// Upload a new journalist article with optional [thumbnailFile].
  Future<void> uploadArticle(
    FirestoreArticleEntity article,
    File? thumbnailFile,
  );

  /// Get all approved articles from Firestore (community feed).
  Future<List<FirestoreArticleEntity>> getApprovedArticles();

  /// Get all articles authored by [authorUid].
  Future<List<FirestoreArticleEntity>> getMyArticles(String authorUid);

  /// Delete an article by its Firestore document ID.
  Future<void> deleteArticle(String firestoreId);

  // ── Drafts ──────────────────────────────────────────────────────────────────

  /// Save a new draft for the given user. Returns the new Firestore doc ID.
  Future<String> saveDraft(
    String uid,
    FirestoreArticleEntity article,
    File? thumbnailFile,
  );

  /// Update an existing draft by its Firestore document ID.
  Future<void> updateDraft(
    String draftId,
    String uid,
    FirestoreArticleEntity article,
    File? thumbnailFile,
  );

  /// Get all drafts for the given user.
  Future<List<FirestoreArticleEntity>> getDrafts(String uid);

  /// Delete a draft by its Firestore document ID.
  Future<void> deleteDraft(String uid, String draftId);
}
