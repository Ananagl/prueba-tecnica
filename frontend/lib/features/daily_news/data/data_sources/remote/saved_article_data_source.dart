import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:news_app_clean_architecture/core/constants/constants.dart';
import 'package:news_app_clean_architecture/features/daily_news/data/models/article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/article.dart';

/// [Architecture rule 1.2.3] ONLY place to connect with Firestore for saved articles.
/// [Architecture rule 1.2.4] ONLY place to import Firebase providers.
abstract class SavedArticleDataSource {
  Future<void> saveArticle(String uid, ArticleModel article);
  Future<void> removeArticle(String uid, ArticleEntity article);
  Future<List<ArticleModel>> getSavedArticles(String uid);
}

class SavedArticleDataSourceImpl implements SavedArticleDataSource {
  final FirebaseFirestore _firestore;

  const SavedArticleDataSourceImpl(this._firestore);

  /// Reference to the per-user saved articles subcollection.
  CollectionReference<Map<String, dynamic>> _savedCollection(String uid) =>
      _firestore
          .collection(kUsersCollection)
          .doc(uid)
          .collection(kSavedArticlesSubcollection);

  @override
  Future<void> saveArticle(String uid, ArticleModel article) async {
    await _savedCollection(uid).add(_toMap(article));
  }

  @override
  Future<void> removeArticle(String uid, ArticleEntity article) async {
    final snapshot = await _savedCollection(uid)
        .where('title', isEqualTo: article.title)
        .where('publishedAt', isEqualTo: article.publishedAt)
        .get();

    for (final doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  @override
  Future<List<ArticleModel>> getSavedArticles(String uid) async {
    final snapshot = await _savedCollection(uid).get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return ArticleModel(
        author: data['author'] as String? ?? '',
        title: data['title'] as String? ?? '',
        description: data['description'] as String? ?? '',
        url: data['url'] as String? ?? '',
        urlToImage: data['urlToImage'] as String? ?? kDefaultImage,
        publishedAt: data['publishedAt'] as String? ?? '',
        content: data['content'] as String? ?? '',
        category: data['category'] as String?,
      );
    }).toList();
  }

  /// Converts an [ArticleModel] to a Firestore-friendly map.
  Map<String, dynamic> _toMap(ArticleModel article) => {
    'author': article.author ?? '',
    'title': article.title ?? '',
    'description': article.description ?? '',
    'url': article.url ?? '',
    'urlToImage': article.urlToImage ?? '',
    'publishedAt': article.publishedAt ?? '',
    'content': article.content ?? '',
    'category': article.category,
    'savedAt': FieldValue.serverTimestamp(),
  };
}
