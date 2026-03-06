import 'package:news_app_clean_architecture/core/usecase/usecase.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/firestore_article_repository.dart';

class DeleteDraftParams {
  final String uid;
  final String draftId;
  const DeleteDraftParams({required this.uid, required this.draftId});
}

class DeleteDraftUseCase implements UseCase<void, DeleteDraftParams> {
  final FirestoreArticleRepository _repository;
  const DeleteDraftUseCase(this._repository);

  @override
  Future<void> call({DeleteDraftParams? params}) {
    return _repository.deleteDraft(params!.uid, params.draftId);
  }
}
