import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/pdf_exporter.dart';
import '../../providers/stats_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../shared/widgets/confirm_delete_dialog.dart';
import '../../shared/widgets/error_snackbar.dart';
import 'widgets/empty_transactions_placeholder.dart';
import 'widgets/transaction_filter_bar.dart';
import 'widgets/transaction_list_tile.dart';

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txAsync = ref.watch(transactionsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'Transactions',
          style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary),
        ),
        actions: [
          txAsync.whenOrNull(
                data: (txns) => txns.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.picture_as_pdf_outlined,
                            color: AppColors.textSecondary),
                        tooltip: 'Export PDF',
                        onPressed: () async {
                          try {
                            await PdfExporter.export(txns,
                                title: 'Transactions');
                          } catch (e) {
                            if (context.mounted) {
                              showErrorSnackbar(
                                  context, 'Export failed: $e');
                            }
                          }
                        },
                      )
                    : null,
              ) ??
              const SizedBox.shrink(),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSizes.md, 0, AppSizes.md, AppSizes.md),
            child: const TransactionFilterBar(),
          ),
          Expanded(
            child: txAsync.when(
              loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.primary)),
              error: (e, _) => Center(
                  child: Text('Error: $e',
                      style: const TextStyle(
                          color: AppColors.textSecondary))),
              data: (txns) => txns.isEmpty
                  ? const EmptyTransactionsPlaceholder()
                  : RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () async =>
                          ref.invalidate(transactionsProvider),
                      child: ListView.separated(
                        padding:
                            const EdgeInsets.fromLTRB(AppSizes.md, 0,
                                AppSizes.md, AppSizes.xxl),
                        itemCount: txns.length,
                        separatorBuilder: (_ , _) =>
                            const Divider(height: 1, indent: 56),
                        itemBuilder: (context, i) {
                          final t = txns[i];
                          return Slidable(
                            key: ValueKey(t.id),
                            endActionPane: ActionPane(
                              motion: const DrawerMotion(),
                              extentRatio: 0.5,
                              children: [
                                SlidableAction(
                                  onPressed: (_) => context.push(
                                      '/transactions/${t.id}/edit',
                                      extra: t),
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  icon: Icons.edit_outlined,
                                  label: 'Edit',
                                  borderRadius: const BorderRadius.horizontal(
                                      left: Radius.circular(AppSizes.radius)),
                                ),
                                SlidableAction(
                                  onPressed: (_) async {
                                    final ok =
                                        await showConfirmDeleteDialog(context);
                                    if (!ok) return;
                                    try {
                                      await ref
                                          .read(
                                              transactionRepositoryProvider)
                                          .delete(t.id);
                                      ref.invalidate(transactionsProvider);
                                      ref.invalidate(
                                          currentMonthSummaryProvider);
                                      ref.invalidate(
                                          recentTransactionsProvider);
                                    } catch (e) {
                                      if (context.mounted) {
                                        showErrorSnackbar(context,
                                            'Delete failed. Try again.');
                                      }
                                    }
                                  },
                                  backgroundColor: AppColors.debit,
                                  foregroundColor: Colors.white,
                                  icon: Icons.delete_outline,
                                  label: 'Delete',
                                  borderRadius: const BorderRadius.horizontal(
                                      right:
                                          Radius.circular(AppSizes.radius)),
                                ),
                              ],
                            ),
                            child: Container(
                              color: AppColors.surface,
                              child: TransactionListTile(
                                transaction: t,
                                onTap: () => context.push(
                                    '/transactions/${t.id}/edit',
                                    extra: t),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/transactions/add'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}
