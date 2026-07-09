import 'package:flutter/material.dart';

import '../../data/models/transaction.dart';
import 'app_text_styles.dart';
import 'app_spacing.dart';
import 'formatters.dart';
import 'status_badge.dart';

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
    final amountColor = isCredit ? Colors.green.shade700 : Colors.red.shade700;

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      child: ListTile(
        onTap: onTap,
        title: Text(
          transaction.title,
          style: AppTextStyles.body(context),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xs / 2),
          child: Row(
            children: [
              StatusBadge(status: transaction.status),
              const SizedBox(width: AppSpacing.xs),
              Text(
                formatDate(transaction.date),
                style: AppTextStyles.caption(context),
              ),
            ],
          ),
        ),
        trailing: Text(
          formatSignedCurrency(
            transaction.amount,
            isCredit: isCredit,
          ),
          style: AppTextStyles.body(context).copyWith(
            color: amountColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
