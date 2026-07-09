import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import '../../stores/transaction_detail_store.dart';
import '../../widgets/app_spacing.dart';
import '../../widgets/detail_row.dart';
import '../../widgets/formatters.dart';
import '../../widgets/info_banner.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_badge.dart';
import '../report_transaction/report_transaction_screen.dart';

class TransactionDetailsScreen extends StatefulWidget {
  static const routePath = '/transaction/:id';

  final String transactionId;
  final TransactionDetailStore store;

  const TransactionDetailsScreen({
    super.key,
    required this.transactionId,
    required this.store,
  });

  @override
  State<TransactionDetailsScreen> createState() =>
      _TransactionDetailsScreenState();
}

class _TransactionDetailsScreenState extends State<TransactionDetailsScreen> {
  @override
  void initState() {
    super.initState();
    widget.store.loadTransaction(widget.transactionId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction Details'),
      ),
      body: Observer(
        builder: (_) {
          if (widget.store.isLoading) {
            return const LoadingView();
          }

          if (widget.store.errorMessage != null) {
            return ErrorStateView(
              message: widget.store.errorMessage!,
              onRetry: () =>
                  widget.store.loadTransaction(widget.transactionId),
            );
          }

          final transaction = widget.store.transaction!;

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.sm),
            children: [
              DetailRow(label: 'Title', value: transaction.title),
              DetailRow(label: 'Reference', value: transaction.reference),
              DetailRow(
                label: 'Amount',
                value: formatCurrency(transaction.amount),
              ),
              DetailRow(
                label: 'Fee',
                value: formatCurrency(transaction.fee),
              ),
              DetailRow(
                label: 'Status',
                value: transaction.status,
                valueWidget: StatusBadge(status: transaction.status),
              ),
              DetailRow(label: 'Type', value: transaction.type),
              DetailRow(label: 'Direction', value: transaction.direction),
              DetailRow(
                label: 'Date',
                value: formatDate(transaction.date),
              ),
              DetailRow(
                label: 'Description',
                value: transaction.description,
              ),
              DetailRow(
                label: 'Report Status',
                value: transaction.hasActiveReport
                    ? 'Active report'
                    : 'No active report',
              ),
              const SizedBox(height: AppSpacing.md),
              if (widget.store.canReport)
                ElevatedButton(
                  onPressed: () => ReportTransactionScreen.go(
                    context,
                    transaction.id,
                  ),
                  child: const Text('Report Transaction'),
                )
              else
                InfoBanner(
                  message: widget.store.reportBlockReason!,
                ),
            ],
          );
        },
      ),
    );
  }
}
