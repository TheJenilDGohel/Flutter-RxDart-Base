import 'package:{{project_name}}/networking/graphql_client.dart';
import 'package:{{project_name}}/features/graphql_example/model/example_item.dart';

/// Illustrative schema. Replace operations and decoders with your real schema.
GraphqlOperation<ExampleItem> fetchExampleItem(String id) => GraphqlOperation(
  name: 'ExampleItem',
  document: r'''
query ExampleItem($id: ID!) {
  item(id: $id) { id label }
}
''',
  variables: {'id': id},
  decode: (data) => ExampleItem.fromJson(data['item']),
);

GraphqlOperation<ExampleItem> renameExampleItem(String id, String label) =>
    GraphqlOperation(
      name: 'RenameExampleItem',
      document: r'''
mutation RenameExampleItem($id: ID!, $label: String!) {
  renameItem(id: $id, label: $label) { id label }
}
''',
      variables: {'id': id, 'label': label},
      decode: (data) => ExampleItem.fromJson(data['renameItem']),
    );
