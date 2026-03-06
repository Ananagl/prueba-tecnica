import 'package:news_app_clean_architecture/core/usecase/usecase.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/firestore_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/firestore_article_repository.dart';

class GetDraftsUseCase
    implements UseCase<List<FirestoreArticleEntity>, String> {
  final FirestoreArticleRepository _repository;
  const GetDraftsUseCase(this._repository);

  @override
  Future<List<FirestoreArticleEntity>> call({String? params}) {
    return _repository.getDrafts(params!);
  }
}
