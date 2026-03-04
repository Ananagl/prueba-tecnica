import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/complete_onboarding_usecase.dart';
import 'package:news_app_clean_architecture/injection_container.dart';

// ── Category card data ────────────────────────────────────────────────────────

class _CategoryData {
  final String id;
  final String emoji;
  final String title;
  final String tagline;
  final List<String> chips;
  final List<Color> gradient;
  const _CategoryData({
    required this.id,
    required this.emoji,
    required this.title,
    required this.tagline,
    required this.chips,
    required this.gradient,
  });
}

const _kCards = [
  _CategoryData(
    id: 'general',
    emoji: '🌍',
    title: 'World News',
    tagline: "Today's top stories",
    chips: ['Breaking', 'Nation', 'Global'],
    gradient: [Color(0xFF667EEA), Color(0xFF764BA2)],
  ),
  _CategoryData(
    id: 'technology',
    emoji: '💻',
    title: 'Technology',
    tagline: "What's shipping next",
    chips: ['AI', 'Startups', 'Gadgets'],
    gradient: [Color(0xFF11998E), Color(0xFF38EF7D)],
  ),
  _CategoryData(
    id: 'sports',
    emoji: '⚽',
    title: 'Sports',
    tagline: 'Scores & highlights',
    chips: ['Football', 'F1', 'Olympics'],
    gradient: [Color(0xFFFC4A1A), Color(0xFFF7B733)],
  ),
  _CategoryData(
    id: 'health',
    emoji: '💊',
    title: 'Health',
    tagline: 'Body & mind',
    chips: ['Wellness', 'Research', 'Mental'],
    gradient: [Color(0xFFDA22FF), Color(0xFF9733EE)],
  ),
  _CategoryData(
    id: 'science',
    emoji: '🔬',
    title: 'Science',
    tagline: 'Discoveries & breakthroughs',
    chips: ['Space', 'Climate', 'Biology'],
    gradient: [Color(0xFF1CB5E0), Color(0xFF000851)],
  ),
  _CategoryData(
    id: 'entertainment',
    emoji: '🎬',
    title: 'Entertainment',
    tagline: 'Culture & celebrity',
    chips: ['Movies', 'Music', 'TV'],
    gradient: [Color(0xFFFF512F), Color(0xFFDD2476)],
  ),
  _CategoryData(
    id: 'business',
    emoji: '📈',
    title: 'Business',
    tagline: 'Markets & economy',
    chips: ['Stocks', 'Finance', 'Startups'],
    gradient: [Color(0xFF2C3E50), Color(0xFF4CA1AF)],
  ),
];

// ── Screen ────────────────────────────────────────────────────────────────────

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
      // Navigate to '/' which routes.dart maps to DailyNews.
      // pushNamedAndRemoveUntil clears the entire stack so the back
      // button cannot return to onboarding.
      Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
    }
  }

  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDone = _currentIndex >= _kCards.length;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F0C29), Color(0xFF302B63), Color(0xFF24243E)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(isDone),
              if (!isDone) ...[
                _buildProgressDots(),
                const SizedBox(height: 8),
                _buildHint(),
              ],
              Expanded(
                child: isDone ? _buildSummary() : _buildSwiper(),
              ),
              if (!isDone) _buildButtons(),
              const SizedBox(height: 24),
            ],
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
            text: const TextSpan(children: [
              TextSpan(
                text: 'Sym',
                style: TextStyle(
                    fontFamily: 'Muli',
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                    color: Colors.white),
              ),
              TextSpan(
                text: 'News',
                style: TextStyle(
                    fontFamily: 'Muli',
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                    color: Color(0xFF667EEA)),
              ),
            ]),
          ),
          const Spacer(),
          if (!isDone)
            TextButton(
              onPressed: _finish,
              child: const Text('Skip all',
                  style: TextStyle(color: Colors.white54, fontSize: 13)),
            ),
        ],
      ),
    );
  }

  Widget _buildProgressDots() {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(_kCards.length, (i) {
          final active = i == _currentIndex;
          final done = i < _currentIndex;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: active ? 20 : 8,
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: done
                  ? const Color(0xFF667EEA)
                  : active
                      ? Colors.white
                      : Colors.white24,
              borderRadius: BorderRadius.circular(4),
            ),
          );
        }),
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
          return _CategoryCard(
            data: _kCards[index],
            xPct: xPct.toDouble(),
          );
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
          // NOPE
          _ActionBtn(
            icon: Icons.close_rounded,
            color: const Color(0xFFFF4757),
            label: 'Skip',
            onTap: () => _controller.swipe(CardSwiperDirection.left),
          ),
          // LIKE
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
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('🎉', style: TextStyle(fontSize: 56)),
        const SizedBox(height: 16),
        const Text(
          "You're all set!",
          style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          "Following ${selected.length} topic${selected.length == 1 ? '' : 's'}",
          style: const TextStyle(color: Colors.white60, fontSize: 15),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: selected.map((cat) {
            final data = _kCards.firstWhere((c) => c.id == cat,
                orElse: () => _kCards.first);
            return Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: data.gradient),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${data.emoji}  ${data.title}',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 40),
        SizedBox(
          width: 220,
          height: 52,
          child: _saving
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white))
              : ElevatedButton(
                  onPressed: _finish,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF667EEA),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26)),
                  ),
                  child: const Text(
                    "Let's go!  →",
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white),
                  ),
                ),
        ),
      ],
    );
  }
}

// ── Individual category card ──────────────────────────────────────────────────

class _CategoryCard extends StatelessWidget {
  final _CategoryData data;
  final double xPct; // -1.0 (full left) to 1.0 (full right)
  const _CategoryCard({required this.data, required this.xPct});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Card body
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: data.gradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: data.gradient.last.withValues(alpha: 0.4),
                blurRadius: 24,
                offset: const Offset(0, 8),
              )
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(data.emoji, style: const TextStyle(fontSize: 80)),
              const SizedBox(height: 20),
              Text(
                data.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                data.tagline,
                style: const TextStyle(
                    color: Colors.white70, fontSize: 15),
              ),
              const SizedBox(height: 28),
              Wrap(
                spacing: 8,
                children: data.chips
                    .map((chip) => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(chip,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13)),
                        ))
                    .toList(),
              ),
            ],
          ),
        ),

        // LIKE overlay (swiping right)
        if (xPct > 0.05)
          Positioned(
            top: 32,
            left: 24,
            child: Transform.rotate(
              angle: -0.3,
              child: Opacity(
                opacity: (xPct * 2).clamp(0.0, 1.0),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFF2ED573), width: 3),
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

        // NOPE overlay (swiping left)
        if (xPct < -0.05)
          Positioned(
            top: 32,
            right: 24,
            child: Transform.rotate(
              angle: 0.3,
              child: Opacity(
                opacity: (xPct.abs() * 2).clamp(0.0, 1.0),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFFF4757), width: 3),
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
    );
  }
}

// ── Action button (NOPE / LIKE) ───────────────────────────────────────────────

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
                BoxShadow(
                    color: color.withValues(alpha: 0.3), blurRadius: 12)
              ],
            ),
            child: Icon(icon, color: color, size: large ? 32 : 26),
          ),
          const SizedBox(height: 6),
          Text(label,
              style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
