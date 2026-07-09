import 'package:flutter_test/flutter_test.dart';
import 'package:mobx/mobx.dart';

import 'package:pgold_tech_assessmement/core/services/pin_service.dart';
import 'package:pgold_tech_assessmement/stores/pin_store.dart';

void main() {
  late PinStore store;
  late PinService pinService;

  setUp(() {
    store = PinStore();
    pinService = PinService();
  });

  test('addDigit appends up to 4 digits when not blocked', () {
    runInAction(() {
      store.addDigit('1');
      store.addDigit('2');
      store.addDigit('3');
      store.addDigit('4');
      store.addDigit('5');
    });

    expect(store.enteredPin, '1234');
  });

  test('removeDigit removes the last entered digit', () {
    runInAction(() {
      store.addDigit('1');
      store.addDigit('2');
      store.removeDigit();
    });

    expect(store.enteredPin, '1');
  });

  test('clearPin resets entered pin after verification attempt', () async {
    runInAction(() {
      store.addDigit('1');
      store.addDigit('2');
      store.addDigit('3');
      store.addDigit('4');
    });

    await store.verifyPin(pinService);

    expect(store.enteredPin, isEmpty);
  });

  test('verifyPin returns true for correct pin and clears input', () async {
    runInAction(() {
      store.addDigit('1');
      store.addDigit('2');
      store.addDigit('3');
      store.addDigit('4');
    });

    final result = await store.verifyPin(pinService);

    expect(result, isTrue);
    expect(store.enteredPin, isEmpty);
    expect(store.attemptsRemaining, 3);
    expect(store.errorMessage, isNull);
  });

  test('verifyPin decrements attempts and sets error on wrong pin', () async {
    runInAction(() {
      store.addDigit('0');
      store.addDigit('0');
      store.addDigit('0');
      store.addDigit('0');
    });

    final result = await store.verifyPin(pinService);

    expect(result, isFalse);
    expect(store.attemptsRemaining, 2);
    expect(store.errorMessage, contains('2 attempts remaining'));
    expect(store.enteredPin, isEmpty);
  });

  test('isBlocked after three failed attempts and blocks further digit entry', () async {
    for (var attempt = 0; attempt < 3; attempt++) {
      runInAction(() {
        store.addDigit('0');
        store.addDigit('0');
        store.addDigit('0');
        store.addDigit('0');
      });

      await store.verifyPin(pinService);
    }

    expect(store.isBlocked, isTrue);
    expect(store.attemptsRemaining, 0);

    runInAction(() {
      store.addDigit('1');
    });

    expect(store.enteredPin, isEmpty);
  });
}
