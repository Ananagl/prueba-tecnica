import 'package:news_app_clean_architecture/features/daily_news/domain/entities/summary_entity.dart';

/// Contract for summarizing article content via AI.
/// Implemented by the data layer — domain layer only defines the interface.
abstract class SummaryRepository {
  /// Generates a concise summary from the article's [title] and [content].
  Future<SummaryEntity> summarize({
    required String title,
    required String content,
  });
}
