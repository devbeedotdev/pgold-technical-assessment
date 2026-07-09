import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/report_reason.dart';
import '../../stores/report_store.dart';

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
  State<ReportTransactionScreen> createState() => _ReportTransactionScreenState();

  static void go(BuildContext context, String transactionId) {
    context.push('/report/$transactionId');
  }
}

class _ReportTransactionScreenState extends State<ReportTransactionScreen> {
  @override
  void initState() {
    super.initState();
    widget.store.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Transaction'),
      ),
      body: Observer(
        builder: (_) {
          final store = widget.store;
          final showDescriptionError =
              store.description.isNotEmpty && !store.isDescriptionValid;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Transaction ID: ${widget.transactionId}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Text(
                'Reason',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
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
                onChanged: (value) {
                  if (value != null) {
                    store.setReason(value);
                  }
                },
              ),
              const SizedBox(height: 16),
              Text(
                'Description',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextField(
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
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: store.isFormValid ? store.submit : null,
                child: const Text('Submit Report'),
              ),
            ],
          );
        },
      ),
    );
  }

}
