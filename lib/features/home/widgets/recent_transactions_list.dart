import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../providers/transaction_provider.dart';
import '../../transactions/widgets/transaction_list_tile.dart';

class RecentTransactionsList extends ConsumerWidget {
  const RecentTransactionsList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(recentTransactionsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Transactions',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () => context.go('/transactions'),
              child: const Text(
                'See all',
                style: TextStyle(
                    color: AppColors.primary, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.sm),
        async.when(
          loading: () => const Center(
              child: Padding(
            padding: EdgeInsets.all(AppSizes.xl),
            child: CircularProgressIndicator(color: AppColors.primary),
          )),
          error: (e, _) => Text('Error: $e',
              style: const TextStyle(color: AppColors.textSecondary)),
          data: (txns) => txns.isEmpty
              ? _EmptyState()
              : Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSizes.radius),
                    boxShadow: const [
                      BoxShadow(
                          color: AppColors.cardShadow,
                          blurRadius: 8,
                          offset: Offset(0, 2))
                    ],
                  ),
                  child: Column(
                    children: txns
                        .map((t) => TransactionListTile(
                              transaction: t,
                              onTap: () => context.push(
                                  '/transactions/${t.id}/edit',
                                  extra: t),
                            ))
                        .toList(),
                  ),
                ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radius),
      ),
      child: const Column(
        children: [
          Icon(Icons.receipt_long_outlined,
              size: 40, color: AppColors.textSecondary),
          SizedBox(height: AppSizes.sm),
          Text(
            'No transactions yet',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
