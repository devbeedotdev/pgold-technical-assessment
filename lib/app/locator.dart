import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/services/local_storage_service.dart';
import '../core/services/pin_service.dart';
import '../core/services/wallet_service.dart';
import '../stores/dashboard_store.dart';
import '../stores/pin_store.dart';
import '../stores/report_store.dart';
import '../stores/transaction_detail_store.dart';

final getIt = GetIt.instance;

Future<void> setupLocator() async {
  final prefs = await SharedPreferences.getInstance();
  final storage = LocalStorageService(prefs);
  getIt.registerSingleton(storage);

  final walletService = WalletService(storage);
  await walletService.init();
  getIt.registerSingleton(walletService);

  final pinStore = PinStore();
  await pinStore.init(storage);
  getIt.registerSingleton(pinStore);

  getIt.registerLazySingleton(PinService.new);
  getIt.registerLazySingleton(() => DashboardStore(getIt()));
  getIt.registerLazySingleton(() => TransactionDetailStore(getIt()));
  getIt.registerLazySingleton(() => ReportStore(getIt(), getIt()));
}
