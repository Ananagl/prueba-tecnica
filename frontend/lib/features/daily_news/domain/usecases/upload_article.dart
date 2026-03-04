import 'dart:io';
import 'package:news_app_clean_architecture/core/usecase/usecase.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/firestore_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/firestore_article_repository.dart';

class UploadArticleParams {
  final FirestoreArticleEntity article;
  final File? thumbnailFile;
  const UploadArticleParams({required this.article, this.thumbnailFile});
}

class UploadArticleUseCase
    implements UseCase<void, UploadArticleParams> {
  final FirestoreArticleRepository _repository;
  const UploadArticleUseCase(this._repository);

  @override
  Future<void> call({UploadArticleParams? params}) {
    return _repository.uploadArticle(
      params!.article,
      params.thumbnailFile,
    );
  }
}
