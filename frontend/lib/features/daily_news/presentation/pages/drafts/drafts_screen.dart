import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app_clean_architecture/config/theme/app_themes.dart';
import 'package:news_app_clean_architecture/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/firestore_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/journalist/journalist_bloc.dart';

/// Screen listing all drafts for the authenticated user.
class DraftsScreen extends StatefulWidget {
  const DraftsScreen({Key? key}) : super(key: key);

  @override
  State<DraftsScreen> createState() => _DraftsScreenState();
}

class _DraftsScreenState extends State<DraftsScreen> {
  @override
  void initState() {
    super.initState();
    _loadDrafts();
  }

  void _loadDrafts() {
    final authState = context.read<AuthBloc>().state;
    final uid = authState is AuthAuthenticated
        ? authState.user.uid
        : 'demo-user';
    context.read<JournalistBloc>().add(LoadDrafts(uid));
  }

  void _confirmDelete(BuildContext context, FirestoreArticleEntity draft) {
    final authState = context.read<AuthBloc>().state;
    final uid = authState is AuthAuthenticated
        ? authState.user.uid
        : 'demo-user';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Draft'),
        content: Text('Delete "${draft.title}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<JournalistBloc>().add(
                DeleteDraft(uid: uid, draftId: draft.firestoreId!),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<JournalistBloc, JournalistState>(
      listener: (context, state) {
        if (state is DraftDeleted) {
          _loadDrafts();
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Draft deleted.')));
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Drafts')),
        body: BlocBuilder<JournalistBloc, JournalistState>(
          builder: (context, state) {
            if (state is JournalistLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is DraftsLoaded) {
              if (state.drafts.isEmpty) {
                return _buildEmptyState(context);
              }
              return RefreshIndicator(
                onRefresh: () async => _loadDrafts(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.drafts.length,
                  itemBuilder: (context, index) {
                    final draft = state.drafts[index];
                    return _DraftTile(
                      draft: draft,
                      onTap: () => _openDraftEditor(context, draft),
                      onDelete: () => _confirmDelete(context, draft),
                    );
                  },
                ),
              );
            }
            if (state is JournalistError) {
              return Center(child: Text('Error: ${state.message}'));
            }
            return _buildEmptyState(context);
          },
        ),
      ),
    );
  }

  void _openDraftEditor(BuildContext context, FirestoreArticleEntity draft) {
    Navigator.pushNamed(
      context,
      '/UploadArticle',
      arguments: draft,
    ).then((_) => _loadDrafts());
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.draw_outlined,
            size: 72,
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No drafts yet.',
            style: TextStyle(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Use "Save Draft" when writing an article.',
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.35),
            ),
          ),
        ],
      ),
    );
  }
}

class _DraftTile extends StatelessWidget {
  final FirestoreArticleEntity draft;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _DraftTile({
    required this.draft,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.edit_document, color: AppColors.primary),
        ),
        title: Text(
          draft.title ?? 'Untitled Draft',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              if (draft.category != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    draft.category!,
                    style: TextStyle(
                      fontSize: 11,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: onDelete,
        ),
        onTap: onTap,
      ),
    );
  }
}
