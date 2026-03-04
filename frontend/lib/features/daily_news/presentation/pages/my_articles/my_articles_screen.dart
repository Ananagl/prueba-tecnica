import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:news_app_clean_architecture/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/firestore_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/journalist/journalist_bloc.dart';

/// Screen showing all articles published by the currently authenticated journalist.
class MyArticlesScreen extends StatefulWidget {
  const MyArticlesScreen({Key? key}) : super(key: key);

  @override
  State<MyArticlesScreen> createState() => _MyArticlesScreenState();
}

class _MyArticlesScreenState extends State<MyArticlesScreen> {
  @override
  void initState() {
    super.initState();
    _loadMyArticles();
  }

  void _loadMyArticles() {
    final authState = context.read<AuthBloc>().state;
    final uid = authState is AuthAuthenticated ? authState.user.uid : 'demo-user';
    context.read<JournalistBloc>().add(LoadMyArticles(uid));
  }

  void _confirmDelete(BuildContext context, FirestoreArticleEntity article) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Article'),
        content: Text('Delete "${article.title}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context
                  .read<JournalistBloc>()
                  .add(DeleteMyArticle(article.firestoreId!));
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
        if (state is ArticleDeleted) {
          _loadMyArticles();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Article deleted.')),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Articles'),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Sign Out',
              onPressed: () =>
                  context.read<AuthBloc>().add(const AuthSignOutEvent()),
            ),
          ],
        ),
        body: BlocBuilder<JournalistBloc, JournalistState>(
          builder: (context, state) {
            if (state is JournalistLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is MyArticlesLoaded) {
              if (state.articles.isEmpty) {
                return _EmptyState();
              }
              return RefreshIndicator(
                onRefresh: () async => _loadMyArticles(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.articles.length,
                  itemBuilder: (context, index) {
                    final article = state.articles[index];
                    return _MyArticleTile(
                      article: article,
                      onDelete: () => _confirmDelete(context, article),
                    );
                  },
                ),
              );
            }
            if (state is JournalistError) {
              return Center(child: Text('Error: ${state.message}'));
            }
            return _EmptyState();
          },
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.article_outlined,
              size: 72,
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          Text(
            "You haven't published any articles yet.",
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _MyArticleTile extends StatelessWidget {
  final FirestoreArticleEntity article;
  final VoidCallback onDelete;
  const _MyArticleTile({required this.article, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: article.thumbnailURL != null && article.thumbnailURL!.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: article.thumbnailURL!,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                )
              : Container(
                  width: 60,
                  height: 60,
                  color: Theme.of(context).colorScheme.surface,
                  child: const Icon(Icons.image_not_supported),
                ),
        ),
        title: Text(
          article.title ?? '',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  article.category ?? '',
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
      ),
    );
  }
}
