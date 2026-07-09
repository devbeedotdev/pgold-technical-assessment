import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ReportTransactionScreen extends StatelessWidget {
  static const routePath = '/report/:transactionId';

  final String transactionId;

  const ReportTransactionScreen({
    super.key,
    required this.transactionId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Transaction'),
      ),
      body: Center(
        child: Text('Report flow for $transactionId'),
      ),
    );
  }

  static void go(BuildContext context, String transactionId) {
    context.push('/report/$transactionId');
  }
}
