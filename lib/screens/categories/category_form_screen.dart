import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../models/category_model.dart';
import '../../providers/category_provider.dart';
import '../../utils/validators.dart';
import '../../widgets/category_icon.dart';
import '../../widgets/custom_text_field.dart';

class CategoryFormScreen extends StatefulWidget {
  final String userId;
  final CategoryModel? category;

  const CategoryFormScreen({super.key, required this.userId, this.category});

  @override
  State<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends State<CategoryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late String _selectedIcon;
  bool _isSaving = false;

  bool get _isEditing => widget.category != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _selectedIcon = widget.category?.icon ?? AppConstants.defaultCategoryIcons.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final provider = context.read<CategoryProvider>();
    bool ok;
    if (_isEditing) {
      ok = await provider.editCategory(
        widget.category!.copyWith(name: _nameController.text.trim(), icon: _selectedIcon),
      );
    } else {
      ok = await provider.addCategory(
        userId: widget.userId,
        name: _nameController.text.trim(),
        icon: _selectedIcon,
      );
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.errorMessage ?? 'Failed to save category')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Category' : 'New Category')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomTextField(
                  controller: _nameController,
                  label: 'Category Name',
                  icon: Icons.label_outline,
                  validator: (v) => Validators.required(v, field: 'Category name'),
                ),
                const SizedBox(height: 20),
                const Text('Icon', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: AppConstants.defaultCategoryIcons.map((iconKey) {
                    final selected = iconKey == _selectedIcon;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedIcon = iconKey),
                      child: CircleAvatar(
                        radius: 26,
                        backgroundColor:
                            selected ? Theme.of(context).colorScheme.primary : null,
                        child: Icon(
                          categoryIconFor(iconKey),
                          color: selected ? Colors.white : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_isEditing ? 'Save Changes' : 'Create Category'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
