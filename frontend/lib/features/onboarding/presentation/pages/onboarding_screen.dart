import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:lottie/lottie.dart';
import 'package:news_app_clean_architecture/config/theme/app_themes.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/complete_onboarding_usecase.dart';
import 'package:news_app_clean_architecture/injection_container.dart';

// ── Category card data ────────────────────────────────────────────────────────

class _CategoryData {
  final String id;
  final IconData icon;
  final String title;
  final String description;
  final String imageUrl;

  const _CategoryData({
    required this.id,
    required this.icon,
    required this.title,
    required this.description,
    required this.imageUrl,
  });
}

const _kCards = [
  _CategoryData(
    id: 'general',
    icon: Icons.public_rounded,
    title: 'World News',
    description:
        "Stay informed with today's most important stories from around the globe.",
    imageUrl:
        'https://images.unsplash.com/photo-1495020689067-958852a7765e?w=800&q=80',
  ),
  _CategoryData(
    id: 'technology',
    icon: Icons.computer_rounded,
    title: 'Technology',
    description:
        'Explore the latest in AI, startups, and the gadgets shaping tomorrow.',
    imageUrl:
        'https://images.unsplash.com/photo-1488590528505-98d2b5aba04b?w=800&q=80',
  ),
  _CategoryData(
    id: 'sports',
    icon: Icons.sports_soccer_rounded,
    title: 'Sports',
    description:
        'Catch every score, highlight, and moment from the sports you love.',
    imageUrl:
        'https://images.unsplash.com/photo-1517649763962-0c623066013b?w=800&q=80',
  ),
  _CategoryData(
    id: 'health',
    icon: Icons.favorite_rounded,
    title: 'Health',
    description:
        'Discover wellness tips, medical breakthroughs, and mental health insights.',
    imageUrl:
        'https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?w=800&q=80',
  ),
  _CategoryData(
    id: 'science',
    icon: Icons.science_rounded,
    title: 'Science',
    description:
        'Uncover discoveries from space exploration to climate research.',
    imageUrl:
        'https://images.unsplash.com/photo-1507413245164-6160d8298b31?w=800&q=80',
  ),
  _CategoryData(
    id: 'entertainment',
    icon: Icons.movie_rounded,
    title: 'Entertainment',
    description:
        'Your guide to movies, music, TV shows, and pop culture trends.',
    imageUrl:
        'https://images.unsplash.com/photo-1514306191717-452ec28c7814?w=800&q=80',
  ),
  _CategoryData(
    id: 'business',
    icon: Icons.trending_up_rounded,
    title: 'Business',
    description:
        'Track markets, economic shifts, and the startups disrupting industries.',
    imageUrl:
        'https://images.unsplash.com/photo-1590283603385-17ffb3a7f29f?w=800&q=80',
  ),
];

