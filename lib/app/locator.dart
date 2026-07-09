import 'package:get_it/get_it.dart';

import '../core/services/pin_service.dart';
import '../core/services/wallet_service.dart';
import '../stores/dashboard_store.dart';
import '../stores/pin_store.dart';
import '../stores/report_store.dart';
import '../stores/transaction_detail_store.dart';

final getIt = GetIt.instance;

void setupLocator() {
  getIt.registerLazySingleton(WalletService.new);
  getIt.registerLazySingleton(PinService.new);
  getIt.registerLazySingleton(() => DashboardStore(getIt()));
  getIt.registerLazySingleton(() => TransactionDetailStore(getIt()));
  getIt.registerLazySingleton(() => ReportStore(getIt(), getIt()));
  getIt.registerLazySingleton(PinStore.new);
}
