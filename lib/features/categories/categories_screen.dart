import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../providers/category_provider.dart';
import '../../repositories/category_repository.dart';
import '../../core/supabase_client.dart';
import '../../shared/widgets/confirm_delete_dialog.dart';
import '../../shared/widgets/error_snackbar.dart';
import 'widgets/category_list_tile.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catsAsync = ref.watch(categoriesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: const Text('Categories',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary)),
      ),
      body: catsAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(
            child: Text('Error: $e',
                style: const TextStyle(color: AppColors.textSecondary))),
        data: (cats) => cats.isEmpty
            ? const Center(
                child: Text('No categories yet',
                    style: TextStyle(color: AppColors.textSecondary)))
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                    AppSizes.md, AppSizes.md, AppSizes.md, AppSizes.xxl),
                itemCount: cats.length,
                separatorBuilder: (_ , _) =>
                    const Divider(height: 1, indent: 56),
                itemBuilder: (context, i) {
                  final cat = cats[i];
                  return Slidable(
                    key: ValueKey(cat.id),
                    endActionPane: ActionPane(
                      motion: const DrawerMotion(),
                      extentRatio: 0.5,
                      children: [
                        SlidableAction(
                          onPressed: (_) => context.push(
                              '/settings/categories/${cat.id}/edit',
                              extra: cat),
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          icon: Icons.edit_outlined,
                          label: 'Edit',
                          borderRadius: const BorderRadius.horizontal(
                              left: Radius.circular(AppSizes.radius)),
                        ),
                        SlidableAction(
                          onPressed: (_) async {
                            final repo =
                                CategoryRepository(supabase);
                            final count =
                                await repo.transactionCount(cat.id);
                            if (!context.mounted) return;

                            final msg = count > 0
                                ? '$count transaction(s) use this category and will become uncategorized.'
                                : 'Are you sure you want to delete "${cat.name}"?';

                            final ok =
                                await showConfirmDeleteDialog(
                              context,
                              title: 'Delete Category',
                              message: msg,
                            );
                            if (!ok) return;

                            try {
                              await ref
                                  .read(categoriesProvider.notifier)
                                  .remove(cat.id);
                            } catch (e) {
                              if (context.mounted) {
                                showErrorSnackbar(
                                    context, 'Delete failed.');
                              }
                            }
                          },
                          backgroundColor: AppColors.debit,
                          foregroundColor: Colors.white,
                          icon: Icons.delete_outline,
                          label: 'Delete',
                          borderRadius: const BorderRadius.horizontal(
                              right: Radius.circular(AppSizes.radius)),
                        ),
                      ],
                    ),
                    child: Container(
                      color: AppColors.surface,
                      child: CategoryListTile(
                        category: cat,
                        onTap: () => context.push(
                            '/settings/categories/${cat.id}/edit',
                            extra: cat),
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/settings/categories/add'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}
