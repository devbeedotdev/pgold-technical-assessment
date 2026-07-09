import 'package:flutter/material.dart';

import '../../data/models/transaction.dart';

class TransactionCard extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback onTap;

  const TransactionCard({
    super.key,
    required this.transaction,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isCredit = transaction.direction == 'credit';
    final amountColor = isCredit ? Colors.green : Colors.red;
    final amountPrefix = isCredit ? '+' : '-';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        onTap: onTap,
        title: Text(transaction.title),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              _StatusBadge(status: transaction.status),
              const SizedBox(width: 8),
              Text(_formatDate(transaction.date)),
            ],
          ),
        ),
        trailing: Text(
          '$amountPrefix₦${_formatAmount(transaction.amount)}',
          style: TextStyle(
            color: amountColor,
            fontWeight: FontWeight.w600,
          ),
        ),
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

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _backgroundColor(),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: _textColor(),
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Color _backgroundColor() {
    return switch (status) {
      'successful' => Colors.green.withValues(alpha: 0.15),
      'pending' => Colors.orange.withValues(alpha: 0.15),
      'failed' => Colors.red.withValues(alpha: 0.15),
      'reversed' => Colors.grey.withValues(alpha: 0.15),
      _ => Colors.grey.withValues(alpha: 0.15),
    };
  }

  Color _textColor() {
    return switch (status) {
      'successful' => Colors.green.shade700,
      'pending' => Colors.orange.shade700,
      'failed' => Colors.red.shade700,
      'reversed' => Colors.grey.shade700,
      _ => Colors.grey.shade700,
    };
  }
}
