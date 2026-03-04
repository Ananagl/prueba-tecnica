import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:news_app_clean_architecture/config/theme/app_themes.dart';
import 'package:news_app_clean_architecture/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/firestore_article.dart';
import 'package:news_app_clean_architecture/features/daily_news/presentation/bloc/journalist/journalist_bloc.dart';
import 'package:news_app_clean_architecture/core/constants/constants.dart';

/// Screen for journalists to write and submit new articles.
class UploadArticleScreen extends StatefulWidget {
  const UploadArticleScreen({Key? key}) : super(key: key);

  @override
  State<UploadArticleScreen> createState() => _UploadArticleScreenState();
}

class _UploadArticleScreenState extends State<UploadArticleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _contentController = TextEditingController();
  String _selectedCategory = kNewsCategories.first;
  File? _thumbnailFile;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickThumbnail() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) {
      setState(() => _thumbnailFile = File(picked.path));
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final authState = context.read<AuthBloc>().state;
    final uid = authState is AuthAuthenticated ? authState.user.uid : '';
    final name = authState is AuthAuthenticated ? authState.user.displayName : '';

    context.read<JournalistBloc>().add(
          SubmitArticle(
            article: FirestoreArticleEntity(
              title: _titleController.text.trim(),
              description: _descriptionController.text.trim(),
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

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<JournalistBloc, JournalistState>(
      listener: (context, state) {
        if (state is ArticleSubmitted) {
          setState(() => _isSubmitting = false);
          _showSnack('Article published successfully! 🎉');
          Navigator.pop(context);
        } else if (state is JournalistError) {
          setState(() => _isSubmitting = false);
          _showSnack('Error: ${state.message}');
        } else if (state is JournalistLoading) {
          setState(() => _isSubmitting = true);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Write an Article'),
          actions: [
            TextButton(
              onPressed: _isSubmitting ? null : _submit,
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(
                      'Publish',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ThumbnailPicker(
                  thumbnailFile: _thumbnailFile,
                  onPick: _pickThumbnail,
                ),
                const SizedBox(height: 20),
                _CategoryDropdown(
                  selected: _selectedCategory,
                  onChanged: (v) => setState(() => _selectedCategory = v!),
                ),
                const SizedBox(height: 16),
                _ArticleTextField(
                  controller: _titleController,
                  label: 'Headline',
                  hint: 'What is the story about?',
                  maxLines: 2,
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                _ArticleTextField(
                  controller: _descriptionController,
                  label: 'Summary',
                  hint: 'Brief description shown in the feed…',
                  maxLines: 3,
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                _ArticleTextField(
                  controller: _contentController,
                  label: 'Article Body',
                  hint: 'Write your full article here…',
                  maxLines: 15,
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 60),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ThumbnailPicker extends StatelessWidget {
  final File? thumbnailFile;
  final VoidCallback onPick;
  const _ThumbnailPicker({required this.thumbnailFile, required this.onPick});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPick,
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.lightDivider),
          image: thumbnailFile != null
              ? DecorationImage(
                  image: FileImage(thumbnailFile!),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: thumbnailFile == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_outlined,
                      size: 48,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4)),
                  const SizedBox(height: 8),
                  Text(
                    'Add Cover Photo',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              )
            : null,
      ),
    );
  }
}

class _CategoryDropdown extends StatelessWidget {
  final String selected;
  final ValueChanged<String?> onChanged;
  const _CategoryDropdown({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      // ignore: deprecated_member_use (DropdownButtonFormField.value is correct; initialValue is a FormField-only migration)
      value: selected,
      decoration: InputDecoration(
        labelText: 'Category',
        prefixIcon: const Icon(Icons.category_outlined),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      items: List.generate(kNewsCategories.length, (i) {
        return DropdownMenuItem(
          value: kNewsCategories[i],
          child: Text(kCategoryLabels[i]),
        );
      }),
      onChanged: onChanged,
    );
  }
}

class _ArticleTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final int maxLines;
  final String? Function(String?)? validator;

  const _ArticleTextField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.maxLines,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        alignLabelWithHint: maxLines > 1,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
