import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:news_app_clean_architecture/core/constants/constants.dart';
import 'package:news_app_clean_architecture/features/daily_news/data/models/firestore_article.dart';

/// [Architecture rule 1.2.3] ONLY place to connect with Firestore for drafts.
/// [Architecture rule 1.2.4] ONLY place to import Firebase providers.
abstract class DraftDataSource {
  Future<String> saveDraft(
    String uid,
    FirestoreArticleModel draft,
    File? thumbnailFile,
  );
  Future<void> updateDraft(
    String draftId,
    String uid,
    FirestoreArticleModel draft,
    File? thumbnailFile,
  );
  Future<List<FirestoreArticleModel>> getDrafts(String uid);
  Future<void> deleteDraft(String uid, String draftId);
}

class DraftDataSourceImpl implements DraftDataSource {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  const DraftDataSourceImpl(this._firestore, this._storage);

  /// Reference to the per-user drafts subcollection.
  CollectionReference<Map<String, dynamic>> _draftsCollection(String uid) =>
      _firestore
          .collection(kUsersCollection)
          .doc(uid)
          .collection(kDraftsSubcollection);

  Future<String> _uploadThumbnail(File file, String uid) async {
    final filename =
        '${uid}_draft_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = _storage.ref('$kArticleThumbnailPath/$filename');
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  @override
  Future<String> saveDraft(
    String uid,
    FirestoreArticleModel draft,
    File? thumbnailFile,
  ) async {
    String thumbnailURL = draft.thumbnailURL ?? '';

    if (thumbnailFile != null) {
      thumbnailURL = await _uploadThumbnail(thumbnailFile, uid);
    }

    final draftWithThumbnail = FirestoreArticleModel(
      title: draft.title,
      description: draft.description,
      content: draft.content,
      author: draft.author,
      authorUid: draft.authorUid,
      category: draft.category,
      thumbnailURL: thumbnailURL,
      sourceUrl: draft.sourceUrl,
      isApproved: draft.isApproved,
      likeCount: draft.likeCount,
    );

    final docRef = await _draftsCollection(
      uid,
    ).add(draftWithThumbnail.toFirestoreMap());
    return docRef.id;
  }

  @override
  Future<void> updateDraft(
    String draftId,
    String uid,
    FirestoreArticleModel draft,
    File? thumbnailFile,
  ) async {
    String thumbnailURL = draft.thumbnailURL ?? '';

    if (thumbnailFile != null) {
      thumbnailURL = await _uploadThumbnail(thumbnailFile, uid);
    }

    final draftWithThumbnail = FirestoreArticleModel(
      title: draft.title,
      description: draft.description,
      content: draft.content,
      author: draft.author,
      authorUid: draft.authorUid,
      category: draft.category,
      thumbnailURL: thumbnailURL,
      sourceUrl: draft.sourceUrl,
      isApproved: draft.isApproved,
      likeCount: draft.likeCount,
    );

    await _draftsCollection(
      uid,
    ).doc(draftId).update(draftWithThumbnail.toFirestoreMap());
  }

  @override
  Future<List<FirestoreArticleModel>> getDrafts(String uid) async {
    final snapshot = await _draftsCollection(
      uid,
    ).orderBy('publishedAt', descending: true).get();

    return snapshot.docs
        .map((doc) => FirestoreArticleModel.fromRawData(doc))
        .toList();
  }

  @override
  Future<void> deleteDraft(String uid, String draftId) async {
    await _draftsCollection(uid).doc(draftId).delete();
  }
}
