import 'package:go_router/go_router.dart';

import '../screens/dashboard/dashboard_screen.dart';
import '../screens/report_transaction/report_transaction_screen.dart';
import '../screens/transaction_details/transaction_details_screen.dart';
import 'locator.dart';

final router = GoRouter(
  routes: [
    GoRoute(
      path: DashboardScreen.routePath,
      builder: (context, state) => DashboardScreen(store: getIt()),
    ),
    GoRoute(
      path: TransactionDetailsScreen.routePath,
      builder: (context, state) => TransactionDetailsScreen(
        transactionId: state.pathParameters['id']!,
        store: getIt(),
      ),
    ),
    GoRoute(
      path: ReportTransactionScreen.routePath,
      builder: (context, state) => ReportTransactionScreen(
        transactionId: state.pathParameters['transactionId']!,
        store: getIt(),
      ),
    ),
  ],
);
