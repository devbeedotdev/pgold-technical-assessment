import 'package:flutter/material.dart';

import 'app/locator.dart';
import 'app/router.dart';
import 'stores/dashboard_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupLocator();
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
      theme: ThemeData(
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            disabledBackgroundColor: Colors.grey.shade300,
            disabledForegroundColor: Colors.grey.shade600,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            disabledForegroundColor: Colors.grey.shade500,
          ),
        ),
      ),
      routerConfig: router,
    );
  }
}
