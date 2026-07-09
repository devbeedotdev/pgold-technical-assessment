import 'report_reason.dart';

class Report {
  final String id;
  final String transactionId;
  final ReportReason reason;
  final String description;
  final DateTime createdAt;

  const Report({
    required this.id,
    required this.transactionId,
    required this.reason,
    required this.description,
    required this.createdAt,
  });
}
