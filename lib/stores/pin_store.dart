import 'package:mobx/mobx.dart';

import '../core/services/local_storage_service.dart';
import '../core/services/pin_service.dart';

part 'pin_store.g.dart';

// ignore: library_private_types_in_public_api
class PinStore = _PinStore with _$PinStore;

abstract class _PinStore with Store {
  LocalStorageService? _storage;

  @observable
  String enteredPin = '';

  @observable
  int attemptsRemaining = 3;

  @observable
  bool isVerifying = false;

  @observable
  String? errorMessage;

  @computed
  bool get isBlocked => attemptsRemaining <= 0;

  @action
  Future<void> init(LocalStorageService storage) async {
    _storage = storage;
    attemptsRemaining = await storage.loadPinAttemptsRemaining();
  }

  @action
  Future<void> resetToDefaults() async {
    enteredPin = '';
    attemptsRemaining = 3;
    isVerifying = false;
    errorMessage = null;
    await _storage?.savePinAttemptsRemaining(3);
  }

  @action
  void addDigit(String digit) {
    if (isBlocked || enteredPin.length >= 4) {
      return;
    }

    enteredPin += digit;
  }

  @action
  void removeDigit() {
    if (isBlocked || enteredPin.isEmpty) {
      return;
    }

    enteredPin = enteredPin.substring(0, enteredPin.length - 1);
  }

  @action
  void clearPin() {
    enteredPin = '';
  }

  @action
  Future<bool> verifyPin(PinService service) async {
    isVerifying = true;

    try {
      final isCorrect = await service.verifyTransactionPin(enteredPin);

      if (isCorrect) {
        errorMessage = null;
        return true;
      }

      attemptsRemaining--;
      await _storage?.savePinAttemptsRemaining(attemptsRemaining);

      if (isBlocked) {
        errorMessage = 'Too many attempts. Please try again later.';
      } else {
        errorMessage =
            'Incorrect PIN. $attemptsRemaining attempt${attemptsRemaining == 1 ? '' : 's'} remaining.';
      }

      return false;
    } finally {
      clearPin();
      isVerifying = false;
    }
  }
}
