import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:{{project_name}}/features/showcase/showcase_home_page.dart';
import 'package:{{project_name}}/utils/router/routes.dart';

/// App navigation: one [GoRouter], so deep links, Android App Links, iOS
/// Universal Links, web URLs and predictive back all resolve the same paths.
///
/// Add GraphQL features by defining a Routes constant and GoRoute below.
abstract final class AppRouter {
  /// Root navigator key, for navigation that starts outside the widget tree
  /// (a notification tap): `AppRouter.navigatorKey.currentContext`.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  /// The router `MaterialApp.router` uses.
  static final GoRouter router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: Routes.showcase,
    routes: [
      GoRoute(
        path: Routes.showcase,
        builder: (_, _) => const ShowcaseHomePage(),
      ),
      // wire_route:routes — new GoRoute entries are added above this line.
    ],
    // An unknown link opens the start screen instead of an error page.
    errorBuilder: (_, _) => const ShowcaseHomePage(),
  );
}
