/// Perfil do produtor e da propriedade rural.
class Producer {
  const Producer({
    this.id,
    required this.userId,
    required this.farmName,
    this.description = '',
    required this.state,
    required this.city,
    this.phone = '',
    this.email = '',
    this.areaHectares,
    this.createdAt,
  });

  final int? id;
  final int userId;
  final String farmName;
  final String description;
  final String state;
  final String city;
  final String phone;
  final String email;
  final double? areaHectares;
  final DateTime? createdAt;

  String get location => '$city - $state';

  Producer copyWith({int? id, DateTime? createdAt}) => Producer(
        id: id ?? this.id,
        userId: userId,
        farmName: farmName,
        description: description,
        state: state,
        city: city,
        phone: phone,
        email: email,
        areaHectares: areaHectares,
        createdAt: createdAt ?? this.createdAt,
      );
}
