import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ionicons/ionicons.dart';
import '../../../../../injection_container.dart';
import '../../../domain/entities/article.dart';
import '../../bloc/article/local/local_article_bloc.dart';
import '../../bloc/article/local/local_article_event.dart';
import '../../bloc/summary/summary_bloc.dart';

class ArticleDetailsView extends StatefulWidget {
  final ArticleEntity? article;
  const ArticleDetailsView({Key? key, this.article}) : super(key: key);

  @override
  State<ArticleDetailsView> createState() => _ArticleDetailsViewState();
}

class _ArticleDetailsViewState extends State<ArticleDetailsView>
    with SingleTickerProviderStateMixin {
  // ── Animation ─────────────────────────────────────────────────────────────
  late final AnimationController _foldController;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _slideAnim;
  late final Animation<double> _rotateAnim;

  bool _isFolded = false;
  bool _pinchTriggered = false;

  @override
  void initState() {
    super.initState();
    _foldController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _scaleAnim = Tween(begin: 1.0, end: 0.82).animate(
      CurvedAnimation(parent: _foldController, curve: Curves.easeInBack),
    );
    _slideAnim = Tween(begin: 0.0, end: -120.0).animate(
      CurvedAnimation(parent: _foldController, curve: Curves.easeInBack),
    );
    _rotateAnim = Tween(begin: 0.0, end: 0.06).animate(
      CurvedAnimation(parent: _foldController, curve: Curves.easeInBack),
    );

    _foldController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _isFolded = true);
      } else if (status == AnimationStatus.dismissed) {
        setState(() {
          _isFolded = false;
          _pinchTriggered = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _foldController.dispose();
    super.dispose();
  }

  // ── Pinch detection ───────────────────────────────────────────────────────

  void _onScaleUpdate(ScaleUpdateDetails details, SummaryBloc summaryBloc) {
    // Pinch in (scale < 0.75) triggers summarize — only once per fold cycle
    if (details.scale < 0.75 && !_pinchTriggered) {
      _pinchTriggered = true;

      // Haptic feedback — makes it feel tactile
      HapticFeedback.mediumImpact();

      // Start fold animation immediately (doesn't wait for AI)
      _foldController.forward();

      // Dispatch AI summarization in parallel
      summaryBloc.add(SummarizeArticle(widget.article!));
    }
  }

  void _unfold(SummaryBloc summaryBloc) {
    _foldController.reverse();
    summaryBloc.add(const DismissSummary());
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<LocalArticleBloc>()),
        BlocProvider(create: (_) => sl<SummaryBloc>()),
      ],
      child: Builder(builder: (ctx) {
        final summaryBloc = ctx.read<SummaryBloc>();
        return Scaffold(
          appBar: _buildAppBar(),
          body: GestureDetector(
            onScaleUpdate: (d) => _onScaleUpdate(d, summaryBloc),
            child: Stack(
              children: [
                // ── Foldable article content ────────────────────────────
                AnimatedBuilder(
                  animation: _foldController,
                  builder: (_, child) {
                    return Transform.translate(
                      offset: Offset(0, _slideAnim.value),
                      child: Transform(
                        alignment: Alignment.topCenter,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001) // 3D perspective
                          ..rotateX(_rotateAnim.value)
                          ..scale(_scaleAnim.value),
                        child: child,
                      ),
                    );
                  },
                  child: _buildArticleBody(),
                ),

                // ── Summary overlay ─────────────────────────────────────
                if (_isFolded || _foldController.isAnimating)
                  _SummaryOverlay(
                    onDismiss: () => _unfold(summaryBloc),
                    foldProgress: _foldController,
                  ),
              ],
            ),
          ),
          floatingActionButton: _isFolded ? null : _buildFAB(),
        );
      }),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      leading: Builder(
        builder: (context) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.pop(context),
          child: const Icon(Ionicons.chevron_back, color: Colors.black),
        ),
      ),
      actions: [
        if (!_isFolded)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.pinch_rounded,
                    size: 16, color: Colors.black38),
                const SizedBox(width: 4),
                Text('Pinch to summarize',
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.black38,
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildArticleBody() {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildArticleTitleAndDate(),
          _buildArticleImage(),
          _buildArticleDescription(),
        ],
      ),
    );
  }

  Widget _buildArticleTitleAndDate() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.article!.title!,
            style: const TextStyle(
                fontFamily: 'Butler',
                fontSize: 20,
                fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Ionicons.time_outline, size: 16),
              const SizedBox(width: 4),
              Text(
                widget.article!.publishedAt!,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildArticleImage() {
    return Container(
      width: double.maxFinite,
      height: 250,
      margin: const EdgeInsets.only(top: 14),
      child: Image.network(widget.article!.urlToImage!, fit: BoxFit.cover),
    );
  }

  Widget _buildArticleDescription() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      child: Text(
        '${widget.article!.description ?? ''}\n\n${widget.article!.content ?? ''}',
        style: const TextStyle(fontSize: 16),
      ),
    );
  }

  Widget _buildFAB() {
    return Builder(
      builder: (context) => FloatingActionButton(
        onPressed: () {
          BlocProvider.of<LocalArticleBloc>(context)
              .add(SaveArticle(widget.article!));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Colors.black,
              content: Text('Article saved successfully.'),
            ),
          );
        },
        child: const Icon(Ionicons.bookmark, color: Colors.white),
      ),
    );
  }
}

