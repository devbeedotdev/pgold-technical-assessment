import 'package:flutter/material.dart';

import 'app/locator.dart';
import 'app/router.dart';
import 'stores/dashboard_store.dart';

void main() {
  setupLocator();
  getIt<DashboardStore>().loadDashboard();
  runApp(const PGoldWalletApp());
}

class PGoldWalletApp extends StatelessWidget {
  const PGoldWalletApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'PGold Wallet',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
    );
  }
}
