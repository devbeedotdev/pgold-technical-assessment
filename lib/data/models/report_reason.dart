enum ReportReason {
  erroneousTransfer,
  suspectedFraud,
  wrongAmount,
  duplicateTransaction,
  other;

  String get displayName => switch (this) {
        ReportReason.erroneousTransfer => 'Erroneous Transfer',
        ReportReason.suspectedFraud => 'Suspected Fraud',
        ReportReason.wrongAmount => 'Wrong Amount',
        ReportReason.duplicateTransaction => 'Duplicate Transaction',
        ReportReason.other => 'Other',
      };

  static ReportReason fromJson(String value) {
    return ReportReason.values.firstWhere(
      (reason) => reason.name == value,
      orElse: () => throw ArgumentError('Unknown report reason: $value'),
    );
  }
}
