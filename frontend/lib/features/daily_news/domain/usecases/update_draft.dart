import 'dart:io';
import 'package:news_app_clean_architecture/core/usecase/usecase.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/firestore_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/firestore_article_repository.dart';

class UpdateDraftParams {
  final String draftId;
  final FirestoreArticleEntity article;
  final String uid;
  final File? thumbnailFile;
  const UpdateDraftParams({
    required this.draftId,
    required this.article,
    required this.uid,
    this.thumbnailFile,
  });
}

class UpdateDraftUseCase implements UseCase<void, UpdateDraftParams> {
  final FirestoreArticleRepository _repository;
  const UpdateDraftUseCase(this._repository);

  @override
  Future<void> call({UpdateDraftParams? params}) {
    return _repository.updateDraft(
      params!.draftId,
      params.uid,
      params.article,
      params.thumbnailFile,
    );
  }
}
