import 'package:flutter_test/flutter_test.dart';
import 'package:mobx/mobx.dart';

import 'package:pgold_tech_assessmement/core/services/wallet_service.dart';
import 'package:pgold_tech_assessmement/data/models/report_reason.dart';
import 'package:pgold_tech_assessmement/stores/pin_store.dart';
import 'package:pgold_tech_assessmement/stores/report_store.dart';

void main() {
  late ReportStore store;

  setUp(() {
    store = ReportStore(WalletService(), PinStore());
  });

  test('isFormValid is false with no reason selected', () {
    runInAction(() {
      store.setDescription('a' * 20);
    });

    expect(store.isFormValid, isFalse);
  });

  test('isFormValid is false with description under 20 chars', () {
    runInAction(() {
      store.setReason(ReportReason.other);
      store.setDescription('too short');
    });

    expect(store.isFormValid, isFalse);
  });

  test('isFormValid is false with description over 250 chars', () {
    runInAction(() {
      store.setReason(ReportReason.other);
      store.setDescription('a' * 251);
    });

    expect(store.isFormValid, isFalse);
  });

  test('isFormValid is true with a reason selected and valid-length description', () {
    runInAction(() {
      store.setReason(ReportReason.wrongAmount);
      store.setDescription('a' * 20);
    });

    expect(store.isFormValid, isTrue);
  });

  test('reset() correctly clears all fields', () {
    runInAction(() {
      store.setReason(ReportReason.suspectedFraud);
      store.setDescription('a' * 25);
      store.isSubmitting = true;
      store.errorMessage = 'Something went wrong';
      store.submitSucceeded = true;
    });

    runInAction(store.reset);

    expect(store.selectedReason, isNull);
    expect(store.description, isEmpty);
    expect(store.isSubmitting, isFalse);
    expect(store.errorMessage, isNull);
    expect(store.submitSucceeded, isFalse);
  });
}
