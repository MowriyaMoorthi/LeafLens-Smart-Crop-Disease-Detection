import 'package:flutter/material.dart';

import '../../../core/localization/l10n_extension.dart';
import '../../../core/widgets/app_button.dart';
import '../models/forum_post_model.dart';
import '../services/forum_service.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({
    super.key,
    this.existingPost,
  });

  final ForumPostModel? existingPost;

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _forumService = const ForumService();

  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late String _selectedCategory;
  bool _isSubmitting = false;

  static const List<String> _categories = [
    'General',
    'Rice',
    'Wheat',
    'Tomato',
    'Potato',
    'Corn',
    'Cotton',
    'Grapes',
    'Chilli',
  ];

  @override
  void initState() {
    super.initState();
    final post = widget.existingPost;
    _titleController = TextEditingController(text: post?.title ?? '');
    _descController = TextEditingController(text: post?.description ?? '');

    if (post != null && _categories.contains(post.cropCategory)) {
      _selectedCategory = post.cropCategory;
    } else {
      _selectedCategory = _categories.first;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  bool get _isEditing => widget.existingPost != null;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final l10n = context.l10n;
      final title = _titleController.text.trim();
      final desc = _descController.text.trim();

      if (_isEditing) {
        final updated = await _forumService.updatePost(
          widget.existingPost!.id,
          title: title,
          description: desc,
          cropCategory: _selectedCategory,
        );

        if (!mounted) return;
        setState(() => _isSubmitting = false);

        if (updated != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.postUpdatedSuccess)),
          );
          Navigator.of(context).pop(updated);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.somethingWentWrong)),
          );
        }
      } else {
        final created = await _forumService.createPost(
          title: title,
          description: desc,
          cropCategory: _selectedCategory,
        );

        if (!mounted) return;
        setState(() => _isSubmitting = false);

        if (created != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.postCreatedSuccess)),
          );
          Navigator.of(context).pop(created);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.somethingWentWrong)),
          );
        }
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.serverError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editPost : l10n.createPost),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.cropCategory,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                items: _categories.map((cat) {
                  return DropdownMenuItem<String>(
                    value: cat,
                    child: Text(cat == 'General' ? l10n.allCrops : cat),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedCategory = val);
                  }
                },
              ),
              const SizedBox(height: 20),

              Text(
                l10n.postTitle,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                maxLength: 150,
                decoration: InputDecoration(
                  hintText: l10n.postTitleHint,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
                validator: (val) {
                  if (val == null || val.trim().length < 3) {
                    return l10n.enterPostTitle;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              Text(
                l10n.postDescription,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descController,
                minLines: 5,
                maxLines: 12,
                maxLength: 5000,
                decoration: InputDecoration(
                  hintText: l10n.postDescriptionHint,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.all(16),
                ),
                validator: (val) {
                  if (val == null || val.trim().length < 5) {
                    return l10n.enterPostDescription;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                child: AppButton(
                  label: _isEditing ? l10n.saveChanges : l10n.createPost,
                  isLoading: _isSubmitting,
                  icon: _isEditing ? Icons.save_rounded : Icons.send_rounded,
                  onPressed: _isSubmitting ? null : _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
