import 'package:flutter/material.dart';

class PGoldScreen extends StatelessWidget {
  static const routePath = '/';

  const PGoldScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('PGold Wallet'),
      ),
    );
  }
}
