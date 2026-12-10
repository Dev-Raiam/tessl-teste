enum UserRole {
  producer('Produtor'),
  buyer('Comprador');

  const UserRole(this.label);

  final String label;

  static UserRole fromName(String name) => values.byName(name);
}

class User {
  const User({required this.id, required this.name, required this.email, required this.role, required this.createdAt});

  final int id;
  final String name;
  final String email;
  final UserRole role;
  final DateTime createdAt;

  bool get isProducer => role == UserRole.producer;
  bool get isBuyer => role == UserRole.buyer;
}
