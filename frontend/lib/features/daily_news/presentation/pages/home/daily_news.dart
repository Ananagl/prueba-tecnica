import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app_clean_architecture/config/theme/app_themes.dart';
import 'package:news_app_clean_architecture/config/theme/theme_cubit.dart';
import 'package:news_app_clean_architecture/core/constants/constants.dart';
import 'package:news_app_clean_architecture/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_preferences.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/record_article_read_usecase.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/article/remote/remote_article_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/article/remote/remote_article_event.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/article/remote/remote_article_state.dart';
import 'package:news_app_clean_architecture/injection_container.dart';
import '../../widgets/article_tile.dart';

class DailyNews extends StatefulWidget {
  const DailyNews({Key? key}) : super(key: key);

  @override
  State<DailyNews> createState() => _DailyNewsState();
}

class _DailyNewsState extends State<DailyNews> {
  int _selectedCategory = 0; // 0 = personalized (all preferred categories)

  @override
  void initState() {
    super.initState();
    // Use addPostFrameCallback so the Navigator is ready before any push.
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  /// Checks onboarding completion, then loads the feed.
  /// This handles the app-restart case where the user is authenticated
  /// but has not yet completed onboarding (e.g., first sign-in on a new device).
  Future<void> _init() async {
    if (!mounted) return;
    final prefs = await sl<GetPreferencesUseCase>()();
    if (!mounted) return;
    if (!prefs.onboardingComplete) {
      // Onboarding not done — redirect. Uses pushNamedAndRemoveUntil so the
      // back button cannot return to DailyNews before preferences are set.
      Navigator.of(context).pushNamedAndRemoveUntil('/Onboarding', (_) => false);
      return;
    }
    if (mounted) {
      context.read<RemoteArticlesBloc>().add(const GetPersonalizedFeed());
    }
  }

  void _onCategoryChanged(int index) {
    setState(() => _selectedCategory = index);
    if (index == 0) {
      // "For You" — reload personalized feed
      context.read<RemoteArticlesBloc>().add(const GetPersonalizedFeed());
    } else {
      context
          .read<RemoteArticlesBloc>()
          .add(GetArticles(category: kNewsCategories[index]));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, authState) {
        if (authState is AuthUnauthenticated) {
          Navigator.of(context).pushNamedAndRemoveUntil('/Login', (_) => false);
        }
      },
      child: Scaffold(
        appBar: _buildAppBar(context),
        body: Column(
          children: [
            _buildCategoryBar(),
            Expanded(child: _buildArticleList()),
          ],
        ),
        floatingActionButton: _buildFab(context),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().state;
    return AppBar(
      title: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: 'Sym',
              style: TextStyle(
                fontFamily: 'Muli',
                fontWeight: FontWeight.w900,
                fontSize: 22,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            TextSpan(
              text: 'News',
              style: TextStyle(
                fontFamily: 'Muli',
                fontWeight: FontWeight.w900,
                fontSize: 22,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
      actions: [
        // Dark / Light mode toggle
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: IconButton(
            key: ValueKey(isDark),
            icon: Icon(isDark ? Icons.wb_sunny_outlined : Icons.nightlight_round),
            tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            onPressed: () => context.read<ThemeCubit>().toggleTheme(),
          ),
        ),
        // My Articles
        IconButton(
          icon: const Icon(Icons.edit_note_outlined),
          tooltip: 'My Articles',
          onPressed: () => Navigator.pushNamed(context, '/MyArticles'),
        ),
        // Local News
        IconButton(
          icon: const Icon(Icons.location_on_outlined),
          tooltip: 'Local News',
          onPressed: () => Navigator.pushNamed(context, '/LocalNews'),
        ),
        // Saved Articles
        IconButton(
          icon: const Icon(Icons.bookmark_border),
          tooltip: 'Saved Articles',
          onPressed: () => Navigator.pushNamed(context, '/SavedArticles'),
        ),
        // Profile
        IconButton(
          icon: const Icon(Icons.account_circle_outlined),
          tooltip: 'Profile & Topics',
          onPressed: () => Navigator.pushNamed(context, '/Profile'),
        ),
      ],
    );
  }


  Widget _buildCategoryBar() {
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: kCategoryLabels.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedCategory == index;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(right: 8, top: 6, bottom: 6),
            child: GestureDetector(
              onTap: () => _onCategoryChanged(index),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : Theme.of(context).dividerColor,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  kCategoryLabels[index],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? Colors.white
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildArticleList() {
    return BlocBuilder<RemoteArticlesBloc, RemoteArticlesState>(
      builder: (context, state) {
        if (state is RemoteArticlesLoading) {
          return const Center(child: CupertinoActivityIndicator());
        }
        if (state is RemoteArticlesError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.signal_wifi_off, size: 48, color: Colors.grey),
                const SizedBox(height: 12),
                const Text('Could not load articles.'),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => context
                      .read<RemoteArticlesBloc>()
                      .add(const GetArticles()),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          );
        }
        if (state is RemoteArticlesDone) {
          return RefreshIndicator(
            onRefresh: () async => context
                .read<RemoteArticlesBloc>()
                .add(GetArticles(category: kNewsCategories[_selectedCategory])),
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: state.articles!.length,
              separatorBuilder: (_, __) => const Divider(height: 1, indent: 16),
                  itemBuilder: (context, index) {
                    final article = state.articles![index];
                    return ArticleWidget(
                      article: article,
                      onArticlePressed: (a) {
                        // Track the read for the evolving algorithm
                        if (a.category != null) {
                          sl<RecordArticleReadUseCase>()(a.category!).ignore();
                        }
                        Navigator.pushNamed(context, '/ArticleDetails', arguments: a);
                      },
                    );
                  },
            ),
          );
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildFab(BuildContext context) {
    // JournalistBloc is provided by routes.dart when navigating — no BlocProvider needed here.
    return FloatingActionButton.extended(
      onPressed: () => Navigator.pushNamed(context, '/UploadArticle'),
      icon: const Icon(Icons.edit_outlined),
      label: const Text('Write'),
      tooltip: 'Write an Article',
    );
  }
}
