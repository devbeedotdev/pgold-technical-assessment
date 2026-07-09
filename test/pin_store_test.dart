import 'package:flutter_test/flutter_test.dart';
import 'package:mobx/mobx.dart';

import 'package:pgold_tech_assessmement/core/services/pin_service.dart';
import 'package:pgold_tech_assessmement/stores/pin_store.dart';

class FakePinService extends PinService {
  FakePinService({required this.shouldSucceed});

  final bool shouldSucceed;

  @override
  Future<bool> verifyTransactionPin(String pin) async {
    return shouldSucceed;
  }
}

void _enterPin(PinStore store, String pin) {
  runInAction(() {
    for (final digit in pin.split('')) {
      store.addDigit(digit);
    }
  });
}

void main() {
  late PinStore store;

  setUp(() {
    store = PinStore();
  });

  test('correct pin resolves verifyPin true, attemptsRemaining unchanged', () async {
    _enterPin(store, '1234');

    final result = await store.verifyPin(FakePinService(shouldSucceed: true));

    expect(result, isTrue);
    expect(store.attemptsRemaining, 3);
    expect(store.enteredPin, isEmpty);
  });

  test('wrong pin resolves verifyPin false, attemptsRemaining decrements by 1', () async {
    _enterPin(store, '0000');

    final result = await store.verifyPin(FakePinService(shouldSucceed: false));

    expect(result, isFalse);
    expect(store.attemptsRemaining, 2);
    expect(store.enteredPin, isEmpty);
  });

  test('after 3 wrong attempts, isBlocked becomes true', () async {
    final fakeService = FakePinService(shouldSucceed: false);

    for (var attempt = 0; attempt < 3; attempt++) {
      _enterPin(store, '0000');
      await store.verifyPin(fakeService);
    }

    expect(store.isBlocked, isTrue);
    expect(store.attemptsRemaining, 0);
  });

  test('enteredPin is always empty after verifyPin completes, regardless of outcome', () async {
    _enterPin(store, '1234');
    await store.verifyPin(FakePinService(shouldSucceed: true));
    expect(store.enteredPin, isEmpty);

    _enterPin(store, '0000');
    await store.verifyPin(FakePinService(shouldSucceed: false));
    expect(store.enteredPin, isEmpty);
  });
}
