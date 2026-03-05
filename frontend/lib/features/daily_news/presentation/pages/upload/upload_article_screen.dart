import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:news_app_clean_architecture/config/theme/app_themes.dart';
import 'package:news_app_clean_architecture/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/firestore_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/journalist/journalist_bloc.dart';
import 'package:news_app_clean_architecture/core/constants/constants.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/pages/upload/article_preview_screen.dart';

/// Screen for journalists to write and submit new articles.
class UploadArticleScreen extends StatefulWidget {
  const UploadArticleScreen({Key? key}) : super(key: key);

  @override
  State<UploadArticleScreen> createState() => _UploadArticleScreenState();
}

class _UploadArticleScreenState extends State<UploadArticleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  String _selectedCategory = kNewsCategories.first;
  File? _thumbnailFile;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _contentController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickThumbnail() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) {
      setState(() => _thumbnailFile = File(picked.path));
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final authState = context.read<AuthBloc>().state;
    final uid = authState is AuthAuthenticated ? authState.user.uid : '';
    final name = authState is AuthAuthenticated
        ? authState.user.displayName
        : '';

    context.read<JournalistBloc>().add(
      SubmitArticle(
        article: FirestoreArticleEntity(
          title: _titleController.text.trim(),
          description: '',
          content: _contentController.text.trim(),
          author: name,
          authorUid: uid,
          category: _selectedCategory,
          sourceUrl: '',
          isApproved: true,
          likeCount: 0,
        ),
        thumbnailFile: _thumbnailFile,
      ),
    );
  }

  void _resetForm() {
    _titleController.clear();
    _contentController.clear();
    setState(() {
      _selectedCategory = kNewsCategories.first;
      _thumbnailFile = null;
    });
    _formKey.currentState?.reset();
  }

  void _openPreview() {
    final authState = context.read<AuthBloc>().state;
    final name = authState is AuthAuthenticated
        ? authState.user.displayName
        : '';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ArticlePreviewScreen(
          title: _titleController.text.trim(),
          content: _contentController.text.trim(),
          category: _selectedCategory,
          authorName: name,
          thumbnailFile: _thumbnailFile,
        ),
      ),
    );
  }

  void _showSnack(String message, IconData icon) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 8,
        dismissDirection: DismissDirection.horizontal,
      ),
    );
  }

  int get _charCount => _contentController.text.length;

  String get _readTime {
    final words = _contentController.text
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;
    final minutes = (words / 200).ceil().clamp(1, 999);
    return '~$minutes min read';
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return BlocListener<JournalistBloc, JournalistState>(
      listener: (context, state) {
        if (state is ArticleSubmitted) {
          setState(() => _isSubmitting = false);
          _showSnack('Article published successfully! 🎉', Icons.check_circle);
          _resetForm();
        } else if (state is JournalistError) {
          setState(() => _isSubmitting = false);
          _showSnack('Error: ${state.message}', Icons.error_outline);
        } else if (state is JournalistLoading) {
          setState(() => _isSubmitting = true);
        }
      },
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).padding.bottom + 100,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Header ──────────────────────────────────────
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Text(
                        'Write an Article',
                        style: TextStyle(
                          fontFamily: 'Butler',
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: cs.onSurface,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                      child: Text(
                        'Share your story with the world',
                        style: TextStyle(
                          fontSize: 13,
                          color: cs.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    ),

                    // 1) Featured Image
                    _section(
                      cs,
                      'Featured Image (Optional)',
                      child: _ThumbnailPicker(
                        thumbnailFile: _thumbnailFile,
                        onPick: _pickThumbnail,
                        onRemove: () => setState(() => _thumbnailFile = null),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 2) Title
                    _section(
                      cs,
                      'Article Title',
                      required: true,
                      child: TextFormField(
                        controller: _titleController,
                        maxLines: 2,
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                        style: TextStyle(fontSize: 15, color: cs.onSurface),
                        decoration: _inputDecoration(
                          cs,
                          'Enter a compelling title...',
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 3) Category chips
                    _section(
                      cs,
                      'Category',
                      required: true,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: List.generate(kNewsCategories.length, (i) {
                          final cat = kNewsCategories[i];
                          final sel = _selectedCategory == cat;
                          return GestureDetector(
                            onTap: () =>
                                setState(() => _selectedCategory = cat),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: sel
                                    ? AppColors.primary
                                    : cs.surfaceContainerHighest.withValues(
                                        alpha: 0.4,
                                      ),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: sel
                                      ? AppColors.primary
                                      : cs.outline.withValues(alpha: 0.15),
                                ),
                              ),
                              child: Text(
                                kCategoryLabels[i],
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: sel ? Colors.white : cs.onSurface,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 4) Content
                    _section(
                      cs,
                      'Article Content',
                      required: true,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _contentController,
                            maxLines: 12,
                            validator: (v) => v == null || v.trim().isEmpty
                                ? 'Required'
                                : null,
                            style: TextStyle(
                              fontSize: 15,
                              height: 1.6,
                              color: cs.onSurface,
                            ),
                            decoration: _inputDecoration(
                              cs,
                              'Write your article here...',
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                '$_charCount characters',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.primary.withValues(
                                    alpha: 0.7,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                _readTime,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurface.withValues(alpha: 0.45),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ── Action buttons ──────────────────────────────
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _showSnack(
                                    'Draft saved!',
                                    Icons.save_outlined,
                                  ),
                                  icon: const Icon(
                                    Icons.save_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Save Draft'),
                                  style: _outlinedStyle(cs),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _openPreview,
                                  icon: const Icon(
                                    Icons.visibility_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Preview'),
                                  style: _outlinedStyle(cs),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _isSubmitting ? null : _submit,
                              icon: _isSubmitting
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.send_rounded, size: 18),
                              label: Text(
                                _isSubmitting
                                    ? 'Publishing...'
                                    : 'Publish Article',
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  ButtonStyle _outlinedStyle(ColorScheme cs) => OutlinedButton.styleFrom(
    foregroundColor: cs.onSurface,
    side: BorderSide(color: cs.outline.withValues(alpha: 0.25)),
    padding: const EdgeInsets.symmetric(vertical: 14),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  );

  InputDecoration _inputDecoration(ColorScheme cs, String hint) =>
      InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: cs.onSurface.withValues(alpha: 0.35)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: cs.outline.withValues(alpha: 0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: cs.outline.withValues(alpha: 0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.primary),
        ),
        filled: true,
        fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.3),
        contentPadding: const EdgeInsets.all(16),
      );

  Widget _section(
    ColorScheme cs,
    String label, {
    required Widget child,
    bool required = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cs.outline.withValues(alpha: 0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                text: label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
                children: [
                  if (required)
                    TextSpan(
                      text: ' *',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

// ── Thumbnail picker ─────────────────────────────────────────────────────────

class _ThumbnailPicker extends StatelessWidget {
  final File? thumbnailFile;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  const _ThumbnailPicker({
    required this.thumbnailFile,
    required this.onPick,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (thumbnailFile != null) {
      return Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              thumbnailFile!,
              width: double.infinity,
              height: 180,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.white, size: 16),
              ),
            ),
          ),
        ],
      );
    }

    return GestureDetector(
      onTap: onPick,
      child: Container(
        height: 140,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cs.outline.withValues(alpha: 0.2)),
          color: cs.surfaceContainerHighest.withValues(alpha: 0.2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 40,
              color: cs.onSurface.withValues(alpha: 0.35),
            ),
            const SizedBox(height: 10),
            Text(
              'Click to upload or drag and drop',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: cs.onSurface.withValues(alpha: 0.55),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'PNG, JPG, GIF up to 10MB',
              style: TextStyle(
                fontSize: 11,
                color: cs.onSurface.withValues(alpha: 0.35),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
