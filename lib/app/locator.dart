import 'package:get_it/get_it.dart';

import '../core/services/wallet_service.dart';
import '../stores/dashboard_store.dart';

final getIt = GetIt.instance;

void setupLocator() {
  getIt.registerLazySingleton(WalletService.new);
  getIt.registerLazySingleton(() => DashboardStore(getIt()));
}
