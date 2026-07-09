import 'package:flutter_test/flutter_test.dart';
import 'package:mobx/mobx.dart';

import 'package:pgold_tech_assessmement/core/services/wallet_service.dart';
import 'package:pgold_tech_assessmement/data/models/transaction.dart';
import 'package:pgold_tech_assessmement/stores/transaction_detail_store.dart';

Transaction _transaction({
  required String status,
  required bool hasActiveReport,
}) {
  return Transaction(
    id: 'txn_test',
    reference: 'PG-TEST-001',
    title: 'Test Transaction',
    amount: 1000,
    fee: 0,
    type: 'wallet_funding',
    status: status,
    direction: 'credit',
    description: 'Test description',
    date: DateTime.parse('2026-07-07T10:30:00Z'),
    hasActiveReport: hasActiveReport,
  );
}

void main() {
  late TransactionDetailStore store;

  setUp(() {
    store = TransactionDetailStore(WalletService());
  });

  test('successful + no active report -> canReport true, reportBlockReason null', () {
    runInAction(() {
      store.transaction = _transaction(
        status: 'successful',
        hasActiveReport: false,
      );
    });

    expect(store.canReport, isTrue);
    expect(store.reportBlockReason, isNull);
  });

  test('pending + no active report -> canReport true', () {
    runInAction(() {
      store.transaction = _transaction(
        status: 'pending',
        hasActiveReport: false,
      );
    });

    expect(store.canReport, isTrue);
    expect(store.reportBlockReason, isNull);
  });

  test('failed -> canReport false, correct reason message', () {
    runInAction(() {
      store.transaction = _transaction(
        status: 'failed',
        hasActiveReport: false,
      );
    });

    expect(store.canReport, isFalse);
    expect(
      store.reportBlockReason,
      'This transaction cannot be reported because it failed.',
    );
  });

  test('reversed -> canReport false, correct reason message', () {
    runInAction(() {
      store.transaction = _transaction(
        status: 'reversed',
        hasActiveReport: false,
      );
    });

    expect(store.canReport, isFalse);
    expect(
      store.reportBlockReason,
      'This transaction cannot be reported because it was reversed.',
    );
  });

  test('successful + hasActiveReport true -> canReport false, correct reason message', () {
    runInAction(() {
      store.transaction = _transaction(
        status: 'successful',
        hasActiveReport: true,
      );
    });

    expect(store.canReport, isFalse);
    expect(
      store.reportBlockReason,
      'This transaction already has an active report.',
    );
  });
}