// ── Onboarding Screen ─────────────────────────────────────────────────────────

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final CardSwiperController _controller = CardSwiperController();
  final Set<String> _selected = {};
  int _currentIndex = 0;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ── Swipe logic ─────────────────────────────────────────────────────────────

  bool _onSwipe(int prev, int? next, CardSwiperDirection dir) {
    final category = _kCards[prev].id;
    setState(() {
      if (dir == CardSwiperDirection.right) {
        _selected.add(category);
      } else {
        _selected.remove(category);
      }
      _currentIndex = next ?? _kCards.length;
    });
    return true;
  }

  bool _onEnd() {
    setState(() => _currentIndex = _kCards.length);
    return true;
  }

  Future<void> _finish() async {
    setState(() => _saving = true);
    await sl<CompleteOnboardingUseCase>()(_selected.toList());
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
    }
  }

  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDone = _currentIndex >= _kCards.length;

    return Theme(
      data: darkTheme(),
      child: Scaffold(
        body: Container(
          // bg: linear-gradient(180deg, rgba(102,102,102,0) 0%, rgba(0,117,240,0.17) 100%), #10151D
          decoration: const BoxDecoration(
            color: Color(0xFF10151D),
            gradient: LinearGradient(
              colors: [
                Color.fromRGBO(102, 102, 102, 0.00),
                Color.fromRGBO(0, 117, 240, 0.17),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                _buildHeader(isDone),
                if (!isDone) ...[
                  const SizedBox(height: 16),
                  _buildProgressBar(),
                  const SizedBox(height: 8),
                  _buildHint(),
                ],
                Expanded(child: isDone ? _buildSummary() : _buildSwiper()),
                if (!isDone) _buildButtons(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDone) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Row(
        children: [
          RichText(
            text: const TextSpan(
              children: [
                TextSpan(
                  text: 'Sym',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                    color: Colors.white,
                  ),
                ),
                TextSpan(
                  text: 'News',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          if (!isDone)
            TextButton(
              onPressed: _finish,
              child: const Text(
                'Skip all',
                style: TextStyle(color: Colors.white54, fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    final progress = _currentIndex / _kCards.length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '$_currentIndex / ${_kCards.length}',
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOut,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 6,
                  backgroundColor: Colors.white.withValues(alpha: 0.12),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primary,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHint() {
    return const Padding(
      padding: EdgeInsets.only(top: 12),
      child: Text(
        '👉 Swipe right to follow • left to skip',
        style: TextStyle(color: Colors.white54, fontSize: 12),
      ),
    );
  }

  Widget _buildSwiper() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: CardSwiper(
        controller: _controller,
        cardsCount: _kCards.length,
        isLoop: false,
        onSwipe: _onSwipe,
        onEnd: _onEnd,
        numberOfCardsDisplayed: _kCards.length.clamp(1, 3),
        backCardOffset: const Offset(0, 24),
        padding: EdgeInsets.zero,
        cardBuilder: (ctx, index, xPct, yPct) {
          return _CategoryCard(data: _kCards[index], xPct: xPct.toDouble());
        },
      ),
    );
  }

  Widget _buildButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 48),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _ActionBtn(
            icon: Icons.close_rounded,
            color: const Color(0xFFFF4757),
            label: 'Skip',
            onTap: () => _controller.swipe(CardSwiperDirection.left),
          ),
          _ActionBtn(
            icon: Icons.favorite_rounded,
            color: const Color(0xFF2ED573),
            label: 'Follow',
            onTap: () => _controller.swipe(CardSwiperDirection.right),
            large: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    final selected = _selected.isNotEmpty ? _selected : {'general'};
    final selectedCards = selected
        .map((id) => _kCards.firstWhere((c) => c.id == id))
        .toList();

    return _SummaryView(
      selectedCards: selectedCards,
      saving: _saving,
      onFinish: _finish,
    );
  }
}

// ── Summary / Results Screen ──────────────────────────────────────────────────

class _SummaryView extends StatefulWidget {
  final List<_CategoryData> selectedCards;
  final bool saving;
  final VoidCallback onFinish;

  const _SummaryView({
    required this.selectedCards,
    required this.saving,
    required this.onFinish,
  });

  @override
  State<_SummaryView> createState() => _SummaryViewState();
}

class _SummaryViewState extends State<_SummaryView>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _lottieAnimationController;

  bool _hasTriggeredConfettiTimer = false;
  bool _shouldPlayConfetti = false;

  void _checkAndPlayConfetti() {
    if (_shouldPlayConfetti) {
      _lottieAnimationController.forward(from: 0.0);
      _shouldPlayConfetti = false; // Trigger only once
    }
  }

  // Entrance animations
  late final Animation<double> _titleOpacity;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _subtitleOpacity;
  late final Animation<double> _tagsOpacity;
  late final Animation<double> _buttonOpacity;
  late final Animation<Offset> _buttonSlide;

  @override
  void initState() {
    super.initState();

    _lottieAnimationController = AnimationController(vsync: this);

    // Entrance stagger: 3s total for highly distinct sequencing
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    _entranceController.addListener(() {
      if (!_hasTriggeredConfettiTimer && _entranceController.value >= 0.15) {
        _hasTriggeredConfettiTimer = true;
        _shouldPlayConfetti = true;
        _checkAndPlayConfetti();
      }
    });

    // 0.00–0.15: Title + confetti (0 - 450ms)
    _titleOpacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.15, curve: Curves.easeOut),
      ),
    );
    _titleSlide = Tween(begin: const Offset(0, 0.3), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.15, curve: Curves.easeOut),
      ),
    );

    // 0.10–0.25: Subtitle (300 - 750ms)
    _subtitleOpacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.10, 0.25, curve: Curves.easeOut),
      ),
    );

    // 0.25–0.75: Tags fade in (750 - 2250ms)
    _tagsOpacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.25, 0.75, curve: Curves.easeOut),
      ),
    );

    // 0.80–1.0: Button (2400 - 3000ms)
    _buttonOpacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.80, 1.0, curve: Curves.easeOut),
      ),
    );
    _buttonSlide = Tween(begin: const Offset(0, 0.5), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.80, 1.0, curve: Curves.easeOut),
      ),
    );

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _lottieAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _entranceController,
      builder: (context, _) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(flex: 2),

            // ── Confetti + Title ────────────────────────────────────────
            SlideTransition(
              position: _titleSlide,
              child: FadeTransition(
                opacity: _titleOpacity,
                child: _buildTitleWithConfetti(),
              ),
            ),

            const SizedBox(height: 12),

            // ── Subtitle ───────────────────────────────────────────────
            FadeTransition(
              opacity: _subtitleOpacity,
              child: Text(
                'Following ${widget.selectedCards.length} topic${widget.selectedCards.length == 1 ? '' : 's'}',
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),

            const SizedBox(height: 36),

            // ── Category tags ──────────────────────────────────────────
            FadeTransition(opacity: _tagsOpacity, child: _buildCategoryTags()),

            const Spacer(flex: 1),

            // ── Let's go button ────────────────────────────────────────
            SlideTransition(
              position: _buttonSlide,
              child: FadeTransition(
                opacity: _buttonOpacity,
                child: widget.saving
                    ? const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : _buildLetsGoButton(),
              ),
            ),

            const Spacer(flex: 1),
          ],
        );
      },
    );
  }

  Widget _buildTitleWithConfetti() {
    return SizedBox(
      height: 140,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Lottie confetti animation
          Positioned(
            top: -80, // moved higher up
            child: SizedBox(
              width: 450,
              height: 300,
              child: Lottie.asset(
                'assets/animations/confetti_network.json',
                controller: _lottieAnimationController,
                fit: BoxFit.contain,
                onLoaded: (composition) {
                  _lottieAnimationController.duration = composition.duration;
                },
              ),
            ),
          ),
          // Title text
          const Positioned(
            bottom: 0,
            child: Text(
              "You're all set!",
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTags() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        alignment: WrapAlignment.center,
        children: List.generate(widget.selectedCards.length, (index) {
          // Stagger each tag within the 0.25 - 0.75 animation window
          final tagDelay = index / max(widget.selectedCards.length, 1);
          final tagStart = 0.25 + (0.35 * tagDelay);
          final tagEnd = (tagStart + 0.15).clamp(0.25, 0.75);

          final tagSlide = Tween(begin: const Offset(0, 0.5), end: Offset.zero)
              .animate(
                CurvedAnimation(
                  parent: _entranceController,
                  curve: Interval(tagStart, tagEnd, curve: Curves.easeOutExpo),
                ),
              );

          final tagOpacity = Tween(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(
              parent: _entranceController,
              curve: Interval(tagStart, tagEnd, curve: Curves.easeOut),
            ),
          );

          final data = widget.selectedCards[index];

          return SlideTransition(
            position: tagSlide,
            child: FadeTransition(
              opacity: tagOpacity,
              child: _GlassmorphismTag(data: data),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildLetsGoButton() {
    final borderRadius = BorderRadius.circular(13.523);
    return Container(
      width: 220,
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFFEEF9FF),
        borderRadius: borderRadius,
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(182, 117, 222, 0.40),
            blurRadius: 42.258,
            offset: Offset(-16.903, -16.903),
          ),
          BoxShadow(
            color: Color.fromRGBO(98, 118, 224, 0.20),
            blurRadius: 50.71,
            offset: Offset(0, 16.903),
          ),
          BoxShadow(
            color: Color.fromRGBO(41, 142, 174, 0.80),
            blurRadius: 50.71,
            offset: Offset(0, 8.452),
          ),
          BoxShadow(
            color: Color.fromRGBO(255, 255, 255, 0.50),
            blurRadius: 8.452,
            blurStyle: BlurStyle.inner,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Layer 4: rgba(102, 129, 226, 0.81)
            Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: FractionalOffset(0.3381, 1.0938),
                  radius: 1.3571,
                  colors: [
                    Color.fromRGBO(102, 129, 226, 0.81),
                    Color.fromRGBO(102, 129, 226, 0.00),
                  ],
                  stops: [0.0, 0.9537],
                ),
              ),
            ),
            // Layer 3: #1D52A0
            Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: FractionalOffset(0.2017, -0.2266),
                  radius: 0.9305,
                  colors: [
                    Color(0xFF1D52A0),
                    Color.fromRGBO(29, 82, 160, 0.18),
                  ],
                  stops: [0.0, 1.0],
                ),
              ),
            ),
            // Layer 2: rgba(19, 229, 213, 0.50)
            Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: FractionalOffset(1.0511, -0.1562),
                  radius: 1.7239,
                  colors: [
                    Color.fromRGBO(19, 229, 213, 0.50),
                    Color.fromRGBO(19, 229, 213, 0.06),
                  ],
                  stops: [0.1966, 0.7106],
                ),
              ),
            ),
            // Layer 1: White radial gradient
            Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: FractionalOffset(0.50, 0.1719),
                  radius: 1.1023,
                  colors: [
                    Color.fromRGBO(255, 255, 255, 0.04),
                    Color.fromRGBO(255, 255, 255, 0.04),
                  ],
                  stops: [0.0, 1.0],
                ),
              ),
            ),
            // Text & Interaction
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onFinish,
                child: const Center(
                  child: Text(
                    "Let's go!",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.5,
                      shadows: [
                        Shadow(
                          color: Color.fromRGBO(0, 0, 0, 0.3),
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Glassmorphism category tag ────────────────────────────────────────────────

class _GlassmorphismTag extends StatelessWidget {
  final _CategoryData data;

  const _GlassmorphismTag({required this.data});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20.538),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10.27, sigmaY: 10.27),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.538),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.fromRGBO(172, 212, 255, 0.33),
                Color.fromRGBO(69, 158, 251, 0.33),
              ],
            ),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(151, 216, 226, 0.24),
                blurRadius: 1.984,
                spreadRadius: 0,
                offset: Offset(0, 3.779),
                blurStyle: BlurStyle.inner,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(data.icon, color: Colors.white, size: 16),
              const SizedBox(width: 8),
              Text(
                data.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Individual category card ──────────────────────────────────────────────────

class _CategoryCard extends StatelessWidget {
  final _CategoryData data;
  final double xPct;

  const _CategoryCard({required this.data, required this.xPct});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.5),
          width: 2,
        ),
        boxShadow: [
          // Soft blue glow around the card edges
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 16,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Image + glassmorphism tag ──────────────────────────────────
          Expanded(
            child: Stack(
              children: [
                // Full-bleed image
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(22),
                    topRight: Radius.circular(22),
                  ),
                  child: Image.network(
                    data.imageUrl,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFF2C2C2E),
                      child: Center(
                        child: Icon(data.icon, size: 64, color: Colors.white24),
                      ),
                    ),
                  ),
                ),

                // Glassmorphism tag — bottom-left of the image
                Positioned(
                  left: 14,
                  bottom: 14,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(21.739),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10.87, sigmaY: 10.87),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(21.739),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color.fromRGBO(255, 255, 255, 0.26),
                              Color.fromRGBO(255, 255, 255, 0.07),
                            ],
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(data.icon, color: Colors.white, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              data.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // FOLLOW overlay (swiping right)
                if (xPct > 0.05)
                  Positioned(
                    top: 32,
                    left: 24,
                    child: Transform.rotate(
                      angle: -0.3,
                      child: Opacity(
                        opacity: (xPct * 2).clamp(0.0, 1.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: const Color(0xFF2ED573),
                              width: 3,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'FOLLOW',
                            style: TextStyle(
                              color: Color(0xFF2ED573),
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                // SKIP overlay (swiping left)
                if (xPct < -0.05)
                  Positioned(
                    top: 32,
                    right: 24,
                    child: Transform.rotate(
                      angle: 0.3,
                      child: Opacity(
                        opacity: (xPct.abs() * 2).clamp(0.0, 1.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: const Color(0xFFFF4757),
                              width: 3,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'SKIP',
                            style: TextStyle(
                              color: Color(0xFFFF4757),
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // ── Description below the image ───────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
            child: Text(
              data.description,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Action button (Skip / Follow) ─────────────────────────────────────────────

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;
  final bool large;

  const _ActionBtn({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    final size = large ? 64.0 : 52.0;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 2.5),
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 12),
              ],
            ),
            child: Icon(icon, color: color, size: large ? 32 : 26),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
