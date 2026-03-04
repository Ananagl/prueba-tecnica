import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app_clean_architecture/features/auth/presentation/pages/login_screen.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/article.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/journalist/journalist_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/pages/article_detail/article_detail.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/pages/home/daily_news.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/pages/my_articles/my_articles_screen.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/pages/saved_article/saved_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/pages/upload/upload_article_screen.dart';
import 'package:news_app_clean_architecture/features/local_news/presentation/bloc/local_news_bloc.dart';
import 'package:news_app_clean_architecture/features/local_news/presentation/pages/heatmap_screen.dart';
import 'package:news_app_clean_architecture/features/local_news/presentation/pages/local_news_screen.dart';
import 'package:news_app_clean_architecture/features/onboarding/presentation/pages/onboarding_screen.dart';
import 'package:news_app_clean_architecture/features/profile/presentation/pages/profile_screen.dart';
import 'package:news_app_clean_architecture/injection_container.dart';

class AppRoutes {
  static Route onGenerateRoutes(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return _materialRoute(const DailyNews());

      case '/Login':
        return _materialRoute(const LoginScreen());

      case '/ArticleDetails':
        return _materialRoute(
          ArticleDetailsView(article: settings.arguments as ArticleEntity),
        );

      case '/SavedArticles':
        return _materialRoute(const SavedArticles());

      case '/UploadArticle':
        return _materialRoute(
          BlocProvider(
            create: (_) => sl<JournalistBloc>(),
            child: const UploadArticleScreen(),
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

      case '/Profile':
        return _materialRoute(const ProfileScreen());

      case '/LocalNews':
        return _materialRoute(
          BlocProvider(
            create: (_) => sl<LocalNewsBloc>(),
            child: const LocalNewsScreen(),
          ),
        );

      case '/Heatmap':
        return _materialRoute(
          BlocProvider(
            create: (_) => sl<HeatmapBlocImpl>(),
            child: const HeatmapScreen(),
          ),
        );

      default:
        return _materialRoute(const DailyNews());
    }
  }

  static Route<dynamic> _materialRoute(Widget view) {
    return MaterialPageRoute(builder: (_) => view);
  }
}
