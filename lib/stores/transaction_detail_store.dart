import 'package:mobx/mobx.dart';

import '../core/services/wallet_service.dart';
import '../data/models/transaction.dart';

part 'transaction_detail_store.g.dart';

// ignore: library_private_types_in_public_api
class TransactionDetailStore = _TransactionDetailStore
    with _$TransactionDetailStore;

abstract class _TransactionDetailStore with Store {
  final WalletService _walletService;

  _TransactionDetailStore(this._walletService);

  @observable
  Transaction? transaction;

  @observable
  bool isLoading = false;

  @observable
  String? errorMessage;

  @computed
  bool get canReport {
    final currentTransaction = transaction;
    if (currentTransaction == null) {
      return false;
    }

    return (currentTransaction.status == 'successful' ||
            currentTransaction.status == 'pending') &&
        !currentTransaction.hasActiveReport;
  }

  @computed
  String? get reportBlockReason {
    final currentTransaction = transaction;
    if (currentTransaction == null || canReport) {
      return null;
    }

    if (currentTransaction.hasActiveReport) {
      return 'This transaction already has an active report.';
    }

    if (currentTransaction.status == 'failed') {
      return 'This transaction cannot be reported because it failed.';
    }

    if (currentTransaction.status == 'reversed') {
      return 'This transaction cannot be reported because it was reversed.';
    }

    return 'This transaction cannot be reported.';
  }

  @action
  Future<void> loadTransaction(String id) async {
    isLoading = true;
    errorMessage = null;
    transaction = null;

    try {
      transaction = await _walletService.fetchTransactionById(id);
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
    }
  }
}
