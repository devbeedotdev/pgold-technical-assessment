class PinService {
  Future<bool> verifyTransactionPin(String pin) async {
    await Future.delayed(const Duration(seconds: 1));

    return pin == '1234';
  }
}
