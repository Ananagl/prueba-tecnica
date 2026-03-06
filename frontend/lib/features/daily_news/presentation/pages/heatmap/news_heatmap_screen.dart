import 'dart:math';
import 'package:news_app_clean_architecture/config/theme/app_themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/article.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/map_article_entity.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/map/map_bloc.dart';

// ── Category color palette ───────────────────────────────────────────────────

final _categoryColors = <String, Color>{
  'general': AppColors.primary,
  'business': Color(0xFF2196F3),
  'technology': Color(0xFF00BCD4),
  'science': Color(0xFF4CAF50),
  'health': Color(0xFFE91E63),
  'sports': Color(0xFFFF9800),
  'entertainment': Color(0xFF9C27B0),
};

Color _colorForCategory(String? category) {
  if (category == null) return AppColors.primary;
  return _categoryColors[category.toLowerCase()] ?? AppColors.primary;
}

// ─────────────────────────────────────────────────────────────────────────────

class NewsHeatmapScreen extends StatefulWidget {
  final List<ArticleEntity> articles;
  const NewsHeatmapScreen({super.key, required this.articles});

  @override
  State<NewsHeatmapScreen> createState() => _NewsHeatmapScreenState();
}

class _NewsHeatmapScreenState extends State<NewsHeatmapScreen> {
  final MapController _mapController = MapController();
  MapArticleEntity? _selectedArticle;
  String? _activeCategoryFilter; // null = show all

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MapBloc>().add(LoadMapArticles(widget.articles));
    });
  }

  void _onMapEvent(MapEvent event) {
    if (event is MapEventMoveEnd ||
        event is MapEventFlingAnimationEnd ||
        event is MapEventDoubleTapZoomEnd) {
      final bounds = _mapController.camera.visibleBounds;
      context.read<MapBloc>().add(
        MapBoundsChanged(
          zoom: _mapController.camera.zoom,
          swLat: bounds.southWest.latitude,
          swLng: bounds.southWest.longitude,
          neLat: bounds.northEast.latitude,
          neLng: bounds.northEast.longitude,
        ),
      );
    }
  }

  /// Apply the local category filter.
  List<MapArticleEntity> _applyFilter(List<MapArticleEntity> articles) {
    if (_activeCategoryFilter == null) return articles;
    return articles
        .where(
          (a) =>
              (a.article.category ?? 'general').toLowerCase() ==
              _activeCategoryFilter,
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.whatshot, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            const Text('News Heatmap'),
          ],
        ),
      ),
      body: BlocBuilder<MapBloc, MapState>(
        builder: (context, state) {
          if (state is MapLoaded) {
            final filtered = _applyFilter(state.visibleArticles);
            final allFiltered = _applyFilter(state.allArticles);
            return _buildBody(context, filtered, allFiltered);
          }
          return Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    List<MapArticleEntity> visible,
    List<MapArticleEntity> all,
  ) {
    return Stack(
      children: [
        // ── Map ──────────────────────────────────────────────────────
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: const LatLng(20, 0),
            initialZoom: 2.0,
            minZoom: 1.5,
            maxZoom: 16,
            onTap: (_, __) => setState(() => _selectedArticle = null),
            onMapEvent: _onMapEvent,
          ),
          children: [
            if (Theme.of(context).brightness == Brightness.dark)
              TileLayer(
                urlTemplate:
                    'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.symnews.app',
              )
            else
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.symnews.app',
              ),
            CircleLayer(circles: _buildHeatCircles(visible)),
            MarkerLayer(markers: _buildMarkers(visible)),
          ],
        ),

        // ── Empty state overlay ──────────────────────────────────────
        if (visible.isEmpty)
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.surface.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.map_outlined, size: 56, color: AppColors.primary),
                  const SizedBox(height: 12),
                  Text(
                    'No geo-tagged articles found.\nZoom in or adjust filters.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),

        // ── Category filter chips (top) ──────────────────────────────
        Positioned(
          top: 8,
          left: 0,
          right: 0,
          child: _CategoryFilterBar(
            activeFilter: _activeCategoryFilter,
            onFilterChanged: (cat) {
              setState(() {
                _activeCategoryFilter = cat;
                _selectedArticle = null;
              });
            },
          ),
        ),

        // ── Bottom article card — sits above the nav bar ────────────
        Positioned(
          left: 0,
          right: 0,
          bottom: 100, // above the floating bottom nav bar
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            switchInCurve: Curves.easeOutBack,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, animation) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              );
            },
            child: _selectedArticle != null
                ? _ArticleBottomCard(
                    key: ValueKey(_selectedArticle!.article.title),
                    mapArticle: _selectedArticle!,
                    onClose: () => setState(() => _selectedArticle = null),
                    onOpen: () => _openReader(context),
                  )
                : const SizedBox.shrink(key: ValueKey('empty')),
          ),
        ),
      ],
    );
  }

  void _openReader(BuildContext context) {
    if (_selectedArticle == null) return;
    Navigator.pushNamed(
      context,
      '/ArticleDetails',
      arguments: _selectedArticle!.article,
    );
  }

  List<CircleMarker> _buildHeatCircles(List<MapArticleEntity> articles) {
    return articles.map((a) {
      final color = _colorForCategory(a.article.category);
      return CircleMarker(
        point: LatLng(a.lat, a.lng),
        radius: 30,
        useRadiusInMeter: false,
        color: color.withValues(alpha: 0.20),
        borderColor: color.withValues(alpha: 0.50),
        borderStrokeWidth: 1.5,
      );
    }).toList();
  }

  List<Marker> _buildMarkers(List<MapArticleEntity> articles) {
    return articles.map((a) {
      final color = _colorForCategory(a.article.category);
      final isSelected = _selectedArticle?.article.title == a.article.title;
      return Marker(
        point: LatLng(a.lat, a.lng),
        width: isSelected ? 32 : 26,
        height: isSelected ? 32 : 26,
        child: GestureDetector(
          onTap: () {
            setState(() => _selectedArticle = a);
            _mapController.move(
              LatLng(a.lat, a.lng),
              max(_mapController.camera.zoom, 4),
            );
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutBack,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white,
                width: isSelected ? 2.5 : 1.5,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: color.withValues(alpha: 0.5),
                        blurRadius: 12,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : [],
            ),
            child: const Icon(Icons.article, color: Colors.white, size: 12),
          ),
        ),
      );
    }).toList();
  }
}

