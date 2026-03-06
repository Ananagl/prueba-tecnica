import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:news_app_clean_architecture/config/theme/app_themes.dart';
import 'package:news_app_clean_architecture/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/complete_onboarding_usecase.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_preferences.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/article/remote/remote_article_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/article/remote/remote_article_event.dart';
import 'package:news_app_clean_architecture/injection_container.dart';

class _CategoryMeta {
  final String id;
  final String emoji;
  final String label;
  final List<Color> gradient;
  final String imageUrl;
  const _CategoryMeta({
    required this.id,
    required this.emoji,
    required this.label,
    required this.gradient,
    required this.imageUrl,
  });
}

const _kCategories = [
  _CategoryMeta(
    id: 'general',
    emoji: '🌍',
    label: 'World News',
    gradient: [Color(0xFF667EEA), Color(0xFF764BA2)],
    imageUrl:
        'https://images.unsplash.com/photo-1495020689067-958852a7765e?w=800&q=80',
  ),
  _CategoryMeta(
    id: 'technology',
    emoji: '💻',
    label: 'Technology',
    gradient: [Color(0xFF11998E), Color(0xFF38EF7D)],
    imageUrl:
        'https://images.unsplash.com/photo-1488590528505-98d2b5aba04b?w=800&q=80',
  ),
  _CategoryMeta(
    id: 'sports',
    emoji: '⚽',
    label: 'Sports',
    gradient: [Color(0xFFFC4A1A), Color(0xFFF7B733)],
    imageUrl:
        'https://images.unsplash.com/photo-1517649763962-0c623066013b?w=800&q=80',
  ),
  _CategoryMeta(
    id: 'health',
    emoji: '💊',
    label: 'Health',
    gradient: [Color(0xFFDA22FF), Color(0xFF9733EE)],
    imageUrl:
        'https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?w=800&q=80',
  ),
  _CategoryMeta(
    id: 'science',
    emoji: '🔬',
    label: 'Science',
    gradient: [Color(0xFF1CB5E0), Color(0xFF000851)],
    imageUrl:
        'https://images.unsplash.com/photo-1507413245164-6160d8298b31?w=800&q=80',
  ),
  _CategoryMeta(
    id: 'entertainment',
    emoji: '🎬',
    label: 'Film',
    gradient: [Color(0xFFFF512F), Color(0xFFDD2476)],
    imageUrl:
        'https://images.unsplash.com/photo-1514306191717-452ec28c7814?w=800&q=80',
  ),
  _CategoryMeta(
    id: 'business',
    emoji: '📈',
    label: 'Business',
    gradient: [Color(0xFF2C3E50), Color(0xFF4CA1AF)],
    imageUrl:
        'https://images.unsplash.com/photo-1590283603385-17ffb3a7f29f?w=800&q=80',
  ),
];

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Set<String> _selected = {};
  bool _loading = true;
  bool _saving = false;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await sl<GetPreferencesUseCase>()();
    if (mounted) {
      setState(() {
        _selected = prefs.preferredCategories.toSet();
        _loading = false;
      });
    }
  }

  void _toggle(String category) {
    setState(() {
      if (_selected.contains(category)) {
        if (_selected.length > 1) _selected.remove(category);
      } else {
        _selected.add(category);
      }
      _dirty = true;
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await sl<CompleteOnboardingUseCase>()(_selected.toList());
    if (mounted) {
      context.read<RemoteArticlesBloc>().add(const GetPersonalizedFeed());
      setState(() {
        _saving = false;
        _dirty = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Topics updated! Your feed will refresh.'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = context.watch<AuthBloc>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;

    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                _buildGradientHeader(context, user, theme),
                SliverToBoxAdapter(child: _buildBody(theme)),
              ],
            ),
    );
  }

  Widget _buildGradientHeader(
    BuildContext context,
    dynamic user,
    ThemeData theme,
  ) {
    final email = user?.email ?? '';
    final name = user?.displayName ?? email.split('@').first;

    return SliverToBoxAdapter(
      child: Container(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 16,
          left: 20,
          right: 20,
          bottom: 24,
        ),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(28),
            bottomRight: Radius.circular(28),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Profile',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Spacer(),
                if (_dirty) _SaveButton(saving: _saving, onSave: _save),
                if (!_dirty)
                  IconButton(
                    icon: const Icon(Icons.settings, color: AppColors.primary),
                    onPressed: () => Navigator.pushNamed(context, '/Settings'),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.7,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _StatCard(
                  icon: Icons.article_outlined,
                  iconColor: AppColors.primary,
                  value: 'My Articles',
                  onTap: () => Navigator.pushNamed(context, '/MyArticles'),
                ),
                const SizedBox(width: 12),
                _StatCard(
                  icon: Icons.bookmark_rounded,
                  iconColor: AppColors.primary,
                  value: 'Saved',
                  onTap: () => Navigator.pushNamed(context, '/SavedArticles'),
                ),
                const SizedBox(width: 12),
                _StatCard(
                  icon: Icons.draw_outlined,
                  iconColor: AppColors.primary,
                  value: 'Drafts',
                  onTap: () => Navigator.pushNamed(context, '/Drafts'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Topics you follow',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tap to follow or unfollow. Your feed updates immediately.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 32),
          _HorizontalTopics(selected: _selected, onToggle: _toggle),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 40),
        ],
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  final bool saving;
  final VoidCallback onSave;
  const _SaveButton({required this.saving, required this.onSave});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: saving ? null : onSave,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: saving
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              )
            : const Text(
                'Save',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final VoidCallback onTap;
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: theme.cardTheme.color ?? theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: theme.brightness == Brightness.dark ? 0.2 : 0.06,
                ),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HorizontalTopics extends StatefulWidget {
  final Set<String> selected;
  final Function(String) onToggle;
  const _HorizontalTopics({required this.selected, required this.onToggle});

  @override
  State<_HorizontalTopics> createState() => _HorizontalTopicsState();
}

class _HorizontalTopicsState extends State<_HorizontalTopics>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topRow = _kCategories.sublist(0, 4);
    final bottomRow = _kCategories.sublist(4);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: topRow.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final cat = entry.value;
                  final offset =
                      sin((_controller.value * 2 * pi) + (idx * 1.5)) * 6.0;

                  return Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Transform.translate(
                      offset: Offset(0, offset),
                      child: GestureDetector(
                        onTap: () => widget.onToggle(cat.id),
                        child: _BubbleWidget(
                          meta: cat,
                          size: 100,
                          isSelected: widget.selected.contains(cat.id),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.only(left: 32),
                child: Row(
                  children: bottomRow.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final cat = entry.value;
                    final offset =
                        sin((_controller.value * 2 * pi) + (idx * 2.5 + pi)) *
                        6.0;

                    return Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: Transform.translate(
                        offset: Offset(0, offset),
                        child: GestureDetector(
                          onTap: () => widget.onToggle(cat.id),
                          child: _BubbleWidget(
                            meta: cat,
                            size: 100,
                            isSelected: widget.selected.contains(cat.id),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BubbleWidget extends StatelessWidget {
  final _CategoryMeta meta;
  final double size;
  final bool isSelected;
  const _BubbleWidget({
    required this.meta,
    required this.size,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: isSelected
            ? Border.all(color: AppColors.primary, width: 3)
            : Border.all(color: Colors.transparent, width: 3),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.6),
                  blurRadius: 15,
                  spreadRadius: 2,
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipOval(
            child: Stack(
              fit: StackFit.expand,
              children: [
                CachedNetworkImage(imageUrl: meta.imageUrl, fit: BoxFit.cover),
                Container(color: Colors.black.withValues(alpha: 0.45)),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: Text(
                      meta.label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isSelected)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: AppColors.primary,
                  size: 18,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
