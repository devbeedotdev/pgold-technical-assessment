import 'package:flutter/material.dart';

import '../core/services/debug_config.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';

Future<void> showDebugPanel(
  BuildContext context, {
  required VoidCallback onChanged,
  VoidCallback? onDashboardErrorEnabled,
  Future<void> Function()? onClearStorage,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _DebugPanelSheet(
      onChanged: onChanged,
      onDashboardErrorEnabled: onDashboardErrorEnabled,
      onClearStorage: onClearStorage,
    ),
  );
}

class _DebugPanelSheet extends StatefulWidget {
  final VoidCallback onChanged;
  final VoidCallback? onDashboardErrorEnabled;
  final Future<void> Function()? onClearStorage;

  const _DebugPanelSheet({
    required this.onChanged,
    this.onDashboardErrorEnabled,
    this.onClearStorage,
  });

  @override
  State<_DebugPanelSheet> createState() => _DebugPanelSheetState();
}

class _DebugPanelSheetState extends State<_DebugPanelSheet> {
  bool _isClearing = false;

  void _updateFlag(void Function() update, {bool reloadDashboard = false}) {
    setState(update);
    widget.onChanged();

    if (reloadDashboard && DebugConfig.forceDashboardError) {
      widget.onDashboardErrorEnabled?.call();
    }
  }

  Future<void> _confirmClearStorage() async {
    if (_isClearing || widget.onClearStorage == null) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear local storage?'),
        content: const Text(
          'This resets saved transactions, report flags, PIN attempts, and debug '
          'failure toggles — the same as a fresh install.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }

    setState(() => _isClearing = true);

    try {
      await widget.onClearStorage!();
      if (!mounted) {
        return;
      }

      widget.onChanged();
      Navigator.of(context).pop();
    } finally {
      if (mounted) {
        setState(() => _isClearing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Debug Failures',
              style: AppTextStyles.sectionTitle(context),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Turn on individual simulated failures to demo error handling. '
              'You can enable one at a time without blocking the rest of the app.',
              style: AppTextStyles.bodySecondary(context),
            ),
            const SizedBox(height: AppSpacing.sm),
            _DebugToggleTile(
              title: 'Dashboard load error',
              subtitle: 'Fails when loading wallet and transactions',
              value: DebugConfig.forceDashboardError,
              onChanged: (value) {
                _updateFlag(
                  () => DebugConfig.forceDashboardError = value,
                  reloadDashboard: value,
                );
              },
            ),
            _DebugToggleTile(
              title: 'Transaction not found',
              subtitle: 'Open a transaction to test this error',
              value: DebugConfig.forceTransactionNotFound,
              onChanged: (value) {
                _updateFlag(() => DebugConfig.forceTransactionNotFound = value);
              },
            ),
            _DebugToggleTile(
              title: 'Report submission error',
              subtitle: 'Submit a report to test this error',
              value: DebugConfig.forceServerErrorOnReport,
              onChanged: (value) {
                _updateFlag(() => DebugConfig.forceServerErrorOnReport = value);
              },
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isClearing ? null : _confirmClearStorage,
                    icon: _isClearing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.delete_outline),
                    label: const Text('Clear local storage'),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                TextButton(
                  onPressed: DebugConfig.anyEnabled
                      ? () => _updateFlag(DebugConfig.resetAll)
                      : null,
                  child: const Text('Turn off all'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DebugToggleTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _DebugToggleTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: AppTextStyles.body(context)),
      subtitle: Text(subtitle, style: AppTextStyles.caption(context)),
      value: value,
      onChanged: onChanged,
    );
  }
}
