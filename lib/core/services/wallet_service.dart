import '../../data/models/report.dart';
import '../../data/models/report_reason.dart';
import '../../data/models/transaction.dart';
import '../../data/models/user_wallet.dart';
import 'debug_config.dart';
import 'exceptions.dart';
import 'local_storage_service.dart';

class WalletService {
  WalletService([LocalStorageService? storage]) : _storage = storage;

  final LocalStorageService? _storage;

  List<Transaction> _transactions = _seedTransactions();
  int _reportCounter = 0;

  static List<Transaction> _seedTransactions() {
    return [
      Transaction(
        id: 'txn_001',
        reference: 'PG-20260707-001',
        title: 'Wallet Funding',
        amount: 50000,
        fee: 0,
        type: 'wallet_funding',
        status: 'successful',
        direction: 'credit',
        description: 'Wallet funded via bank transfer',
        date: DateTime.parse('2026-07-07T10:30:00Z'),
        hasActiveReport: false,
      ),
      Transaction(
        id: 'txn_002',
        reference: 'PG-20260707-002',
        title: 'Withdrawal',
        amount: 20000,
        fee: 100,
        type: 'withdrawal',
        status: 'pending',
        direction: 'debit',
        description: 'Withdrawal to saved bank account',
        date: DateTime.parse('2026-07-07T12:10:00Z'),
        hasActiveReport: false,
      ),
      Transaction(
        id: 'txn_003',
        reference: 'PG-20260707-003',
        title: 'Gift Card Trade',
        amount: 85000,
        fee: 0,
        type: 'gift_card_trade',
        status: 'failed',
        direction: 'credit',
        description: 'Gift card trade payout',
        date: DateTime.parse('2026-07-06T09:15:00Z'),
        hasActiveReport: false,
      ),
      Transaction(
        id: 'txn_004',
        reference: 'PG-20260707-004',
        title: 'Crypto Trade',
        amount: 120000,
        fee: 500,
        type: 'crypto_trade',
        status: 'successful',
        direction: 'credit',
        description: 'Crypto sale payout',
        date: DateTime.parse('2026-07-05T16:45:00Z'),
        hasActiveReport: true,
      ),
    ];
  }

  Future<void> init() async {
    final storage = _storage;
    if (storage == null) {
      return;
    }

    final savedTransactions = await storage.loadTransactions();
    if (savedTransactions != null) {
      _transactions = savedTransactions;
      _reportCounter = await storage.loadReportCounter();
      return;
    }

    await _persist();
  }

  Future<void> _persist() async {
    final storage = _storage;
    if (storage == null) {
      return;
    }

    await storage.saveTransactions(_transactions);
    await storage.saveReportCounter(_reportCounter);
  }

  Future<void> resetToSeed() async {
    _transactions = _seedTransactions();
    _reportCounter = 0;
    await _persist();
  }

  Future<UserWallet> fetchDashboard() async {
    if (DebugConfig.forceDashboardError) {
      throw ServerException('Failed to load dashboard.');
    }

    await Future.delayed(const Duration(seconds: 1));

    return const UserWallet(
      name: 'Ada Okonkwo',
      walletBalance: 235000,
      kycLevel: 2,
    );
  }

  Future<List<Transaction>> fetchTransactions() async {
    await Future.delayed(const Duration(seconds: 1));

    return List<Transaction>.from(_transactions);
  }

  Future<Transaction> fetchTransactionById(String id) async {
    if (DebugConfig.forceTransactionNotFound) {
      throw TransactionNotFoundException();
    }

    await Future.delayed(const Duration(seconds: 1));

    final index = _transactions.indexWhere((transaction) => transaction.id == id);
    if (index == -1) {
      throw TransactionNotFoundException();
    }

    return _transactions[index];
  }

  Future<Report> submitTransactionReport(
    String transactionId,
    ReportReason reason,
    String description,
  ) async {
    if (DebugConfig.forceServerErrorOnReport) {
      throw ServerException('Failed to submit report.');
    }

    await Future.delayed(const Duration(seconds: 1));

    final index =
        _transactions.indexWhere((transaction) => transaction.id == transactionId);
    if (index == -1) {
      throw TransactionNotFoundException();
    }

    final transaction = _transactions[index];
    if (transaction.hasActiveReport) {
      throw DuplicateReportException();
    }

    _transactions[index] = transaction.copyWith(hasActiveReport: true);

    _reportCounter++;
    await _persist();

    return Report(
      id: 'report_$_reportCounter',
      transactionId: transactionId,
      reason: reason,
      description: description,
      createdAt: DateTime.now(),
    );
  }
}
