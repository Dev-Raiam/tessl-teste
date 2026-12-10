import '../../domain/entities/producer.dart';

abstract final class ProducerModel {
  static Producer fromMap(Map<String, Object?> map, {String prefix = ''}) => Producer(
        id: map['${prefix}id'] as int?,
        userId: map['${prefix}user_id']! as int,
        farmName: map['${prefix}farm_name']! as String,
        description: map['${prefix}description'] as String? ?? '',
        state: map['${prefix}state']! as String,
        city: map['${prefix}city']! as String,
        phone: map['${prefix}phone'] as String? ?? '',
        email: map['${prefix}email'] as String? ?? '',
        areaHectares: (map['${prefix}area_hectares'] as num?)?.toDouble(),
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['${prefix}created_at']! as int),
      );

  static Map<String, Object?> toMap(Producer p) => {
        if (p.id != null) 'id': p.id,
        'user_id': p.userId,
        'farm_name': p.farmName.trim(),
        'description': p.description.trim(),
        'state': p.state,
        'city': p.city.trim(),
        'phone': p.phone.trim(),
        'email': p.email.trim(),
        'area_hectares': p.areaHectares,
        'created_at': (p.createdAt ?? DateTime.now()).millisecondsSinceEpoch,
      };

  /// Colunas do produtor com prefixo, para consultas com JOIN.
  static String selectColumns(String alias, String prefix) => [
        'id', 'user_id', 'farm_name', 'description', 'state', 'city', 'phone', 'email', 'area_hectares', 'created_at',
      ].map((c) => '$alias.$c AS $prefix$c').join(', ');
}
