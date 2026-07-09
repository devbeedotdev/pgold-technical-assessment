import 'package:go_router/go_router.dart';

import '../screens/dashboard/pgold_screen.dart';

final router = GoRouter(
  routes: [
    GoRoute(
      path: PGoldScreen.routePath,
      builder: (context, state) => const PGoldScreen(),
    ),
  ],
);
