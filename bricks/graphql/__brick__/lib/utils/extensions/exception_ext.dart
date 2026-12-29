import 'package:flutter/widgets.dart';
import 'package:{{project_name}}/networking/graphql_client.dart';
import 'package:{{project_name}}/utils/extensions/context_ext.dart';

/// Never display GraphQL server error text or request variables.
extension GraphqlFailureUIExt on GraphqlFailure {
  String userMessage(BuildContext context) => switch (kind) {
    GraphqlFailureKind.unauthenticated => context.l10n.errorUnauthorized,
    GraphqlFailureKind.forbidden => context.l10n.errorForbidden,
    GraphqlFailureKind.network => context.l10n.errorNoInternet,
    _ => context.l10n.errorGeneric,
  };
}
