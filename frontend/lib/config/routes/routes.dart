import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app_clean_architecture/features/auth/presentation/pages/login_screen.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/firestore_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/journalist/journalist_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/pages/article_detail/article_detail.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/pages/drafts/drafts_screen.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/pages/my_articles/my_articles_screen.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/pages/saved_article/saved_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/pages/upload/upload_article_screen.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/map/map_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/pages/heatmap/news_heatmap_screen.dart';
import 'package:news_app_clean_architecture/features/onboarding/presentation/pages/onboarding_screen.dart';
import 'package:news_app_clean_architecture/features/profile/presentation/pages/profile_screen.dart';
import 'package:news_app_clean_architecture/features/profile/presentation/pages/settings_screen.dart';
import 'package:news_app_clean_architecture/shared/widgets/main_shell_screen.dart';
import 'package:news_app_clean_architecture/injection_container.dart';

class AppRoutes {
  static Route onGenerateRoutes(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return _materialRoute(const MainShellScreen());

      case '/Main':
        return _materialRoute(const MainShellScreen());

      case '/Login':
        return _materialRoute(const LoginScreen());

      case '/ArticleDetails':
        return _materialRoute(
          ArticleDetailsView(article: settings.arguments as ArticleEntity),
        );

      case '/SavedArticles':
        return _materialRoute(const SavedArticles());

      case '/UploadArticle':
        final draft = settings.arguments as FirestoreArticleEntity?;
        return _materialRoute(
          BlocProvider(
            create: (_) => sl<JournalistBloc>(),
            child: UploadArticleScreen(draft: draft),
          ),
        );

      case '/MyArticles':
        return _materialRoute(
          BlocProvider(
            create: (_) => sl<JournalistBloc>(),
            child: const MyArticlesScreen(),
          ),
        );

      case '/Onboarding':
        return _materialRoute(const OnboardingScreen());

      case '/Drafts':
        return _materialRoute(
          BlocProvider(
            create: (_) => sl<JournalistBloc>(),
            child: const DraftsScreen(),
          ),
        );

      case '/Profile':
        return _materialRoute(const ProfileScreen());

      case '/Settings':
        return _materialRoute(const SettingsScreen());

      case '/Heatmap':
        final articles =
            (settings.arguments as List<ArticleEntity>?) ?? const [];
        return _materialRoute(
          BlocProvider(
            create: (_) => sl<MapBloc>(),
            child: NewsHeatmapScreen(articles: articles),
          ),
        );

      default:
        return _materialRoute(const MainShellScreen());
    }
  }

  static Route<dynamic> _materialRoute(Widget view) {
    return MaterialPageRoute(builder: (_) => view);
  }
}
