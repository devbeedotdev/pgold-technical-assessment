import 'package:flutter/material.dart';

import 'app_spacing.dart';
import 'app_text_styles.dart';

class InfoBanner extends StatelessWidget {
  final String message;
  final Color color;

  const InfoBanner({
    super.key,
    required this.message,
    this.color = Colors.orange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.xs),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: AppTextStyles.bodySecondary(context),
      ),
    );
  }
}
