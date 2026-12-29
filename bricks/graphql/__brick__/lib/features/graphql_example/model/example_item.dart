final class ExampleItem {
  const ExampleItem({required this.id, required this.label});
  final String id;
  final String label;

  factory ExampleItem.fromJson(Object? value) {
    if (value is! Map<String, Object?>) throw const FormatException();
    final id = value['id'];
    final label = value['label'];
    if (id is! String || label is! String) throw const FormatException();
    return ExampleItem(id: id, label: label);
  }
}
