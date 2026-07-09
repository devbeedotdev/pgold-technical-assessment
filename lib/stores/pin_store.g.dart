// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pin_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$PinStore on _PinStore, Store {
  Computed<bool>? _$isBlockedComputed;

  @override
  bool get isBlocked => (_$isBlockedComputed ??= Computed<bool>(
    () => super.isBlocked,
    name: '_PinStore.isBlocked',
  )).value;

  late final _$enteredPinAtom = Atom(
    name: '_PinStore.enteredPin',
    context: context,
  );

  @override
  String get enteredPin {
    _$enteredPinAtom.reportRead();
    return super.enteredPin;
  }

  @override
  set enteredPin(String value) {
    _$enteredPinAtom.reportWrite(value, super.enteredPin, () {
      super.enteredPin = value;
    });
  }

  late final _$attemptsRemainingAtom = Atom(
    name: '_PinStore.attemptsRemaining',
    context: context,
  );

  @override
  int get attemptsRemaining {
    _$attemptsRemainingAtom.reportRead();
    return super.attemptsRemaining;
  }

  @override
  set attemptsRemaining(int value) {
    _$attemptsRemainingAtom.reportWrite(value, super.attemptsRemaining, () {
      super.attemptsRemaining = value;
    });
  }

  late final _$isVerifyingAtom = Atom(
    name: '_PinStore.isVerifying',
    context: context,
  );

  @override
  bool get isVerifying {
    _$isVerifyingAtom.reportRead();
    return super.isVerifying;
  }

  @override
  set isVerifying(bool value) {
    _$isVerifyingAtom.reportWrite(value, super.isVerifying, () {
      super.isVerifying = value;
    });
  }

  late final _$errorMessageAtom = Atom(
    name: '_PinStore.errorMessage',
    context: context,
  );

  @override
  String? get errorMessage {
    _$errorMessageAtom.reportRead();
    return super.errorMessage;
  }

  @override
  set errorMessage(String? value) {
    _$errorMessageAtom.reportWrite(value, super.errorMessage, () {
      super.errorMessage = value;
    });
  }

  late final _$initAsyncAction = AsyncAction(
    '_PinStore.init',
    context: context,
  );

  @override
  Future<void> init(LocalStorageService storage) {
    return _$initAsyncAction.run(() => super.init(storage));
  }

  late final _$resetToDefaultsAsyncAction = AsyncAction(
    '_PinStore.resetToDefaults',
    context: context,
  );

  @override
  Future<void> resetToDefaults() {
    return _$resetToDefaultsAsyncAction.run(() => super.resetToDefaults());
  }

  late final _$verifyPinAsyncAction = AsyncAction(
    '_PinStore.verifyPin',
    context: context,
  );

  @override
  Future<bool> verifyPin(PinService service) {
    return _$verifyPinAsyncAction.run(() => super.verifyPin(service));
  }

  late final _$_PinStoreActionController = ActionController(
    name: '_PinStore',
    context: context,
  );

  @override
  void addDigit(String digit) {
    final _$actionInfo = _$_PinStoreActionController.startAction(
      name: '_PinStore.addDigit',
    );
    try {
      return super.addDigit(digit);
    } finally {
      _$_PinStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void removeDigit() {
    final _$actionInfo = _$_PinStoreActionController.startAction(
      name: '_PinStore.removeDigit',
    );
    try {
      return super.removeDigit();
    } finally {
      _$_PinStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void clearPin() {
    final _$actionInfo = _$_PinStoreActionController.startAction(
      name: '_PinStore.clearPin',
    );
    try {
      return super.clearPin();
    } finally {
      _$_PinStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
enteredPin: ${enteredPin},
attemptsRemaining: ${attemptsRemaining},
isVerifying: ${isVerifying},
errorMessage: ${errorMessage},
isBlocked: ${isBlocked}
    ''';
  }
}
