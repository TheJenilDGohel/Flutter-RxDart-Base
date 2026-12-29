import 'package:flutter_redux/flutter_redux.dart';
import 'package:material_ui/material_ui.dart';
import 'package:{{project_name}}/features/graphql_example/bloc/example_bloc.dart';
import 'package:{{project_name}}/features/graphql_example/repo/example_repo.dart';
import 'package:{{project_name}}/networking/graphql_client.dart';
import 'package:{{project_name}}/redux/actions.dart';
import 'package:{{project_name}}/redux/app_state.dart';
import 'package:{{project_name}}/utils/extensions/exception_ext.dart';

/// GraphQL query and mutation example. Screen owns BLoC lifetime.
class GraphqlExamplePanel extends StatefulWidget {
  const GraphqlExamplePanel({super.key, required this.client});
  final GraphqlClient client;

  @override
  State<GraphqlExamplePanel> createState() => _GraphqlExamplePanelState();
}

class _GraphqlExamplePanelState extends State<GraphqlExamplePanel> {
  final _id = TextEditingController(text: '1');
  final _label = TextEditingController();
  late final ExampleBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = ExampleBloc(ExampleRepo(widget.client));
  }

  @override
  void dispose() {
    _bloc.dispose();
    _id.dispose();
    _label.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreProvider.of<AppState>(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('GraphQL query and mutation'),
        TextField(
          key: const Key('example-id'),
          controller: _id,
          decoration: const InputDecoration(labelText: 'Item ID'),
        ),
        TextField(
          key: const Key('example-label'),
          controller: _label,
          decoration: const InputDecoration(labelText: 'New label'),
        ),
        StreamBuilder<ExampleState>(
          stream: _bloc.data$,
          builder: (context, snapshot) {
            final state = snapshot.data;
            final busy = state is ExampleLoading;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                FilledButton(
                  key: const Key('example-fetch'),
                  onPressed: busy ? null : () => _bloc.fetch(_id.text.trim()),
                  child: const Text('Fetch item'),
                ),
                OutlinedButton(
                  key: const Key('example-rename'),
                  onPressed: busy ? null : () => _bloc.rename(_id.text.trim(), _label.text),
                  child: const Text('Rename item'),
                ),
                if (state case ExampleLoading()) const LinearProgressIndicator(),
                if (state case ExampleSuccess(:final item))
                  Text('Item: ${item.label}'),
                if (state case ExampleError(:final failure))
                  Text(failure.userMessage(context)),
              ],
            );
          },
        ),
        TextButton(
          key: const Key('example-logout'),
          onPressed: () => store.dispatch(const LogoutAction()),
          child: const Text('Sign out locally'),
        ),
      ],
    );
  }
}
