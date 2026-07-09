String formatCurrency(double amount) {
  final absolute = amount.abs();
  final fixed = absolute.toStringAsFixed(2);
  final parts = fixed.split('.');
  final integerPart = parts[0];
  final decimalPart = parts[1];
  final buffer = StringBuffer();

  for (var i = 0; i < integerPart.length; i++) {
    if (i > 0 && (integerPart.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(integerPart[i]);
  }

  final sign = amount < 0 ? '-' : '';
  return '$sign₦${buffer.toString()}.$decimalPart';
}

String formatSignedCurrency(double amount, {required bool isCredit}) {
  final prefix = isCredit ? '+' : '-';
  return '$prefix${formatCurrency(amount)}';
}

String formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

String friendlyErrorMessage(String message) {
  return message.trim();
}
