import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:news_app_clean_architecture/features/local_news/data/services/geo_enrichment_service.dart';
import 'package:news_app_clean_architecture/features/local_news/domain/entities/geo_article_entity.dart';
import 'package:news_app_clean_architecture/features/local_news/presentation/bloc/heatmap_bloc.dart';

class HeatmapScreen extends StatefulWidget {
  const HeatmapScreen({Key? key}) : super(key: key);

  @override
  State<HeatmapScreen> createState() => _HeatmapScreenState();
}

class _HeatmapScreenState extends State<HeatmapScreen> {
  final MapController _mapController = MapController();
  GeoArticleEntity? _selectedArticle;

  @override
  void initState() {
    super.initState();
    context.read<HeatmapBlocImpl>().add(const LoadHeatmapEvent());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFF667EEA), Color(0xFF764BA2)]),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.whatshot, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            const Text('News Heatmap'),
          ],
        ),
      ),
      body: BlocBuilder<HeatmapBlocImpl, HeatmapState>(
        builder: (context, state) {
          if (state is HeatmapLoading || state is HeatmapInitial) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF667EEA)),
            );
          }
          if (state is HeatmapError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          if (state is HeatmapLoaded) {
            return _buildMap(context, state.articles, theme);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildMap(
      BuildContext context, List<GeoArticleEntity> articles, ThemeData theme) {
    if (articles.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.map_outlined, size: 72, color: Color(0xFF667EEA)),
            SizedBox(height: 16),
            Text('No geo-tagged articles yet.\nUpload an article with a location to start!',
                textAlign: TextAlign.center),
          ],
        ),
      );
    }

    final circles = _buildHeatCircles(articles);
    final markers = _buildMarkers(articles);

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: const LatLng(20, 0), // world center
            initialZoom: 2.0,
            minZoom: 1.5,
            maxZoom: 16,
            onTap: (_, __) => setState(() => _selectedArticle = null),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.symnews.app',
            ),
            CircleLayer(circles: circles),
            MarkerLayer(markers: markers),
          ],
        ),

        // ── Stats bar ──────────────────────────────────────────────────────
        Positioned(
          top: 12,
          left: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 12),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.whatshot, color: Color(0xFFE53935), size: 18),
                const SizedBox(width: 8),
                Text(
                  '${articles.length} articles on the map',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                // ── colour legend ─────────────────────────────────────────
                ...[
                  ('1+', const Color(0xFF42A5F5)),
                  ('10+', Colors.orange),
                  ('50+', const Color(0xFFE53935)),
                ].map(
                  (e) => Row(children: [
                    Container(
                        width: 10,
                        height: 10,
                        margin: const EdgeInsets.only(left: 8),
                        decoration: BoxDecoration(
                            color: e.$2, shape: BoxShape.circle)),
                    const SizedBox(width: 3),
                    Text(e.$1,
                        style:
                            const TextStyle(fontSize: 10, color: Colors.grey)),
                  ]),
                )
              ],
            ),
          ),
        ),

        // ── Article detail bottom sheet ────────────────────────────────────
        if (_selectedArticle != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _ArticleBottomCard(
              article: _selectedArticle!,
              onClose: () => setState(() => _selectedArticle = null),
            ),
          ),
      ],
    );
  }

  // ── Heat circles — colour based on viewCount ──────────────────────────────

  List<CircleMarker> _buildHeatCircles(List<GeoArticleEntity> articles) {
    return articles.map((a) {
      final color = _heatColor(a.viewCount);
      return CircleMarker(
        point: LatLng(a.lat, a.lng),
        radius: 28 + min(a.viewCount * 2.0, 50.0), // grows with views
        useRadiusInMeter: false,
        color: color.withValues(alpha: 0.30),
        borderColor: color.withValues(alpha: 0.65),
        borderStrokeWidth: 1.5,
      );
    }).toList();
  }

  List<Marker> _buildMarkers(List<GeoArticleEntity> articles) {
    return articles.map((a) {
      final color = _heatColor(a.viewCount);
      return Marker(
        point: LatLng(a.lat, a.lng),
        width: 28,
        height: 28,
        child: GestureDetector(
          onTap: () {
            setState(() => _selectedArticle = a);
            _mapController.move(LatLng(a.lat, a.lng), 6);
          },
          child: Container(
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                    color: color.withValues(alpha: 0.5), blurRadius: 8)
              ],
            ),
            child: const Icon(Icons.article, color: Colors.white, size: 14),
          ),
        ),
      );
    }).toList();
  }

  /// Maps viewCount to a heat colour: blue → green → orange → red.
  Color _heatColor(int viewCount) {
    if (viewCount >= 50) return const Color(0xFFE53935); // red
    if (viewCount >= 20) return Colors.deepOrange;
    if (viewCount >= 10) return Colors.orange;
    if (viewCount >= 5) return Colors.amber;
    if (viewCount >= 2) return Colors.lightGreen;
    return const Color(0xFF42A5F5); // blue — brand new article
  }
}

// ── Article bottom card ───────────────────────────────────────────────────────

class _ArticleBottomCard extends StatelessWidget {
  final GeoArticleEntity article;
  final VoidCallback onClose;

  const _ArticleBottomCard({required this.article, required this.onClose});

  Future<void> _openArticle() async {
    final uri = Uri.parse(article.url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: _openArticle,
      child: Container(
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.25), blurRadius: 20)
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                      onPressed: onClose,
                      icon: const Icon(Icons.close),
                      padding: EdgeInsets.zero),
                ],
              ),
              const SizedBox(height: 6),
              Row(children: [
                const Icon(Icons.location_on, size: 14, color: Color(0xFF667EEA)),
                const SizedBox(width: 4),
                Text(article.locationLabel,
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF667EEA))),
                const Spacer(),
                const Icon(Icons.visibility_outlined,
                    size: 13, color: Colors.grey),
                const SizedBox(width: 3),
                Text('${article.viewCount} views',
                    style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ]),
              if (article.description != null &&
                  article.description!.isNotEmpty) ...[  
                const SizedBox(height: 8),
                Text(
                  article.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.65)),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  FilledButton.icon(
                    onPressed: _openArticle,
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: const Text('Read Article'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF667EEA),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      textStyle: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── BLoC implementation ───────────────────────────────────────────────────────

class HeatmapBlocImpl extends Bloc<HeatmapEvent, HeatmapState> {
  final Future<List<GeoArticleEntity>> Function() _getAllGeoArticles;
  final GeoEnrichmentService _enrichment;

  HeatmapBlocImpl(this._getAllGeoArticles, this._enrichment)
      : super(const HeatmapInitial()) {
    on<LoadHeatmapEvent>(_onLoad);
  }

  Future<void> _onLoad(
      LoadHeatmapEvent event, Emitter<HeatmapState> emit) async {
    emit(const HeatmapLoading());
    try {
      // Await enrichment so the heatmap is populated on first open.
      // GeoEnrichmentService deduplicates so subsequent calls are instant.
      await _enrichment.enrich(batchSize: 30);
      final articles = await _getAllGeoArticles();
      emit(HeatmapLoaded(articles));
    } catch (e) {
      emit(HeatmapError(e.toString()));
    }
  }
}
