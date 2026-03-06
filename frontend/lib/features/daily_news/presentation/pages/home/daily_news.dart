import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app_clean_architecture/config/theme/app_themes.dart';
import 'package:news_app_clean_architecture/core/constants/constants.dart';
import 'package:news_app_clean_architecture/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_preferences.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/record_article_read_usecase.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/article/remote/remote_article_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/article/remote/remote_article_event.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/article/remote/remote_article_state.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/widgets/compact_article_tile.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/widgets/featured_article_card.dart';
import 'package:news_app_clean_architecture/injection_container.dart';

class DailyNews extends StatefulWidget {
  const DailyNews({Key? key}) : super(key: key);

  @override
  State<DailyNews> createState() => _DailyNewsState();
}

class _DailyNewsState extends State<DailyNews> {
  int _selectedCategory = 0;
  int _carouselPage = 0;
  PageController? _pageController;

  static const int _trendingCount = 5; // number of cards in the carousel

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_pageController == null) {
      final double screenWidth = MediaQuery.of(context).size.width;
      final double gap = 16.0;
      final double viewportFraction = (screenWidth - 40.0 + gap) / screenWidth;
      _pageController = PageController(
        viewportFraction: viewportFraction.clamp(0.0, 1.0),
      );
      _pageController!.addListener(_onPageChanged);
    }
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  void _onPageChanged() {
    final page = _pageController?.page?.round() ?? 0;
    if (page != _carouselPage) {
      setState(() => _carouselPage = page);
    }
  }

  Future<void> _init() async {
    if (!mounted) return;
    final prefs = await sl<GetPreferencesUseCase>()();
    if (!mounted) return;
    if (!prefs.onboardingComplete) {
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil('/Onboarding', (_) => false);
      return;
    }
    if (mounted) {
      context.read<RemoteArticlesBloc>().add(const GetPersonalizedFeed());
    }
  }

  void _onCategoryChanged(int index) {
    setState(() => _selectedCategory = index);
    if (index == 0) {
      context.read<RemoteArticlesBloc>().add(const GetPersonalizedFeed());
    } else {
      context.read<RemoteArticlesBloc>().add(
        GetArticles(category: kNewsCategories[index]),
      );
    }
  }

  void _onArticleTapped(article) {
    if (article.category != null) {
      sl<RecordArticleReadUseCase>()(article.category!).ignore();
    }
    Navigator.pushNamed(context, '/ArticleDetails', arguments: article);
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildCategoryBar(),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  /// Welcome header that reads the user name from AuthBloc.
  Widget _buildWelcomeHeader() {
    final authState = context.watch<AuthBloc>().state;
    String firstName = 'there';
    if (authState is AuthAuthenticated) {
      final full = authState.user.displayName;
      firstName = full.split(' ').first;
      if (firstName.isEmpty) firstName = 'there';
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back, $firstName!',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Discover a world of news that matters to you',
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBar() {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: kCategoryLabels.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedCategory == index;
          return Padding(
            padding: const EdgeInsets.only(right: 8, top: 6, bottom: 6),
            child: GestureDetector(
              onTap: () => _onCategoryChanged(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(22),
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

  Widget _buildBody() {
    return BlocBuilder<RemoteArticlesBloc, RemoteArticlesState>(
      builder: (context, state) {
        if (state is RemoteArticlesLoading) {
          return const Center(child: CupertinoActivityIndicator());
        }
        if (state is RemoteArticlesError) {
          return _buildErrorState(state);
        }
        if (state is RemoteArticlesDone) {
          return _buildNewsFeed(state);
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildErrorState(RemoteArticlesError state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.signal_wifi_off, size: 48, color: Colors.grey),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              state.error?.message ?? 'Could not load articles.',
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => context.read<RemoteArticlesBloc>().add(
              const GetPersonalizedFeed(),
            ),
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildNewsFeed(RemoteArticlesDone state) {
    final articles = state.articles ?? [];
    if (articles.isEmpty) {
      return const Center(child: Text('No articles found.'));
    }

    // Take the first N articles for the trending carousel dynamically.
    final trendingCount = articles.length.clamp(1, _trendingCount);
    final trending = articles.sublist(0, trendingCount);
    final latest = articles.length > trendingCount
        ? articles.sublist(trendingCount)
        : [];

    return RefreshIndicator(
      onRefresh: () async => context.read<RemoteArticlesBloc>().add(
        _selectedCategory == 0
            ? const GetPersonalizedFeed()
            : GetArticles(category: kNewsCategories[_selectedCategory]),
      ),
      child: ListView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).padding.bottom + 90,
        ),
        children: [
          // ── Welcome header ──────────────────────────────────────
          _buildWelcomeHeader(),

          const SizedBox(height: 20),

          // ── "Trending news" section header ──────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  'Trending news',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {}, // could navigate to a full trending page
                  child: Text(
                    'See all',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // ── Trending carousel ──────────────────────────────────
          SizedBox(
            height: 230,
            child: PageView.builder(
              controller: _pageController,
              itemCount: trending.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: FeaturedArticleCard(
                    article: trending[index],
                    onTap: () => _onArticleTapped(trending[index]),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          // ── Dot indicators ─────────────────────────────────────
          if (trending.length > 1)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(trending.length, (i) {
                final isActive = i == _carouselPage;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: isActive ? 20 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.primary
                        : Theme.of(
                            context,
                          ).colorScheme.onSurface.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(3),
                  ),
                );
              }),
            ),

          const SizedBox(height: 24),

          // ── "Latest News" section header ────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Latest News',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: AppColors.primary,
              ),
            ),
          ),

          const SizedBox(height: 4),

          // ── Compact article tiles ──────────────────────────────
          ...List.generate(latest.length, (index) {
            final article = latest[index];
            return Column(
              children: [
                CompactArticleTile(
                  article: article,
                  onTap: () => _onArticleTapped(article),
                ),
                if (index < latest.length - 1)
                  Divider(
                    height: 1,
                    indent: 20,
                    endIndent: 20,
                    color: Theme.of(context).dividerColor,
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}
