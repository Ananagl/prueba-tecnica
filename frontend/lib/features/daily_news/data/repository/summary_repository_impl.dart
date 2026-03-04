import 'package:news_app_clean_architecture/features/daily_news/data/data_sources/remote/summary_remote_data_source.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/summary_entity.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/repository/summary_repository.dart';

/// Fulfills the domain SummaryRepository contract by delegating
/// to the remote data source (Gemini AI).
class SummaryRepositoryImpl implements SummaryRepository {
  final SummaryRemoteDataSource _dataSource;
  const SummaryRepositoryImpl(this._dataSource);

  @override
  Future<SummaryEntity> summarize({
    required String title,
    required String content,
  }) {
    return _dataSource.summarize(title: title, content: content);
  }
}
