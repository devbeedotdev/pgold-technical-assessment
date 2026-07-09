import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import '../../stores/transaction_detail_store.dart';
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
            return const Center(child: CircularProgressIndicator());
          }

          if (widget.store.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.store.errorMessage!,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () =>
                          widget.store.loadTransaction(widget.transactionId),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final transaction = widget.store.transaction!;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _DetailRow(label: 'Title', value: transaction.title),
              _DetailRow(label: 'Reference', value: transaction.reference),
              _DetailRow(
                label: 'Amount',
                value: '₦${_formatAmount(transaction.amount)}',
              ),
              _DetailRow(
                label: 'Fee',
                value: '₦${_formatAmount(transaction.fee)}',
              ),
              _DetailRow(label: 'Status', value: transaction.status),
              _DetailRow(label: 'Type', value: transaction.type),
              _DetailRow(label: 'Direction', value: transaction.direction),
              _DetailRow(
                label: 'Date',
                value: _formatDate(transaction.date),
              ),
              _DetailRow(
                label: 'Description',
                value: transaction.description,
              ),
              _DetailRow(
                label: 'Report Status',
                value: transaction.hasActiveReport
                    ? 'Active report'
                    : 'No active report',
              ),
              const SizedBox(height: 24),
              if (widget.store.canReport)
                ElevatedButton(
                  onPressed: () => ReportTransactionScreen.go(
                    context,
                    transaction.id,
                  ),
                  child: const Text('Report Transaction'),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.store.reportBlockReason!,
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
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

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
