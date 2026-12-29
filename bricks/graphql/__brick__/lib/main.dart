import 'package:material_ui/material_ui.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:adaptive_units/adaptive_units.dart';
import 'package:{{project_name}}/l10n/generated/app_localizations.dart';
import 'package:toastification/toastification.dart';
import 'package:redux/redux.dart';
import 'package:{{project_name}}/redux/app_state.dart';
import 'package:{{project_name}}/redux/app_store.dart';
import 'package:{{project_name}}/networking/graphql_client.dart';
import 'package:{{project_name}}/networking/graphql_scope.dart';
import 'package:{{project_name}}/resources/app_breakpoints.dart';
import 'package:{{project_name}}/resources/res_colors.dart';
import 'package:{{project_name}}/resources/app_typography.dart';
import 'package:{{project_name}}/utils/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables from .env
  await dotenv.load(fileName: '.env');
  // Example of injecting variables manually (e.g., merging with Platform.environment):
  // dotenv.env.addAll({'EXTRA_VAR': 'value'});

  // Initialize Redux store and hydrate from SharedPreferences
  final Store<AppState> store = await AppStore.init();

  // The placeholder endpoint is intentionally disabled; no unsolicited calls.
  final endpoint = Uri.tryParse(dotenv.env['GRAPHQL_ENDPOINT'] ?? '');
  final client = endpoint != null && endpoint.scheme == 'https' &&
      endpoint.host.isNotEmpty && endpoint.host != 'example.invalid' &&
      endpoint.userInfo.isEmpty && !endpoint.hasQuery && !endpoint.hasFragment
      ? GraphqlClient(endpoint: endpoint, tokenProvider: () async => store.state.authToken)
      : null;
  runApp(MyApp(store: store, client: client));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.store, this.client});

  final Store<AppState> store;
  final GraphqlClient? client;

  @override
  Widget build(BuildContext context) {
    return GraphqlScope(client: client, child: StoreProvider<AppState>(
      store: store,
      child: StoreConnector<AppState, String>(
        converter: (store) => store.state.locale,
        builder: (context, locale) {
          // Sizes are written against the phone design. adaptive_units scales
          // them below 600dp and runs 1:1 from 600dp up, where screens lay
          // out by WindowSize instead; resizes (rotation, fold, split screen)
          // rebuild the widgets whose scale changed.
          return AdaptiveUnitsApp(
            designSize: AppBreakpoints.phoneDesign,
            minTextAdapt: true,
            builder: (_, _) => ToastificationWrapper(
              child: MaterialApp.router(
                debugShowCheckedModeBanner: false,
                routerConfig: AppRouter.router,
                locale: Locale(locale),
                localizationsDelegates: const [
                  // Prefer the standalone widget-library delegates on older SDKs.
                  ...GlobalMaterialLocalizations.delegates,
                  ...AppLocalizations.localizationsDelegates,
                ],
                supportedLocales: AppLocalizations.supportedLocales,
                theme: ThemeData(
                  colorScheme: ColorScheme.fromSeed(
                    seedColor: ResColors.primary,
                  ),
                  textTheme: AppTypography.textTheme,
                  useMaterial3: true,
                ),
              ),
            ),
          );
        },
      ),
    ));
  }
}