// ── Category filter bar ──────────────────────────────────────────────────────

class _CategoryFilterBar extends StatelessWidget {
  final String? activeFilter;
  final ValueChanged<String?> onFilterChanged;

  const _CategoryFilterBar({
    required this.activeFilter,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    final entries = [
      (null, 'All', AppColors.primary),
      ..._categoryColors.entries.map(
        (e) => (e.key as String?, _capitalize(e.key), e.value),
      ),
    ];

    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: entries.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final (key, label, color) = entries[index];
          final isActive = activeFilter == key;
          return GestureDetector(
            onTap: () => onFilterChanged(key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: isActive
                    ? color
                    : Theme.of(
                        context,
                      ).colorScheme.surface.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (key != null) ...[
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: isActive ? Colors.white : color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isActive
                          ? Colors.white
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}

// ── Article bottom card (swipe-up to open, no link button) ──────────────────

class _ArticleBottomCard extends StatelessWidget {
  final MapArticleEntity mapArticle;
  final VoidCallback onClose;
  final VoidCallback onOpen;

  const _ArticleBottomCard({
    super.key,
    required this.mapArticle,
    required this.onClose,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final a = mapArticle;
    final catColor = _colorForCategory(a.article.category);

    return GestureDetector(
      onTap: onOpen,
      onVerticalDragEnd: (details) {
        // Swipe up = negative velocity on Y axis
        if (details.primaryVelocity != null &&
            details.primaryVelocity! < -200) {
          onOpen();
        }
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.20),
              blurRadius: 20,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Drag handle hint ──────────────────────────────────
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 10),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 8, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Title + close ─────────────────────────────────
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Thumbnail ─────────────────────────────────
                      if (a.article.urlToImage != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(
                            width: 60,
                            height: 60,
                            child: CachedNetworkImage(
                              imageUrl: a.article.urlToImage!,
                              fit: BoxFit.cover,
                              errorWidget: (_, __, ___) => Container(
                                color: catColor.withValues(alpha: 0.15),
                                child: Icon(
                                  Icons.article,
                                  color: catColor,
                                  size: 24,
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (a.article.urlToImage != null)
                        const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ── Category + location badges ────────
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: catColor,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    _capitalize(
                                      a.article.category ?? 'general',
                                    ),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.location_on,
                                  size: 12,
                                  color: catColor,
                                ),
                                const SizedBox(width: 2),
                                Flexible(
                                  child: Text(
                                    a.locationLabel,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: catColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              a.article.title ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: onClose,
                        icon: const Icon(Icons.close, size: 18),
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),

                  // ── Swipe hint ──────────────────────────────────
                  const SizedBox(height: 6),
                  Center(
                    child: Text(
                      'Swipe up or tap to read',
                      style: TextStyle(
                        fontSize: 10,
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.35,
                        ),
                        fontWeight: FontWeight.w500,
                      ),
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

  String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}
