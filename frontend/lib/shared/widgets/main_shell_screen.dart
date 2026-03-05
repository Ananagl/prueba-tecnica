import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app_clean_architecture/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/article.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/article/remote/remote_article_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/article/remote/remote_article_state.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/journalist/journalist_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/map/map_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/pages/home/daily_news.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/pages/heatmap/news_heatmap_screen.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/pages/upload/upload_article_screen.dart';
import 'package:news_app_clean_architecture/features/profile/presentation/pages/profile_screen.dart';
import 'package:news_app_clean_architecture/injection_container.dart';
import 'package:news_app_clean_architecture/shared/widgets/bottom_nav_bar.dart';

/// Root shell that wraps the four main tabs with [BottomNavBar].
///
/// Each tab's state is preserved via [IndexedStack]. Tab-specific
/// BlocProviders (Journalist, Map) are scoped here so they survive
/// tab switches.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({Key? key}) : super(key: key);

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, authState) {
        if (authState is AuthUnauthenticated) {
          Navigator.of(context).pushNamedAndRemoveUntil('/Login', (_) => false);
        }
      },
      child: Scaffold(
        extendBody: true,
        body: IndexedStack(
          index: _currentIndex,
          children: [
            // Tab 0 – Home (DailyNews)
            const DailyNews(),

            // Tab 1 – Heatmap
            BlocProvider(create: (_) => sl<MapBloc>(), child: _HeatmapTab()),

            // Tab 2 – Publish
            BlocProvider(
              create: (_) => sl<JournalistBloc>(),
              child: const UploadArticleScreen(),
            ),

            // Tab 3 – Profile
            const ProfileScreen(),
          ],
        ),
        bottomNavigationBar: BottomNavBar(
          currentIndex: _currentIndex,
          onTap: _onTabChanged,
        ),
      ),
    );
  }

  void _onTabChanged(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
  }
}

/// Wrapper that feeds currently loaded articles into the heatmap.
/// Uses [BlocListener] to re-dispatch whenever articles refresh.
class _HeatmapTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocListener<RemoteArticlesBloc, RemoteArticlesState>(
      listener: (context, state) {
        if (state is RemoteArticlesDone) {
          context.read<MapBloc>().add(
            LoadMapArticles(state.articles ?? <ArticleEntity>[]),
          );
        }
      },
      child: Builder(
        builder: (context) {
          // Also push current articles on first build (if already loaded).
          final articleState = context.read<RemoteArticlesBloc>().state;
          final articles = articleState is RemoteArticlesDone
              ? (articleState.articles ?? <ArticleEntity>[])
              : <ArticleEntity>[];
          return NewsHeatmapScreen(articles: articles);
        },
      ),
    );
  }
}
