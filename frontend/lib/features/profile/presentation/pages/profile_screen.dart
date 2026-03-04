import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app_clean_architecture/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/complete_onboarding_usecase.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/usecases/get_preferences.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/article/remote/remote_article_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/article/remote/remote_article_event.dart';
import 'package:news_app_clean_architecture/injection_container.dart';

// ── Category metadata (same as onboarding) ────────────────────────────────────

class _CategoryMeta {
  final String id;
  final String emoji;
  final String label;
  final List<Color> gradient;
  const _CategoryMeta(
      {required this.id,
      required this.emoji,
      required this.label,
      required this.gradient});
}

const _kCategories = [
  _CategoryMeta(
    id: 'general',
    emoji: '🌍',
    label: 'World News',
    gradient: [Color(0xFF667EEA), Color(0xFF764BA2)],
  ),
  _CategoryMeta(
    id: 'technology',
    emoji: '💻',
    label: 'Technology',
    gradient: [Color(0xFF11998E), Color(0xFF38EF7D)],
  ),
  _CategoryMeta(
    id: 'sports',
    emoji: '⚽',
    label: 'Sports',
    gradient: [Color(0xFFFC4A1A), Color(0xFFF7B733)],
  ),
  _CategoryMeta(
    id: 'health',
    emoji: '💊',
    label: 'Health',
    gradient: [Color(0xFFDA22FF), Color(0xFF9733EE)],
  ),
  _CategoryMeta(
    id: 'science',
    emoji: '🔬',
    label: 'Science',
    gradient: [Color(0xFF1CB5E0), Color(0xFF000851)],
  ),
  _CategoryMeta(
    id: 'entertainment',
    emoji: '🎬',
    label: 'Entertainment',
    gradient: [Color(0xFFFF512F), Color(0xFFDD2476)],
  ),
  _CategoryMeta(
    id: 'business',
    emoji: '📈',
    label: 'Business',
    gradient: [Color(0xFF2C3E50), Color(0xFF4CA1AF)],
  ),
];

// ── Screen ────────────────────────────────────────────────────────────────────

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Set<String> _selected = {};
  Map<String, double> _weights = {};
  bool _loading = true;
  bool _saving = false;
  bool _dirty = false; // true when selection has changed from saved state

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
        _weights = Map.from(prefs.categoryWeights);
        _loading = false;
      });
    }
  }

  void _toggle(String category) {
    setState(() {
      if (_selected.contains(category)) {
        if (_selected.length > 1) {
          _selected.remove(category); // keep at least one
        }
      } else {
        _selected.add(category);
      }
      _dirty = true;
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await sl<CompleteOnboardingUseCase>()(_selected.toList());
    // Refresh the home feed with new preferences
    if (mounted) {
      context
          .read<RemoteArticlesBloc>()
          .add(const GetPersonalizedFeed());
      setState(() {
        _saving = false;
        _dirty = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Topics updated! Your feed will refresh.'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Color(0xFF667EEA),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      context.read<AuthBloc>().add(const AuthSignOutEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = context.watch<AuthBloc>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: _dirty
                ? TextButton.icon(
                    key: const ValueKey('save'),
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Color(0xFF667EEA)))
                        : const Icon(Icons.check_rounded,
                            color: Color(0xFF667EEA)),
                    label: const Text('Save',
                        style: TextStyle(
                            color: Color(0xFF667EEA),
                            fontWeight: FontWeight.w700)),
                  )
                : const SizedBox.shrink(key: ValueKey('empty')),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                // ── User header ─────────────────────────────────────────────
                _UserHeader(user: user),
                const SizedBox(height: 32),

                // ── Topic section ───────────────────────────────────────────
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
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.55)),
                ),
                const SizedBox(height: 16),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.6,
                  ),
                  itemCount: _kCategories.length,
                  itemBuilder: (ctx, i) {
                    final cat = _kCategories[i];
                    final selected = _selected.contains(cat.id);
                    final weight = _weights[cat.id] ?? 0.3;
                    return _TopicCard(
                      meta: cat,
                      selected: selected,
                      weight: weight,
                      onTap: () => _toggle(cat.id),
                    );
                  },
                ),

                const SizedBox(height: 32),
                const Divider(),
                const SizedBox(height: 16),

                // ── Account section ─────────────────────────────────────────
                Text(
                  'Account',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child:
                        const Icon(Icons.logout_rounded, color: Colors.red, size: 20),
                  ),
                  title: const Text('Sign Out',
                      style: TextStyle(
                          color: Colors.red, fontWeight: FontWeight.w600)),
                  onTap: _confirmSignOut,
                ),
                const SizedBox(height: 40),
              ],
            ),
    );
  }
}

// ── User header ────────────────────────────────────────────────────────────────

class _UserHeader extends StatelessWidget {
  final dynamic user;
  const _UserHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    final email = user?.email ?? '';
    final name = user?.displayName ?? email.split('@').first;
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return Row(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Text(
              initial,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(email,
                  style: TextStyle(
                      fontSize: 13,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.55))),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Topic card ────────────────────────────────────────────────────────────────

class _TopicCard extends StatelessWidget {
  final _CategoryMeta meta;
  final bool selected;
  final double weight; // 0.3–2.0
  final VoidCallback onTap;
  const _TopicCard({
    required this.meta,
    required this.selected,
    required this.weight,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  colors: meta.gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: selected
              ? null
              : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? Colors.transparent
                : Theme.of(context).dividerColor,
            width: 1.5,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: meta.gradient.last.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ]
              : null,
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(meta.emoji, style: const TextStyle(fontSize: 22)),
                const Spacer(),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: selected
                      ? const Icon(Icons.check_circle_rounded,
                          color: Colors.white, size: 18,
                          key: ValueKey('check'))
                      : Icon(Icons.add_circle_outline_rounded,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.4),
                          size: 18,
                          key: const ValueKey('add')),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meta.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? Colors.white
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                if (selected && weight > 1.0) ...[
                  const SizedBox(height: 2),
                  Text(
                    '${((weight - 0.3) / 1.7 * 100).round()}% affinity',
                    style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
