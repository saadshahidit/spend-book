import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/validators.dart';
import '../../models/category.dart';
import '../../providers/category_provider.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/error_snackbar.dart';
import '../../shared/widgets/primary_button.dart';

class AddEditCategoryScreen extends ConsumerStatefulWidget {
  final Category? category;

  const AddEditCategoryScreen({super.key, this.category});

  @override
  ConsumerState<AddEditCategoryScreen> createState() =>
      _AddEditCategoryScreenState();
}

class _AddEditCategoryScreenState
    extends ConsumerState<AddEditCategoryScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  bool _loading = false;

  bool get _isEdit => widget.category != null;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.category?.name ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final notifier = ref.read(categoriesProvider.notifier);
      if (_isEdit) {
        await notifier.edit(widget.category!.id, _nameCtrl.text.trim());
      } else {
        await notifier.add(_nameCtrl.text.trim());
      }
      if (mounted) {
        showSuccessSnackbar(
            context, _isEdit ? 'Category updated' : 'Category added');
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        final msg = e.toString().contains('23505')
            ? 'A category with this name already exists'
            : 'Failed to save. Try again.';
        showErrorSnackbar(context, msg);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text(
          _isEdit ? 'Edit Category' : 'New Category',
          style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSizes.md),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              AppTextField(
                label: 'Category Name',
                hint: 'e.g. Food & Dining',
                controller: _nameCtrl,
                textInputAction: TextInputAction.done,
                validator: Validators.categoryName,
              ),
              const SizedBox(height: AppSizes.xl),
              PrimaryButton(
                label: _isEdit ? 'Save Changes' : 'Add Category',
                loading: _loading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
