import 'package:flutter_redux/flutter_redux.dart';
import 'package:material_ui/material_ui.dart';
import 'package:{{project_name}}/features/auth/bloc/auth_bloc.dart';
import 'package:{{project_name}}/features/auth/repo/auth_repo.dart';
import 'package:{{project_name}}/networking/graphql_client.dart';
import 'package:{{project_name}}/networking/graphql_response.dart';
import 'package:{{project_name}}/redux/actions.dart';
import 'package:{{project_name}}/redux/app_state.dart';
import 'package:{{project_name}}/utils/extensions/exception_ext.dart';

class AuthPanel extends StatefulWidget {
  const AuthPanel({super.key, required this.client});
  final GraphqlClient client;

  @override
  State<AuthPanel> createState() => _AuthPanelState();
}

class _AuthPanelState extends State<AuthPanel> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  late final AuthBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = AuthBloc(AuthRepo(widget.client));
  }

  @override
  void dispose() {
    _bloc.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final store = StoreProvider.of<AppState>(context);
    final session = await _bloc.signIn(_email.text.trim(), _password.text);
    if (!mounted || session == null) return;
    _password.clear();
    store.dispatch(SetSessionAction(session.accessToken, session.profile));
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text('GraphQL sign-in'),
      TextField(
        key: const Key('auth-email'),
        controller: _email,
        decoration: const InputDecoration(labelText: 'Email'),
        keyboardType: TextInputType.emailAddress,
      ),
      TextField(
        key: const Key('auth-password'),
        controller: _password,
        decoration: const InputDecoration(labelText: 'Password'),
        obscureText: true,
      ),
      const SizedBox(height: 16),
      StreamBuilder<GraphqlResponse<bool>>(
        stream: _bloc.state$,
        builder: (context, snapshot) {
          final state = snapshot.data;
          final loading = state is LoadingResponse<bool>;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state case ErrorResponse<bool>(:final error))
                Text(error.userMessage(context)),
              FilledButton(
                key: const Key('auth-submit'),
                onPressed: loading ? null : _submit,
                child: Text(loading ? 'Signing in…' : 'Sign in with GraphQL'),
              ),
            ],
          );
        },
      ),
    ],
  );
}
