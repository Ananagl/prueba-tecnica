import 'dart:io';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/firestore_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/delete_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_approved_articles.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_my_articles.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/upload_article.dart';

// ─── Events ──────────────────────────────────────────────────────────────────
abstract class JournalistEvent extends Equatable {
  const JournalistEvent();
  @override
  List<Object?> get props => [];
}

class SubmitArticle extends JournalistEvent {
  final FirestoreArticleEntity article;
  final File? thumbnailFile;
  const SubmitArticle({required this.article, this.thumbnailFile});
  @override
  List<Object?> get props => [article, thumbnailFile];
}

class LoadMyArticles extends JournalistEvent {
  final String authorUid;
  const LoadMyArticles(this.authorUid);
  @override
  List<Object?> get props => [authorUid];
}

class DeleteMyArticle extends JournalistEvent {
  final String firestoreId;
  const DeleteMyArticle(this.firestoreId);
  @override
  List<Object?> get props => [firestoreId];
}

class LoadCommunityArticles extends JournalistEvent {
  const LoadCommunityArticles();
}

// ─── States ───────────────────────────────────────────────────────────────────
abstract class JournalistState extends Equatable {
  const JournalistState();
  @override
  List<Object?> get props => [];
}

class JournalistInitial extends JournalistState {}

class JournalistLoading extends JournalistState {}

class ArticleSubmitted extends JournalistState {}

class MyArticlesLoaded extends JournalistState {
  final List<FirestoreArticleEntity> articles;
  const MyArticlesLoaded(this.articles);
  @override
  List<Object?> get props => [articles];
}

class CommunityArticlesLoaded extends JournalistState {
  final List<FirestoreArticleEntity> articles;
  const CommunityArticlesLoaded(this.articles);
  @override
  List<Object?> get props => [articles];
}

class ArticleDeleted extends JournalistState {}

class JournalistError extends JournalistState {
  final String message;
  const JournalistError(this.message);
  @override
  List<Object?> get props => [message];
}

// ─── Bloc ─────────────────────────────────────────────────────────────────────

/// [Architecture rule 3.2.2] ONLY place that interacts with journalist use cases.
class JournalistBloc extends Bloc<JournalistEvent, JournalistState> {
  final UploadArticleUseCase _uploadArticleUseCase;
  final GetMyArticlesUseCase _getMyArticlesUseCase;
  final DeleteArticleUseCase _deleteArticleUseCase;
  final GetApprovedArticlesUseCase _getApprovedArticlesUseCase;

  JournalistBloc(
    this._uploadArticleUseCase,
    this._getMyArticlesUseCase,
    this._deleteArticleUseCase,
    this._getApprovedArticlesUseCase,
  ) : super(JournalistInitial()) {
    on<SubmitArticle>(_onSubmitArticle);
    on<LoadMyArticles>(_onLoadMyArticles);
    on<DeleteMyArticle>(_onDeleteMyArticle);
    on<LoadCommunityArticles>(_onLoadCommunityArticles);
  }

  Future<void> _onSubmitArticle(
      SubmitArticle event, Emitter<JournalistState> emit) async {
    emit(JournalistLoading());
    try {
      await _uploadArticleUseCase(
        params: UploadArticleParams(
          article: event.article,
          thumbnailFile: event.thumbnailFile,
        ),
      );
      emit(ArticleSubmitted());
    } catch (e) {
      emit(JournalistError(e.toString()));
    }
  }

  Future<void> _onLoadMyArticles(
      LoadMyArticles event, Emitter<JournalistState> emit) async {
    emit(JournalistLoading());
    try {
      final articles = await _getMyArticlesUseCase(params: event.authorUid);
      emit(MyArticlesLoaded(articles));
    } catch (e) {
      emit(JournalistError(e.toString()));
    }
  }

  Future<void> _onDeleteMyArticle(
      DeleteMyArticle event, Emitter<JournalistState> emit) async {
    emit(JournalistLoading());
    try {
      await _deleteArticleUseCase(params: event.firestoreId);
      emit(ArticleDeleted());
    } catch (e) {
      emit(JournalistError(e.toString()));
    }
  }

  Future<void> _onLoadCommunityArticles(
      LoadCommunityArticles event, Emitter<JournalistState> emit) async {
    emit(JournalistLoading());
    try {
      final articles = await _getApprovedArticlesUseCase();
      emit(CommunityArticlesLoaded(articles));
    } catch (e) {
      emit(JournalistError(e.toString()));
    }
  }
}
