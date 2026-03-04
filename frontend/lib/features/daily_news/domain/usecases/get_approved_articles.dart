import 'package:news_app_clean_architecture/core/usecase/usecase.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/firestore_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/firestore_article_repository.dart';

class GetApprovedArticlesUseCase
    implements UseCase<List<FirestoreArticleEntity>, void> {
  final FirestoreArticleRepository _repository;
  const GetApprovedArticlesUseCase(this._repository);

  @override
  Future<List<FirestoreArticleEntity>> call({void params}) {
    return _repository.getApprovedArticles();
  }
}
