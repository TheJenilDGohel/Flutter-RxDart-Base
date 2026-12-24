import 'package:flutter/widgets.dart';
import 'package:{{project_name}}/networking/graphql_client.dart';

/// Injects the single GraphQL client at the app composition boundary.
final class GraphqlScope extends InheritedWidget {
  const GraphqlScope({super.key, required this.client, required super.child});
  final GraphqlClient? client;

  static GraphqlClient? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GraphqlScope>()?.client;

  @override
  bool updateShouldNotify(GraphqlScope oldWidget) =>
      !identical(client, oldWidget.client);
}
