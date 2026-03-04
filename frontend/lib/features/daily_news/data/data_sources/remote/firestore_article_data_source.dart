import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:news_app_clean_architecture/core/constants/constants.dart';
import 'package:news_app_clean_architecture/features/daily_news/data/models/firestore_article.dart';

/// [Architecture rule 1.2.3] ONLY place to connect with Firestore and Firebase Storage.
/// [Architecture rule 1.2.4] ONLY place to import Firebase providers.
abstract class FirestoreArticleDataSource {
  Future<void> uploadArticle(FirestoreArticleModel model, File? thumbnailFile);
  Future<List<FirestoreArticleModel>> getApprovedArticles();
  Future<List<FirestoreArticleModel>> getMyArticles(String authorUid);
  Future<void> deleteArticle(String firestoreId);
}

class FirestoreArticleDataSourceImpl implements FirestoreArticleDataSource {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  const FirestoreArticleDataSourceImpl(this._firestore, this._storage);

  @override
  Future<void> uploadArticle(
      FirestoreArticleModel model, File? thumbnailFile) async {
    String thumbnailURL = '';

    if (thumbnailFile != null) {
      thumbnailURL = await _uploadThumbnail(thumbnailFile, model.authorUid!);
    }

    final articleWithThumbnail = FirestoreArticleModel(
      title: model.title,
      description: model.description,
      content: model.content,
      author: model.author,
      authorUid: model.authorUid,
      category: model.category,
      thumbnailURL: thumbnailURL,
      sourceUrl: model.sourceUrl,
      isApproved: true,
      likeCount: 0,
    );

    await _firestore
        .collection(kArticlesCollection)
        .add(articleWithThumbnail.toFirestoreMap());
  }

  Future<String> _uploadThumbnail(File file, String authorUid) async {
    final filename =
        '${authorUid}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = _storage.ref('$kArticleThumbnailPath/$filename');
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  @override
  Future<List<FirestoreArticleModel>> getApprovedArticles() async {
    final snapshot = await _firestore
        .collection(kArticlesCollection)
        .where('isApproved', isEqualTo: true)
        // NOTE: Sorting is done client-side to avoid a Firestore composite index
        // on (isApproved + publishedAt). Add the index via firestore.indexes.json
        // if the collection grows large enough to warrant it.
        .get();

    final results = snapshot.docs
        .map((doc) => FirestoreArticleModel.fromRawData(doc))
        .toList();

    results.sort((a, b) =>
        (b.publishedAt ?? '').compareTo(a.publishedAt ?? ''));

    return results;
  }

  @override
  Future<List<FirestoreArticleModel>> getMyArticles(String authorUid) async {
    final snapshot = await _firestore
        .collection(kArticlesCollection)
        .where('authorUid', isEqualTo: authorUid)
        // NOTE: Same as above — sorting client-side avoids a composite index.
        .get();

    final results = snapshot.docs
        .map((doc) => FirestoreArticleModel.fromRawData(doc))
        .toList();

    results.sort((a, b) =>
        (b.publishedAt ?? '').compareTo(a.publishedAt ?? ''));

    return results;
  }

  @override
  Future<void> deleteArticle(String firestoreId) async {
    await _firestore
        .collection(kArticlesCollection)
        .doc(firestoreId)
        .delete();
  }
}
