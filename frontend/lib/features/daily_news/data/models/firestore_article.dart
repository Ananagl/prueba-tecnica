import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/firestore_article.dart';

/// Firestore data model for journalist-authored articles.
/// [Architecture rule 1.3]: Extends entity, has fromRawData and toEntity.
class FirestoreArticleModel extends FirestoreArticleEntity {
  const FirestoreArticleModel({
    String? firestoreId,
    String? title,
    String? description,
    String? content,
    String? author,
    String? authorUid,
    String? category,
    String? publishedAt,
    String? thumbnailURL,
    String? sourceUrl,
    bool isApproved = true,
    int likeCount = 0,
  }) : super(
          firestoreId: firestoreId,
          title: title,
          description: description,
          content: content,
          author: author,
          authorUid: authorUid,
          category: category,
          publishedAt: publishedAt,
          thumbnailURL: thumbnailURL,
          sourceUrl: sourceUrl,
          isApproved: isApproved,
          likeCount: likeCount,
        );

  /// Converts a Firestore document snapshot to a [FirestoreArticleModel].
  factory FirestoreArticleModel.fromRawData(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return FirestoreArticleModel(
      firestoreId: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      content: data['content'] as String? ?? '',
      author: data['author'] as String? ?? '',
      authorUid: data['authorUid'] as String? ?? '',
      category: data['category'] as String? ?? 'general',
      publishedAt: (data['publishedAt'] as Timestamp?)?.toDate().toIso8601String() ?? '',
      thumbnailURL: data['thumbnailURL'] as String? ?? '',
      sourceUrl: data['sourceUrl'] as String? ?? '',
      isApproved: data['isApproved'] as bool? ?? true,
      likeCount: data['likeCount'] as int? ?? 0,
    );
  }

  /// Converts this model to a Firestore-compatible map for upload.
  Map<String, dynamic> toFirestoreMap() {
    return {
      'title': title,
      'description': description,
      'content': content,
      'author': author,
      'authorUid': authorUid,
      'category': category,
      'publishedAt': FieldValue.serverTimestamp(),
      'thumbnailURL': thumbnailURL ?? '',
      'sourceUrl': sourceUrl ?? '',
      'isApproved': isApproved,
      'likeCount': likeCount,
    };
  }

  /// Converts to the domain entity.
  FirestoreArticleEntity toEntity() => FirestoreArticleEntity(
        firestoreId: firestoreId,
        title: title,
        description: description,
        content: content,
        author: author,
        authorUid: authorUid,
        category: category,
        publishedAt: publishedAt,
        thumbnailURL: thumbnailURL,
        sourceUrl: sourceUrl,
        isApproved: isApproved,
        likeCount: likeCount,
      );
}
