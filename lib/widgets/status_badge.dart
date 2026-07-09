import 'package:flutter/material.dart';

import 'app_text_styles.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({
    super.key,
    required this.status,
  });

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
        style: AppTextStyles.caption(context).copyWith(
          color: _textColor(),
          fontWeight: FontWeight.w600,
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