// ── Summary overlay widget ──────────────────────────────────────────────────

class _SummaryOverlay extends StatelessWidget {
  final VoidCallback onDismiss;
  final Animation<double> foldProgress;
  const _SummaryOverlay({required this.onDismiss, required this.foldProgress});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: foldProgress,
      builder: (_, __) {
        // Only show content after fold is past 60%
        final opacity = ((foldProgress.value - 0.6) / 0.4).clamp(0.0, 1.0);
        return Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          top: MediaQuery.of(context).size.height * 0.25,
          child: Opacity(
            opacity: opacity,
            child: GestureDetector(
              onTap: onDismiss,
              onVerticalDragEnd: (d) {
                if (d.primaryVelocity != null && d.primaryVelocity! > 100) {
                  onDismiss();
                }
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(28)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 20,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: BlocBuilder<SummaryBloc, SummaryState>(
                  builder: (context, state) {
                    if (state is SummaryLoading) {
                      return _buildLoading();
                    }
                    if (state is SummaryLoaded) {
                      return _buildSummaryContent(context, state);
                    }
                    if (state is SummaryError) {
                      return _buildError(context, state);
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoading() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          _buildHandle(),
          const SizedBox(height: 32),
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation(Color(0xFF667EEA)),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Summarizing with AI…',
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryContent(BuildContext context, SummaryLoaded state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: _buildHandle()),
          const SizedBox(height: 20),

          // Header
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
                child: const Icon(Icons.auto_awesome_rounded,
                    color: Colors.white, size: 18),
              ),
              const SizedBox(width: 12),
              const Text(
                'AI Summary',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: onDismiss,
                icon: const Icon(Icons.unfold_more_rounded, size: 16),
                label: const Text('Unfold',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF667EEA),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Summary text
          Text(
            state.summary.text,
            style: const TextStyle(fontSize: 15, height: 1.6),
          ),
          const SizedBox(height: 24),

          // Key points
          if (state.summary.keyPoints.isNotEmpty) ...[
            const Text(
              'Key Points',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87),
            ),
            const SizedBox(height: 12),
            ...state.summary.keyPoints.map((point) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.only(top: 7, right: 10),
                        decoration: const BoxDecoration(
                          color: Color(0xFF667EEA),
                          shape: BoxShape.circle,
                        ),
                      ),
                      Expanded(
                        child: Text(point,
                            style: const TextStyle(
                                fontSize: 14, height: 1.5)),
                      ),
                    ],
                  ),
                )),
          ],

          const SizedBox(height: 16),
          // Hint
          Center(
            child: Text(
              'Tap or swipe down to return to article',
              style: TextStyle(
                  fontSize: 11,
                  color: Colors.black38,
                  fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, SummaryError state) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          _buildHandle(),
          const SizedBox(height: 32),
          const Icon(Icons.error_outline_rounded,
              color: Colors.red, size: 32),
          const SizedBox(height: 12),
          Text(
            state.message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: Colors.red),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: onDismiss,
            child: const Text('Dismiss'),
          ),
        ],
      ),
    );
  }

  Widget _buildHandle() {
    return Container(
      width: 36,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
