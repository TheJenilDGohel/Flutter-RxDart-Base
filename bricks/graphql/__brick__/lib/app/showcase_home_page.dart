import 'package:adaptive_units/adaptive_units.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:material_ui/material_ui.dart';
import 'package:{{project_name}}/features/auth/auth_panel.dart';
import 'package:{{project_name}}/features/graphql_example/graphql_example_panel.dart';
import 'package:{{project_name}}/networking/graphql_scope.dart';
import 'package:{{project_name}}/redux/actions.dart';
import 'package:{{project_name}}/redux/app_state.dart';
import 'package:{{project_name}}/utils/extensions/context_ext.dart';
import 'package:{{project_name}}/utils/widgets/ui/ui_components.dart';

/// A safe example home: no call until the developer configures HTTPS and acts.
class ShowcaseHomePage extends StatelessWidget {
  const ShowcaseHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final client = GraphqlScope.maybeOf(context);
    final store = StoreProvider.of<AppState>(context);
    return AppScaffold(
      appBarTitle: context.l10n.appTitle,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('GraphQL-first Flutter Base',
                    style: Theme.of(context).textTheme.titleLarge),
                const Text('Redux session · RxDart screen state · typed operations'),
                const SizedBox(height: 12),
                Wrap(children: [
                  TextButton(onPressed: () => store.dispatch(const SetLocaleAction('en')), child: const Text('English')),
                  TextButton(onPressed: () => store.dispatch(const SetLocaleAction('hi')), child: const Text('Hindi')),
                ]),
              ],
            )),
            SizedBox(height: 16.h),
            AppCard(child: client == null
              ? const Text('Configure GRAPHQL_ENDPOINT in .env and restart. The example schema is documented in README.md.')
              : StoreConnector<AppState, (bool, String?)>(
                  converter: (store) {
                    final id = store.state.userData?['id'];
                    return (store.state.authToken != null, id is String ? id : null);
                  },
                  distinct: true,
                  builder: (_, session) => session.$1
                    ? GraphqlExamplePanel(key: ValueKey(session.$2), client: client)
                    : AuthPanel(client: client),
                )),
          ],
        ),
      ),
    );
  }
}
