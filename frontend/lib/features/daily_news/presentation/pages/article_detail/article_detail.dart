import 'dart:ui' show lerpDouble;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../../injection_container.dart';
import '../../../domain/entities/article.dart';
import '../../bloc/article/local/local_article_bloc.dart';
import '../../bloc/article/local/local_article_event.dart';
import '../../bloc/article/local/local_article_state.dart';
import '../../bloc/summary/summary_bloc.dart';

class ArticleDetailsView extends StatefulWidget {
  final ArticleEntity? article;
  const ArticleDetailsView({super.key, this.article});

  @override
  State<ArticleDetailsView> createState() => _ArticleDetailsViewState();
}

class _ArticleDetailsViewState extends State<ArticleDetailsView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _foldCtrl;
  bool _isFolded = false;
  bool _isPinching = false;
  bool _summaryDispatched = false;
  double _lastHapticTier = 0.0;
  bool _isSaved = false;

  static const double _commitThreshold = 0.55;

  @override
  void initState() {
    super.initState();
    _foldCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
  }

  @override
  void dispose() {
    _foldCtrl.dispose();
    super.dispose();
  }

  // ── Gesture handling ──────────────────────────────────────────────────────

  void _onScaleStart(ScaleStartDetails _) {
    if (_isFolded) return;
    _isPinching = true;
    _lastHapticTier = 0.0;
  }

  void _onScaleUpdate(ScaleUpdateDetails d) {
    if (_isFolded || !_isPinching) return;
    final progress = ((1.0 - d.scale) / 0.45).clamp(0.0, 1.0);
    _foldCtrl.value = progress;
    _tickHaptic(progress);
  }

  void _onScaleEnd(ScaleEndDetails _, SummaryBloc bloc) {
    if (_isFolded) return;
    _isPinching = false;

    if (_foldCtrl.value >= _commitThreshold) {
      HapticFeedback.heavyImpact();
      _foldCtrl.animateTo(
        1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
      setState(() => _isFolded = true);
      if (!_summaryDispatched) {
        _summaryDispatched = true;
        bloc.add(SummarizeArticle(widget.article!));
      }
    } else {
      HapticFeedback.lightImpact();
      _foldCtrl.animateTo(
        0.0,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutBack,
      );
    }
  }

  void _tickHaptic(double p) {
    for (final t in [0.25, 0.50, 0.75, 1.0]) {
      if (p >= t && _lastHapticTier < t) {
        _lastHapticTier = t;
        t >= 0.75
            ? HapticFeedback.mediumImpact()
            : HapticFeedback.selectionClick();
      }
    }
  }

  void _unfold(SummaryBloc bloc) {
    HapticFeedback.lightImpact();
    _foldCtrl.animateTo(
      0.0,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutBack,
    );
    setState(() {
      _isFolded = false;
      _summaryDispatched = false;
      _lastHapticTier = 0.0;
    });
    bloc.add(const DismissSummary());
  }

  /// Check the bloc's saved articles list to determine if this article
  /// is already bookmarked.
  void _checkIfSaved(BuildContext blocContext) {
    final state = blocContext.read<LocalArticleBloc>().state;
    if (state is LocalArticlesDone) {
      final saved = state.articles ?? [];
      final alreadySaved = saved.any(
        (a) =>
            a.title == widget.article?.title &&
            a.publishedAt == widget.article?.publishedAt,
      );
      if (alreadySaved != _isSaved) {
        setState(() => _isSaved = alreadySaved);
      }
    }
  }

  /// Toggle save / unsave.
  void _toggleSave(BuildContext blocContext) {
    final bloc = blocContext.read<LocalArticleBloc>();
    if (_isSaved) {
      bloc.add(RemoveArticle(widget.article!));
      setState(() => _isSaved = false);
      _showSnackBar(
        blocContext,
        'Article removed from saved',
        Icons.bookmark_border_rounded,
      );
    } else {
      bloc.add(SaveArticle(widget.article!));
      setState(() => _isSaved = true);
      _showSnackBar(blocContext, 'Article saved!', Icons.bookmark_rounded);
    }
  }

  /// Custom rounded bouncy snackbar.
  void _showSnackBar(BuildContext context, String message, IconData icon) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Theme.of(context).colorScheme.primary,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 8,
        animation: CurvedAnimation(
          parent: const AlwaysStoppedAnimation(1),
          curve: Curves.easeOutBack,
        ),
        dismissDirection: DismissDirection.horizontal,
      ),
    );
  }

  /// Open the article's original source URL in the browser.
  Future<void> _openSource() async {
    final urlString = widget.article?.url;
    if (urlString == null || urlString.isEmpty) return;
    final uri = Uri.tryParse(urlString);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) {
            final bloc = sl<LocalArticleBloc>();
            // Fetch saved articles so we can check if this article is bookmarked.
            bloc.add(const GetSavedArticles());
            return bloc;
          },
        ),
        BlocProvider(create: (_) => sl<SummaryBloc>()),
      ],
      child: Builder(
        builder: (ctx) {
          final summaryBloc = ctx.read<SummaryBloc>();
          return BlocListener<LocalArticleBloc, LocalArticlesState>(
            listener: (blocCtx, state) {
              // Update saved state whenever the local articles list changes.
              _checkIfSaved(blocCtx);
            },
            child: Scaffold(
              extendBodyBehindAppBar: true,
              body: GestureDetector(
                onScaleStart: _onScaleStart,
                onScaleUpdate: _onScaleUpdate,
                onScaleEnd: (d) => _onScaleEnd(d, summaryBloc),
                child: AnimatedBuilder(
                  animation: _foldCtrl,
                  builder: (_, __) {
                    return SingleChildScrollView(
                      physics: _isPinching
                          ? const NeverScrollableScrollPhysics()
                          : null,
                      child: Column(
                        children: [
                          _buildFoldedArticle(ctx),
                          if (_isFolded)
                            _InlineSummary(
                              onUnfold: () => _unfold(summaryBloc),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFoldedArticle(BuildContext blocContext) {
    final v = _foldCtrl.value;
    final scale = lerpDouble(1.0, 0.55, v)!;
    final rotateX = lerpDouble(0, 0.6, v)!;
    final translateY = lerpDouble(0, -40, v)!;
    final radius = lerpDouble(0, 20, v)!;

    final cardHeight = _isFolded
        ? MediaQuery.of(blocContext).size.height * 0.28
        : null;

    return Transform.translate(
      offset: Offset(0, translateY),
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0015)
          ..rotateX(rotateX)
          // ignore: deprecated_member_use
          ..scale(scale, scale, 1.0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Container(
            height: cardHeight,
            decoration: BoxDecoration(
              boxShadow: v > 0.01
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12 * v),
                        blurRadius: 20 * v,
                        offset: Offset(0, 10 * v),
                      ),
                    ]
                  : [],
            ),
            child: Opacity(
              opacity: lerpDouble(1.0, 0.85, v)!,
              child: Container(
                color: Theme.of(blocContext).scaffoldBackgroundColor,
                child: _isFolded
                    ? _buildArticleBodyCompact()
                    : _buildArticleBodyFull(blocContext),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Full article layout (normal state).
  Widget _buildArticleBodyFull(BuildContext blocContext) {
    final colorScheme = Theme.of(blocContext).colorScheme;
    final article = widget.article!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Hero image with overlay buttons (rounded bottom) ──────
        _HeroImageSection(
          imageUrl: article.urlToImage,
          isSaved: _isSaved,
          onBack: () => Navigator.pop(blocContext),
          onSave: () => _toggleSave(blocContext),
        ),

        // ── Category badge ────────────────────────────────────────
        if (article.category != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _capitalize(article.category!),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),

        // ── Title ─────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Text(
            article.title ?? '',
            style: TextStyle(
              fontFamily: 'Butler',
              fontSize: 24,
              fontWeight: FontWeight.w900,
              height: 1.25,
              color: colorScheme.onSurface,
            ),
          ),
        ),

        // ── Pinch-to-summarize hint (below title) ─────────────────
        if (!_isFolded)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Row(
              children: [
                Icon(
                  Icons.pinch_rounded,
                  size: 14,
                  color: colorScheme.onSurface.withValues(alpha: 0.35),
                ),
                const SizedBox(width: 6),
                Text(
                  'Pinch to summarize',
                  style: TextStyle(
                    fontSize: 11,
                    color: colorScheme.onSurface.withValues(alpha: 0.35),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

        // ── Published date ────────────────────────────────────────
        if (article.publishedAt != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Text(
              _formatDate(article.publishedAt),
              style: TextStyle(
                fontSize: 13,
                color: colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ),

        // ── Divider ───────────────────────────────────────────────
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Divider(height: 1),
        ),

        // ── Article body text ─────────────────────────────────────
        if (article.description != null && article.description!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              article.description!,
              style: TextStyle(
                fontSize: 15,
                height: 1.7,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        if (article.content != null && article.content!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Text(
              article.content!,
              style: TextStyle(
                fontSize: 15,
                height: 1.7,
                color: colorScheme.onSurface,
              ),
            ),
          ),

        // ── Read on original source button ────────────────────────
        if (article.url != null && article.url!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _openSource,
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: const Text('Read full article on source'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colorScheme.primary,
                  side: BorderSide(
                    color: colorScheme.primary.withValues(alpha: 0.4),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ),

        // Bottom padding
        SizedBox(height: MediaQuery.of(blocContext).padding.bottom + 32),
      ],
    );
  }

  /// Compact preview visible in the folded card header.
  Widget _buildArticleBodyCompact() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.article!.urlToImage != null)
          SizedBox(
            width: double.infinity,
            height: 100,
            child: CachedNetworkImage(
              imageUrl: widget.article!.urlToImage!,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) =>
                  Container(color: Colors.grey.shade800),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            widget.article!.title!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '';
    try {
      final date = DateTime.parse(dateString);
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    } catch (_) {
      return dateString;
    }
  }
}

// ── Hero image with overlaid back/save buttons (rounded bottom corners) ──────

class _HeroImageSection extends StatelessWidget {
  final String? imageUrl;
  final bool isSaved;
  final VoidCallback onBack;
  final VoidCallback onSave;

  const _HeroImageSection({
    required this.imageUrl,
    required this.isSaved,
    required this.onBack,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(28),
        bottomRight: Radius.circular(28),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 320,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // ── Image ─────────────────────────────────────────────
            _buildImage(),

            // ── Gradient for top buttons readability ──────────────
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: topPadding + 60,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.45),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // ── Back button ───────────────────────────────────────
            Positioned(
              top: topPadding + 8,
              left: 12,
              child: _CircleButton(
                icon: Icons.arrow_back_ios_new_rounded,
                onTap: onBack,
              ),
            ),

            // ── Save / Share buttons ──────────────────────────────
            Positioned(
              top: topPadding + 8,
              right: 12,
              child: Row(
                children: [
                  _CircleButton(
                    icon: isSaved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    onTap: onSave,
                  ),
                  const SizedBox(width: 8),
                  _CircleButton(icon: Icons.share_outlined, onTap: () {}),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return Container(color: Colors.grey.shade800);
    }
    return CachedNetworkImage(
      imageUrl: imageUrl!,
      fit: BoxFit.cover,
      placeholder: (_, __) => Container(
        color: Colors.grey.shade300,
        child: const Center(child: CupertinoActivityIndicator()),
      ),
      errorWidget: (_, __, ___) => Container(
        color: Colors.grey.shade800,
        child: const Icon(
          Icons.image_not_supported,
          color: Colors.white54,
          size: 48,
        ),
      ),
    );
  }
}

// ── Translucent circle button ─────────────────────────────────────────────────

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.3),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}

// ── Inline summary (lives below the folded card, NOT a modal) ───────────────

class _InlineSummary extends StatelessWidget {
  final VoidCallback onUnfold;
  const _InlineSummary({required this.onUnfold});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      child: BlocBuilder<SummaryBloc, SummaryState>(
        builder: (context, state) {
          if (state is SummaryLoading) return _buildLoading(context);
          if (state is SummaryLoaded) return _buildSummary(context, state);
          if (state is SummaryError) return _buildError(context, state);
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildLoading(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        const SizedBox(height: 24),
        SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            valueColor: AlwaysStoppedAnimation(colorScheme.primary),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Summarizing with AI…',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: colorScheme.onSurface.withValues(alpha: 0.55),
          ),
        ),
      ],
    );
  }

  Widget _buildSummary(BuildContext context, SummaryLoaded state) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'AI Summary',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
                color: colorScheme.onSurface,
              ),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: onUnfold,
              icon: const Icon(Icons.unfold_more_rounded, size: 16),
              label: const Text(
                'Unfold',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              style: TextButton.styleFrom(foregroundColor: colorScheme.primary),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          state.summary.text,
          style: TextStyle(
            fontSize: 15,
            height: 1.6,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 24),
        if (state.summary.keyPoints.isNotEmpty) ...[
          Text(
            'Key Points',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface.withValues(alpha: 0.87),
            ),
          ),
          const SizedBox(height: 12),
          ...state.summary.keyPoints.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(top: 7, right: 10),
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      p,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        Center(
          child: TextButton.icon(
            onPressed: onUnfold,
            icon: const Icon(Icons.keyboard_arrow_up_rounded),
            label: const Text('Back to full article'),
            style: TextButton.styleFrom(foregroundColor: colorScheme.primary),
          ),
        ),
      ],
    );
  }

  Widget _buildError(BuildContext context, SummaryError state) {
    return Column(
      children: [
        const SizedBox(height: 24),
        const Icon(Icons.error_outline_rounded, color: Colors.red, size: 32),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            state.message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Colors.red),
          ),
        ),
        const SizedBox(height: 16),
        TextButton(onPressed: onUnfold, child: const Text('Dismiss')),
      ],
    );
  }
}
