import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/transaction.dart';

class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static const _transactionsKey = 'transactions';
  static const _reportCounterKey = 'report_counter';
  static const _pinAttemptsKey = 'pin_attempts_remaining';

  Future<List<Transaction>?> loadTransactions() async {
    final json = _prefs.getString(_transactionsKey);
    if (json == null) {
      return null;
    }

    final decoded = jsonDecode(json) as List<dynamic>;
    return decoded
        .map((item) => Transaction.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveTransactions(List<Transaction> transactions) async {
    final json = jsonEncode(transactions.map((transaction) => transaction.toJson()).toList());
    await _prefs.setString(_transactionsKey, json);
  }

  Future<int> loadReportCounter() async {
    return _prefs.getInt(_reportCounterKey) ?? 0;
  }

  Future<void> saveReportCounter(int value) async {
    await _prefs.setInt(_reportCounterKey, value);
  }

  Future<int> loadPinAttemptsRemaining() async {
    return _prefs.getInt(_pinAttemptsKey) ?? 3;
  }

  Future<void> savePinAttemptsRemaining(int value) async {
    await _prefs.setInt(_pinAttemptsKey, value);
  }

  Future<void> clearAll() async {
    await _prefs.remove(_transactionsKey);
    await _prefs.remove(_reportCounterKey);
    await _prefs.remove(_pinAttemptsKey);
  }
}
