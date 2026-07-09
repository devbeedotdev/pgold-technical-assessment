import 'package:flutter/material.dart';

import 'app/router.dart';

void main() {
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
