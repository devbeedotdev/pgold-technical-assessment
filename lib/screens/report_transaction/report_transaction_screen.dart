import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';

import '../../app/locator.dart';
import '../../data/models/report_reason.dart';
import '../../stores/pin_store.dart';
import '../../stores/report_store.dart';
import '../../stores/transaction_detail_store.dart';
import '../../widgets/app_spacing.dart';
import '../../widgets/app_text_styles.dart';
import '../../widgets/formatters.dart';
import '../../widgets/state_views.dart';

class ReportTransactionScreen extends StatefulWidget {
  static const routePath = '/report/:transactionId';

  final String transactionId;
  final ReportStore store;

  const ReportTransactionScreen({
    super.key,
    required this.transactionId,
    required this.store,
  });

  @override
  State<ReportTransactionScreen> createState() =>
      _ReportTransactionScreenState();

  static void go(BuildContext context, String transactionId) {
    context.push('/report/$transactionId');
  }
}

class _ReportTransactionScreenState extends State<ReportTransactionScreen> {
  ReportStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    store.reset();
  }

  @override
  void dispose() {
    store.reset();
    getIt<PinStore>().clearPin();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    await store.submit(context, widget.transactionId);
    if (!mounted || !store.submitSucceeded) {
      return;
    }

    await getIt<TransactionDetailStore>().loadTransaction(widget.transactionId);
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Report submitted successfully.'),
      ),
    );

    store.reset();
    getIt<PinStore>().clearPin();
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Transaction'),
      ),
      body: Observer(
        builder: (_) {
          final showDescriptionError =
              store.description.isNotEmpty && !store.isDescriptionValid;

          return Stack(
            children: [
              ListView(
                padding: const EdgeInsets.all(AppSpacing.sm),
                children: [
                  Text(
                    'Transaction ID: ${widget.transactionId}',
                    style: AppTextStyles.bodySecondary(context),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Reason',
                    style: AppTextStyles.sectionTitle(context),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  DropdownButtonFormField<ReportReason>(
                    initialValue: store.selectedReason,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    hint: const Text('Select a reason'),
                    items: ReportReason.values
                        .map(
                          (reason) => DropdownMenuItem<ReportReason>(
                            value: reason,
                            child: Text(reason.displayName),
                          ),
                        )
                        .toList(),
                    onChanged: store.isSubmitting
                        ? null
                        : (value) {
                            if (value != null) {
                              store.setReason(value);
                            }
                          },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Description',
                    style: AppTextStyles.sectionTitle(context),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TextField(
                    enabled: !store.isSubmitting,
                    maxLines: 5,
                    maxLength: 250,
                    onChanged: store.setDescription,
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      hintText: 'Describe the issue with this transaction',
                      errorText: showDescriptionError
                          ? 'Description must be between 20 and 250 characters.'
                          : null,
                      counterText: '${store.description.length}/250',
                    ),
                  ),
                  if (store.errorMessage != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      friendlyErrorMessage(store.errorMessage!),
                      style: AppTextStyles.error(context),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: store.isFormValid && !store.isSubmitting
                          ? _handleSubmit
                          : null,
                      child: const Text('Submit Report'),
                    ),
                  ),
                ],
              ),
              if (store.isSubmitting)
                Positioned.fill(
                  child: AbsorbPointer(
                    child: ColoredBox(
                      color: Colors.black.withValues(alpha: 0.25),
                      child: const LoadingView(),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
