import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';

import '../../app/locator.dart';
import '../../core/services/debug_config.dart';
import '../../core/services/local_storage_service.dart';
import '../../core/services/wallet_service.dart';
import '../../stores/dashboard_store.dart';
import '../../stores/pin_store.dart';
import '../../stores/report_store.dart';
import '../../widgets/app_spacing.dart';
import '../../widgets/app_text_styles.dart';
import '../../widgets/debug_panel_sheet.dart';
import '../../widgets/state_views.dart';
import '../../widgets/transaction_card.dart';
import '../../widgets/wallet_card.dart';

class DashboardScreen extends StatefulWidget {
  static const routePath = '/';

  final DashboardStore store;

  const DashboardScreen({
    super.key,
    required this.store,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DashboardStore get store => widget.store;

  Future<void> _openDebugPanel() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Debug Failures'),
        content: const Text(
          'You can simulate individual API failures from the next screen. '
          'Turn on only the scenario you want to test so the rest of the app keeps working.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }

    await showDebugPanel(
      context,
      onChanged: () => setState(() {}),
      onDashboardErrorEnabled: store.loadDashboard,
      onClearStorage: _clearLocalStorage,
    );
  }

  Future<void> _clearLocalStorage() async {
    await getIt<LocalStorageService>().clearAll();
    await getIt<WalletService>().resetToSeed();
    await getIt<PinStore>().resetToDefaults();
    getIt<ReportStore>().reset();
    DebugConfig.resetAll();
    await store.loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PGold Wallet'),
        actions: [
          IconButton(
            tooltip: 'Debug failures',
            onPressed: _openDebugPanel,
            icon: Badge(
              isLabelVisible: DebugConfig.anyEnabled,
              child: const Icon(Icons.bug_report_outlined),
            ),
          ),
        ],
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
                WalletCard(
                  name: wallet.name,
                  balance: wallet.walletBalance,
                  kycLevel: wallet.kycLevel,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.sm,
                    0,
                    AppSpacing.sm,
                    AppSpacing.xs,
                  ),
                  child: Text(
                    'Recent Transactions',
                    style: AppTextStyles.sectionTitle(context),
                  ),
                ),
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
