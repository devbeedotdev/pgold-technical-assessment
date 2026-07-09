import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';

import '../../stores/dashboard_store.dart';
import '../../widgets/app_spacing.dart';
import '../../widgets/app_text_styles.dart';
import '../../widgets/formatters.dart';
import '../../widgets/state_views.dart';
import '../../widgets/transaction_card.dart';

class DashboardScreen extends StatelessWidget {
  static const routePath = '/';

  final DashboardStore store;

  const DashboardScreen({
    super.key,
    required this.store,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PGold Wallet'),
      ),
      body: Observer(
        builder: (_) {
          if (store.isLoading) {
            return const LoadingView();
          }

          if (store.errorMessage != null) {
            return ErrorStateView(
              message: store.errorMessage!,
              onRetry: store.loadDashboard,
            );
          }

          if (store.isEmpty) {
            return const EmptyStateView(
              icon: Icons.receipt_long_outlined,
              message: 'No transactions yet',
              subtitle: 'Your recent transactions will appear here.',
            );
          }

          final wallet = store.wallet!;

          return RefreshIndicator(
            onRefresh: store.loadDashboard,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        wallet.name,
                        style: AppTextStyles.screenTitle(context),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        formatCurrency(wallet.walletBalance),
                        style: AppTextStyles.amount(context),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'KYC Level ${wallet.kycLevel}',
                        style: AppTextStyles.bodySecondary(context),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                ...store.transactions.map(
                  (transaction) => TransactionCard(
                    transaction: transaction,
                    onTap: () => context.push(
                      '/transaction/${transaction.id}',
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
