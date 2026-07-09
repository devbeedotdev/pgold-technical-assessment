import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';

import '../../stores/dashboard_store.dart';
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
            return const Center(child: CircularProgressIndicator());
          }

          if (store.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      store.errorMessage!,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: store.loadDashboard,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (store.isEmpty) {
            return const Center(
              child: Text('No transactions yet.'),
            );
          }

          final wallet = store.wallet!;

          return RefreshIndicator(
            onRefresh: store.loadDashboard,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        wallet.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '₦${_formatAmount(wallet.walletBalance)}',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text('KYC Level ${wallet.kycLevel}'),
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

  String _formatAmount(double amount) {
    final integerPart = amount.toStringAsFixed(0);
    final buffer = StringBuffer();

    for (var i = 0; i < integerPart.length; i++) {
      if (i > 0 && (integerPart.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(integerPart[i]);
    }

    return buffer.toString();
  }
}
