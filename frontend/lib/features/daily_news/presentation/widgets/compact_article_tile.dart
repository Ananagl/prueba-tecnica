import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/article.dart';

/// Compact horizontal article tile for the "Latest News" list.
///
/// Layout: title + time-ago on the left, square thumbnail on the right.
/// Matches a magazine-style latest-news feed design.
class CompactArticleTile extends StatelessWidget {
  final ArticleEntity article;
  final VoidCallback? onTap;

  const CompactArticleTile({Key? key, required this.article, this.onTap})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Text column ───────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.title ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Butler',
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      height: 1.3,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _buildSubtitle(),
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 14),

            // ── Thumbnail ─────────────────────────────────────────
            _buildThumbnail(context),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnail(BuildContext context) {
    final url = article.urlToImage;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 80,
        height: 80,
        child: (url == null || url.isEmpty)
            ? Container(
                color: Colors.grey.shade300,
                child: const Icon(Icons.image, color: Colors.grey),
              )
            : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  color: Colors.grey.shade200,
                  child: const Center(child: CupertinoActivityIndicator()),
                ),
                errorWidget: (_, __, ___) => Container(
                  color: Colors.grey.shade300,
                  child: const Icon(Icons.broken_image, color: Colors.grey),
                ),
              ),
      ),
    );
  }

  String _buildSubtitle() {
    final parts = <String>[];
    if (article.publishedAt != null && article.publishedAt!.isNotEmpty) {
      parts.add(_formatTimeAgo(article.publishedAt!));
    }
    if (article.author != null && article.author!.isNotEmpty) {
      parts.add(article.author!);
    }
    return parts.join(' · ');
  }

  /// Simple time-ago formatter from ISO 8601 date string.
  String _formatTimeAgo(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final diff = DateTime.now().difference(date);
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays < 7) return '${diff.inDays}d ago';
      return '${(diff.inDays / 7).floor()}w ago';
    } catch (_) {
      return dateString;
    }
  }
}
