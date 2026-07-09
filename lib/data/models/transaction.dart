class Transaction {
  final String id;
  final String reference;
  final String title;
  final double amount;
  final double fee;
  final String type;
  final String status;
  final String direction;
  final String description;
  final DateTime date;
  final bool hasActiveReport;

  const Transaction({
    required this.id,
    required this.reference,
    required this.title,
    required this.amount,
    required this.fee,
    required this.type,
    required this.status,
    required this.direction,
    required this.description,
    required this.date,
    required this.hasActiveReport,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      reference: json['reference'] as String,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      fee: (json['fee'] as num).toDouble(),
      type: json['type'] as String,
      status: json['status'] as String,
      direction: json['direction'] as String,
      description: json['description'] as String,
      date: DateTime.parse(json['date'] as String),
      hasActiveReport: json['hasActiveReport'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reference': reference,
      'title': title,
      'amount': amount,
      'fee': fee,
      'type': type,
      'status': status,
      'direction': direction,
      'description': description,
      'date': date.toIso8601String(),
      'hasActiveReport': hasActiveReport,
    };
  }

  Transaction copyWith({
    String? id,
    String? reference,
    String? title,
    double? amount,
    double? fee,
    String? type,
    String? status,
    String? direction,
    String? description,
    DateTime? date,
    bool? hasActiveReport,
  }) {
    return Transaction(
      id: id ?? this.id,
      reference: reference ?? this.reference,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      fee: fee ?? this.fee,
      type: type ?? this.type,
      status: status ?? this.status,
      direction: direction ?? this.direction,
      description: description ?? this.description,
      date: date ?? this.date,
      hasActiveReport: hasActiveReport ?? this.hasActiveReport,
    );
  }
}
