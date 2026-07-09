import 'package:flutter/material.dart';

import 'app_spacing.dart';
import 'app_text_styles.dart';

class DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Widget? valueWidget;

  const DetailRow({
    super.key,
    required this.label,
    required this.value,
    this.valueWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.label(context),
          ),
          const SizedBox(height: AppSpacing.xs),
          valueWidget ??
              Text(
                value,
                style: AppTextStyles.body(context),
              ),
        ],
      ),
    );
  }
}
