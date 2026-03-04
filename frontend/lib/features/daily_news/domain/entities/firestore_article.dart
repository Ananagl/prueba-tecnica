import 'package:equatable/equatable.dart';

/// Extension of [ArticleEntity] that includes fields for journalist-uploaded
/// articles stored in Firestore.
class FirestoreArticleEntity extends Equatable {
  final String? firestoreId;
  final String? title;
  final String? description;
  final String? content;
  final String? author;
  final String? authorUid;
  final String? category;
  final String? publishedAt;
  final String? thumbnailURL;
  final String? sourceUrl;
  final bool isApproved;
  final int likeCount;

  const FirestoreArticleEntity({
    this.firestoreId,
    this.title,
    this.description,
    this.content,
    this.author,
    this.authorUid,
    this.category,
    this.publishedAt,
    this.thumbnailURL,
    this.sourceUrl,
    this.isApproved = true,
    this.likeCount = 0,
  });

  @override
  List<Object?> get props => [
        firestoreId,
        title,
        description,
        content,
        author,
        authorUid,
        category,
        publishedAt,
        thumbnailURL,
        sourceUrl,
        isApproved,
        likeCount,
      ];
}
