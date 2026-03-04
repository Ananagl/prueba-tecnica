import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/summary_entity.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/summarize_article_usecase.dart';

// ── Events ───────────────────────────────────────────────────────────────────

abstract class SummaryEvent extends Equatable {
  const SummaryEvent();
  @override
  List<Object?> get props => [];
}

/// Triggered when the pinch gesture crosses the threshold.
class SummarizeArticle extends SummaryEvent {
  final ArticleEntity article;
  const SummarizeArticle(this.article);
  @override
  List<Object?> get props => [article];
}

/// Triggered when the user taps to unfold back to the article.
class DismissSummary extends SummaryEvent {
  const DismissSummary();
}

// ── States ───────────────────────────────────────────────────────────────────

abstract class SummaryState extends Equatable {
  const SummaryState();
  @override
  List<Object?> get props => [];
}

class SummaryInitial extends SummaryState {}

class SummaryLoading extends SummaryState {}

class SummaryLoaded extends SummaryState {
  final SummaryEntity summary;
  const SummaryLoaded(this.summary);
  @override
  List<Object?> get props => [summary];
}

class SummaryError extends SummaryState {
  final String message;
  const SummaryError(this.message);
  @override
  List<Object?> get props => [message];
}

// ── BLoC ─────────────────────────────────────────────────────────────────────

/// Manages summarization state. Only interacts with the domain use case.
class SummaryBloc extends Bloc<SummaryEvent, SummaryState> {
  final SummarizeArticleUseCase _summarizeArticle;

  SummaryBloc(this._summarizeArticle) : super(SummaryInitial()) {
    on<SummarizeArticle>(_onSummarize);
    on<DismissSummary>(_onDismiss);
  }

  Future<void> _onSummarize(
    SummarizeArticle event,
    Emitter<SummaryState> emit,
  ) async {
    emit(SummaryLoading());
    try {
      final summary = await _summarizeArticle(event.article);
      emit(SummaryLoaded(summary));
    } catch (e) {
      emit(SummaryError('Could not summarize this article.'));
    }
  }

  void _onDismiss(DismissSummary event, Emitter<SummaryState> emit) {
    emit(SummaryInitial());
  }
}
