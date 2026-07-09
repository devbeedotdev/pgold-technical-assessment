import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pgold_tech_assessmement/app/locator.dart';
import 'package:pgold_tech_assessmement/main.dart';
import 'package:pgold_tech_assessmement/stores/dashboard_store.dart';

void main() {
  setUp(() {
    getIt.reset();
    setupLocator();
  });

  testWidgets('loads dashboard content', (WidgetTester tester) async {
    await tester.pumpWidget(const PGoldWalletApp());

    getIt<DashboardStore>().loadDashboard();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(find.text('Ada Okonkwo'), findsOneWidget);
    expect(find.text('Wallet Funding'), findsOneWidget);
  });
}
