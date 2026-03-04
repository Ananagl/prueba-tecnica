import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/entities/geo_article_entity.dart';
import 'package:news_app_clean_architecture/features/local_news/presentation/bloc/local_news_bloc.dart';
import 'package:news_app_clean_architecture/features/local_news/presentation/bloc/local_news_event.dart';
import 'package:news_app_clean_architecture/features/local_news/presentation/bloc/local_news_state.dart';

class LocalNewsScreen extends StatefulWidget {
  const LocalNewsScreen({Key? key}) : super(key: key);

  @override
  State<LocalNewsScreen> createState() => _LocalNewsScreenState();
}

class _LocalNewsScreenState extends State<LocalNewsScreen> {
  double _radiusKm = 25.0;
  final List<double> _radiusOptions = [10, 25, 50, 100, 250];

  @override
  void initState() {
    super.initState();
    context.read<LocalNewsBloc>().add(LoadLocalNewsEvent(radiusKm: _radiusKm));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.location_on, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            const Text('Local News'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.map_outlined),
            tooltip: 'News Heatmap',
            onPressed: () => Navigator.pushNamed(context, '/Heatmap'),
          ),
        ],
      ),
      body: BlocBuilder<LocalNewsBloc, LocalNewsState>(
        builder: (context, state) {
          if (state is LocalNewsInitial) {
            return _buildEmptyStart(theme);
          }
          if (state is LocalNewsLoading) {
            return _buildLoading(state, theme);
          }
          if (state is LocationPermissionDeniedState) {
            return _buildPermissionDenied(theme);
          }
          if (state is LocalNewsError) {
            return _buildError(state.message, theme);
          }
          if (state is LocalNewsLoaded) {
            return _buildLoaded(state, theme);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  // ── States ────────────────────────────────────────────────────────────────

  Widget _buildEmptyStart(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.location_searching, size: 64, color: Color(0xFF667EEA)),
          const SizedBox(height: 16),
          Text('Detecting your location…',
              style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7))),
        ],
      ),
    );
  }

  Widget _buildLoading(LocalNewsLoading state, ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFF667EEA), Color(0xFF764BA2)]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.travel_explore, color: Colors.white, size: 38),
            ),
            const SizedBox(height: 28),
            Text(state.statusMessage,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center),
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: state.progress,
                minHeight: 6,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                color: const Color(0xFF667EEA),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionDenied(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_off_outlined,
                size: 72, color: theme.colorScheme.error),
            const SizedBox(height: 20),
            Text('Location Access Required',
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
              'SymNews needs your location to show news happening near you. '
              'Please enable it in Settings.',
              style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              icon: const Icon(Icons.settings_outlined),
              label: const Text('Open Settings'),
              onPressed: () {/* Geolocator.openAppSettings() */},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(String message, ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 56, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text('Something went wrong', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                    color:
                        theme.colorScheme.onSurface.withValues(alpha: 0.6))),
            const SizedBox(height: 24),
            FilledButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              onPressed: () => context
                  .read<LocalNewsBloc>()
                  .add(LoadLocalNewsEvent(radiusKm: _radiusKm)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoaded(LocalNewsLoaded state, ThemeData theme) {
    return Column(
      children: [
        // ── Location + radius strip ────────────────────────────────────────
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            border: Border(
                bottom: BorderSide(
                    color: theme.colorScheme.outline.withValues(alpha: 0.2))),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.my_location,
                      size: 14,
                      color: const Color(0xFF667EEA)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      state.userLocation.label ??
                          '${state.userLocation.lat.toStringAsFixed(3)}, '
                              '${state.userLocation.lng.toStringAsFixed(3)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.8)),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '${state.articles.length} articles',
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF667EEA),
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _buildRadiusSelector(theme, state.radiusKm),
            ],
          ),
        ),

        // ── Article list ───────────────────────────────────────────────────
        Expanded(
          child: state.articles.isEmpty
              ? _buildNoArticlesNearby(theme, state.radiusKm)
              : ListView.separated(
                  itemCount: state.articles.length,
                  separatorBuilder: (_, __) => Divider(
                    height: 1,
                    color: theme.colorScheme.outline.withValues(alpha: 0.12),
                  ),
                  itemBuilder: (context, i) =>
                      _GeoArticleTile(article: state.articles[i]),
                ),
        ),
      ],
    );
  }

  Widget _buildRadiusSelector(ThemeData theme, double currentRadius) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _radiusOptions.map((r) {
          final selected = r == currentRadius;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                setState(() => _radiusKm = r);
                context.read<LocalNewsBloc>().add(ChangeRadiusEvent(r));
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFF667EEA)
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: selected
                          ? const Color(0xFF667EEA)
                          : Colors.transparent),
                ),
                child: Text(
                  r >= 1000
                      ? '${(r / 1000).toStringAsFixed(0)}k km'
                      : '${r.toInt()} km',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? Colors.white
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildNoArticlesNearby(ThemeData theme, double radiusKm) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.newspaper_outlined,
                size: 72,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.2)),
            const SizedBox(height: 20),
            Text('No articles within ${radiusKm.toInt()} km',
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              'Try expanding the radius, or journalists need to publish more local stories!',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                  color:
                      theme.colorScheme.onSurface.withValues(alpha: 0.5)),
            ),
            const SizedBox(height: 28),
            OutlinedButton.icon(
              icon: const Icon(Icons.map_outlined),
              label: const Text('See global heatmap'),
              onPressed: () => Navigator.pushNamed(context, '/Heatmap'),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Article tile ──────────────────────────────────────────────────────────────

class _GeoArticleTile extends StatelessWidget {
  final GeoArticleEntity article;
  const _GeoArticleTile({required this.article});

  Future<void> _openArticle() async {
    final url = article.url;
    if (url.isEmpty) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dist = article.distanceKm;
    final distLabel = dist == null
        ? ''
        : dist < 1
            ? '${(dist * 1000).toInt()} m'
            : '${dist.toStringAsFixed(1)} km';

    return InkWell(
      onTap: _openArticle,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail
            if (article.urlToImage != null && article.urlToImage!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  article.urlToImage!,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _placeholder(),
                ),
              )
            else
              _placeholder(),

            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 12, color: Color(0xFF667EEA)),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          article.locationLabel,
                          style: const TextStyle(
                              fontSize: 11, color: Color(0xFF667EEA)),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (distLabel.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF667EEA).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            distLabel,
                            style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFF667EEA),
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (article.description != null &&
                      article.description!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        article.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.65)),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() => Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: const Color(0xFF667EEA).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.article_outlined,
            color: Color(0xFF667EEA), size: 32),
      );
}
