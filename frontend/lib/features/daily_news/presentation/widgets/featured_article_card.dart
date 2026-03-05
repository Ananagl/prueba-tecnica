import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/article.dart';

/// Large hero-style card for the first article in the feed.
///
/// Displays a full-width image with a dark gradient overlay at the bottom,
/// a category badge in the top-left corner, and the headline overlaid at
/// the bottom.
class FeaturedArticleCard extends StatelessWidget {
  final ArticleEntity article;
  final VoidCallback? onTap;

  const FeaturedArticleCard({Key? key, required this.article, this.onTap})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        height: 220,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // ── Background image ────────────────────────────────
              _buildImage(),

              // ── Gradient overlay ────────────────────────────────
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.7),
                    ],
                    stops: const [0.35, 1.0],
                  ),
                ),
              ),

              // ── Category badge ──────────────────────────────────
              if (article.category != null)
                Positioned(
                  top: 14,
                  left: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _capitalize(article.category!),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),

              // ── Headline ────────────────────────────────────────
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Text(
                  article.title ?? '',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Butler',
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    final url = article.urlToImage;
    if (url == null || url.isEmpty) {
      return Container(color: Colors.grey.shade800);
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (_, __) => Container(
        color: Colors.grey.shade300,
        child: const Center(child: CupertinoActivityIndicator()),
      ),
      errorWidget: (_, __, ___) => Container(
        color: Colors.grey.shade800,
        child: const Icon(Icons.image_not_supported, color: Colors.white54),
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}
