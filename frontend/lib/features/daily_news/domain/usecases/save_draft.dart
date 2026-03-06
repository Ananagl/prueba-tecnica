import 'dart:io';
import 'package:news_app_clean_architecture/core/usecase/usecase.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/firestore_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/firestore_article_repository.dart';

class SaveDraftParams {
  final FirestoreArticleEntity article;
  final String uid;
  final File? thumbnailFile;
  const SaveDraftParams({
    required this.article,
    required this.uid,
    this.thumbnailFile,
  });
}

class SaveDraftUseCase implements UseCase<String, SaveDraftParams> {
  final FirestoreArticleRepository _repository;
  const SaveDraftUseCase(this._repository);

  @override
  Future<String> call({SaveDraftParams? params}) {
    return _repository.saveDraft(
      params!.uid,
      params.article,
      params.thumbnailFile,
    );
  }
}
