import 'package:flutter_test/flutter_test.dart';

import 'package:pgold_tech_assessmement/main.dart';

void main() {
  testWidgets('shows PGold Wallet placeholder', (WidgetTester tester) async {
    await tester.pumpWidget(const PGoldWalletApp());

    expect(find.text('PGold Wallet'), findsOneWidget);
  });
}
