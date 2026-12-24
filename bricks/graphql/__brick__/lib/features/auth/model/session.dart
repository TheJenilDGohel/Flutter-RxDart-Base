/// A typed session returned by the illustrative GraphQL sign-in mutation.
final class Session {
  const Session({required this.accessToken, required this.id, required this.name});
  final String accessToken;
  final String id;
  final String name;
  Map<String, dynamic> get profile => {'id': id, 'name': name};

  factory Session.fromJson(Object? value) {
    if (value is! Map<String, Object?>) throw const FormatException();
    final token = value['accessToken'];
    final user = value['user'];
    if (token is! String || token.trim().isEmpty || user is! Map<String, Object?>) {
      throw const FormatException();
    }
    final id = user['id'];
    final name = user['name'];
    if (id is! String || name is! String) throw const FormatException();
    return Session(accessToken: token, id: id, name: name);
  }
}
