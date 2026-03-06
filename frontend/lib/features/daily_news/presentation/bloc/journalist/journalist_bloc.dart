import 'dart:io';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/firestore_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/delete_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/delete_draft.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_approved_articles.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_drafts.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_my_articles.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/save_draft.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/update_draft.dart';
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

// ── Draft events ─────────────────────────────────────────────────────────────

class SaveDraft extends JournalistEvent {
  final FirestoreArticleEntity article;
  final String uid;
  final File? thumbnailFile;
  const SaveDraft({
    required this.article,
    required this.uid,
    this.thumbnailFile,
  });
  @override
  List<Object?> get props => [article, uid, thumbnailFile];
}

class UpdateDraft extends JournalistEvent {
  final String draftId;
  final FirestoreArticleEntity article;
  final String uid;
  final File? thumbnailFile;
  const UpdateDraft({
    required this.draftId,
    required this.article,
    required this.uid,
    this.thumbnailFile,
  });
  @override
  List<Object?> get props => [draftId, article, uid, thumbnailFile];
}

class LoadDrafts extends JournalistEvent {
  final String uid;
  const LoadDrafts(this.uid);
  @override
  List<Object?> get props => [uid];
}

class DeleteDraft extends JournalistEvent {
  final String uid;
  final String draftId;
  const DeleteDraft({required this.uid, required this.draftId});
  @override
  List<Object?> get props => [uid, draftId];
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

class DraftSaved extends JournalistState {
  final String draftId;
  const DraftSaved(this.draftId);
  @override
  List<Object?> get props => [draftId];
}

class DraftsLoaded extends JournalistState {
  final List<FirestoreArticleEntity> drafts;
  const DraftsLoaded(this.drafts);
  @override
  List<Object?> get props => [drafts];
}

class DraftDeleted extends JournalistState {}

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
  final SaveDraftUseCase _saveDraftUseCase;
  final UpdateDraftUseCase _updateDraftUseCase;
  final GetDraftsUseCase _getDraftsUseCase;
  final DeleteDraftUseCase _deleteDraftUseCase;

  JournalistBloc(
    this._uploadArticleUseCase,
    this._getMyArticlesUseCase,
    this._deleteArticleUseCase,
    this._getApprovedArticlesUseCase,
    this._saveDraftUseCase,
    this._updateDraftUseCase,
    this._getDraftsUseCase,
    this._deleteDraftUseCase,
  ) : super(JournalistInitial()) {
    on<SubmitArticle>(_onSubmitArticle);
    on<LoadMyArticles>(_onLoadMyArticles);
    on<DeleteMyArticle>(_onDeleteMyArticle);
    on<LoadCommunityArticles>(_onLoadCommunityArticles);
    on<SaveDraft>(_onSaveDraft);
    on<UpdateDraft>(_onUpdateDraft);
    on<LoadDrafts>(_onLoadDrafts);
    on<DeleteDraft>(_onDeleteDraft);
  }

  Future<void> _onSubmitArticle(
    SubmitArticle event,
    Emitter<JournalistState> emit,
  ) async {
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
    LoadMyArticles event,
    Emitter<JournalistState> emit,
  ) async {
    emit(JournalistLoading());
    try {
      final articles = await _getMyArticlesUseCase(params: event.authorUid);
      emit(MyArticlesLoaded(articles));
    } catch (e) {
      emit(JournalistError(e.toString()));
    }
  }

  Future<void> _onDeleteMyArticle(
    DeleteMyArticle event,
    Emitter<JournalistState> emit,
  ) async {
    emit(JournalistLoading());
    try {
      await _deleteArticleUseCase(params: event.firestoreId);
      emit(ArticleDeleted());
    } catch (e) {
      emit(JournalistError(e.toString()));
    }
  }

  Future<void> _onLoadCommunityArticles(
    LoadCommunityArticles event,
    Emitter<JournalistState> emit,
  ) async {
    emit(JournalistLoading());
    try {
      final articles = await _getApprovedArticlesUseCase();
      emit(CommunityArticlesLoaded(articles));
    } catch (e) {
      emit(JournalistError(e.toString()));
    }
  }

  // ── Draft handlers ────────────────────────────────────────────────────────

  Future<void> _onSaveDraft(
    SaveDraft event,
    Emitter<JournalistState> emit,
  ) async {
    emit(JournalistLoading());
    try {
      final draftId = await _saveDraftUseCase(
        params: SaveDraftParams(
          article: event.article,
          uid: event.uid,
          thumbnailFile: event.thumbnailFile,
        ),
      );
      emit(DraftSaved(draftId));
    } catch (e) {
      emit(JournalistError(e.toString()));
    }
  }

  Future<void> _onUpdateDraft(
    UpdateDraft event,
    Emitter<JournalistState> emit,
  ) async {
    emit(JournalistLoading());
    try {
      await _updateDraftUseCase(
        params: UpdateDraftParams(
          draftId: event.draftId,
          article: event.article,
          uid: event.uid,
          thumbnailFile: event.thumbnailFile,
        ),
      );
      emit(DraftSaved(event.draftId));
    } catch (e) {
      emit(JournalistError(e.toString()));
    }
  }

  Future<void> _onLoadDrafts(
    LoadDrafts event,
    Emitter<JournalistState> emit,
  ) async {
    emit(JournalistLoading());
    try {
      final drafts = await _getDraftsUseCase(params: event.uid);
      emit(DraftsLoaded(drafts));
    } catch (e) {
      emit(JournalistError(e.toString()));
    }
  }

  Future<void> _onDeleteDraft(
    DeleteDraft event,
    Emitter<JournalistState> emit,
  ) async {
    emit(JournalistLoading());
    try {
      await _deleteDraftUseCase(
        params: DeleteDraftParams(uid: event.uid, draftId: event.draftId),
      );
      emit(DraftDeleted());
    } catch (e) {
      emit(JournalistError(e.toString()));
    }
  }
}
