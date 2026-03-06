import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app_clean_architecture/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/firestore_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/journalist/journalist_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/widgets/article_tile.dart';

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
    final uid = authState is AuthAuthenticated
        ? authState.user.uid
        : 'demo-user';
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
              context.read<JournalistBloc>().add(
                DeleteMyArticle(article.firestoreId!),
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
        if (state is ArticleDeleted) {
          _loadMyArticles();
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Article deleted.')));
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('My Articles')),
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
                    final articleObj = ArticleEntity(
                      title: article.title,
                      description: article.description,
                      content: article.content,
                      author: article.author,
                      urlToImage: article.thumbnailURL ?? '',
                      publishedAt: article.publishedAt ?? '',
                      category: article.category,
                      url: article.sourceUrl,
                    );

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: ArticleWidget(
                        article: articleObj,
                        isRemovable: true,
                        onArticlePressed: (article) {
                          Navigator.pushNamed(
                            context,
                            '/ArticleDetails',
                            arguments: article,
                          );
                        },
                        onRemove: (_) => _confirmDelete(context, article),
                      ),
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
          Icon(
            Icons.article_outlined,
            size: 72,
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            "You haven't published any articles yet.",
            style: TextStyle(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}
