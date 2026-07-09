import 'package:go_router/go_router.dart';

import '../screens/dashboard/dashboard_screen.dart';
import 'locator.dart';

final router = GoRouter(
  routes: [
    GoRoute(
      path: DashboardScreen.routePath,
      builder: (context, state) => DashboardScreen(store: getIt()),
    ),
  ],
);
