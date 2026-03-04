import 'package:news_app_clean_architecture/core/usecase/usecase.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/firestore_article_repository.dart';

class DeleteArticleUseCase implements UseCase<void, String> {
  final FirestoreArticleRepository _repository;
  const DeleteArticleUseCase(this._repository);

  @override
  Future<void> call({String? params}) {
    return _repository.deleteArticle(params!);
  }
}
