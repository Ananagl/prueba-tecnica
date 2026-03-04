import 'package:news_app_clean_architecture/features/daily_news/domain/entities/article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/summary_entity.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/summary_repository.dart';

/// Summarizes an article via AI. Single responsibility: orchestrate
/// the call to SummaryRepository with the article's text content.
class SummarizeArticleUseCase {
  final SummaryRepository _repository;
  const SummarizeArticleUseCase(this._repository);

  Future<SummaryEntity> call(ArticleEntity article) {
    final title = article.title ?? '';
    final content = [
      article.description ?? '',
      article.content ?? '',
    ].where((s) => s.isNotEmpty).join('\n\n');

    return _repository.summarize(
      title: title,
      content: content.isEmpty ? title : content,
    );
  }
}
