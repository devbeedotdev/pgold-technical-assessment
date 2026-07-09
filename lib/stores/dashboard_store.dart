import 'package:mobx/mobx.dart';

import '../core/services/wallet_service.dart';
import '../data/models/transaction.dart';
import '../data/models/user_wallet.dart';

part 'dashboard_store.g.dart';

// ignore: library_private_types_in_public_api
class DashboardStore = _DashboardStore with _$DashboardStore;

abstract class _DashboardStore with Store {
  final WalletService _walletService;

  _DashboardStore(this._walletService);

  @observable
  UserWallet? wallet;

  @observable
  ObservableList<Transaction> transactions = ObservableList<Transaction>();

  @observable
  bool isLoading = false;

  @observable
  String? errorMessage;

  @computed
  bool get isEmpty =>
      !isLoading && errorMessage == null && transactions.isEmpty;

  @action
  Future<void> loadDashboard() async {
    isLoading = true;
    errorMessage = null;

    try {
      final results = await Future.wait([
        _walletService.fetchDashboard(),
        _walletService.fetchTransactions(),
      ]);

      wallet = results[0] as UserWallet;
      transactions
        ..clear()
        ..addAll(results[1] as List<Transaction>);
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
    }
  }
}
