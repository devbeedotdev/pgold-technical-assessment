class ServerException implements Exception {
  final String message;

  ServerException([this.message = 'Something went wrong. Please try again.']);

  @override
  String toString() => message;
}

class DuplicateReportException implements Exception {
  final String message;

  DuplicateReportException([
    this.message = 'A report already exists for this transaction.',
  ]);

  @override
  String toString() => message;
}

class TransactionNotFoundException implements Exception {
  final String message;

  TransactionNotFoundException([this.message = 'Transaction not found.']);

  @override
  String toString() => message;
}
