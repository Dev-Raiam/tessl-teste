import 'package:sqflite/sqflite.dart';

import '../../../../core/database/schema.dart';
import '../../domain/entities/producer.dart';
import '../models/producer_model.dart';

class ProducerLocalDataSource {
  const ProducerLocalDataSource(this._db);

  final Database _db;

  Future<Producer?> findByUser(int userId) => _findOne('user_id = ?', userId);

  Future<Producer?> findById(int id) => _findOne('id = ?', id);

  Future<Producer?> _findOne(String where, int arg) async {
    final rows = await _db.query(DatabaseSchema.producers, where: where, whereArgs: [arg], limit: 1);
    return rows.isEmpty ? null : ProducerModel.fromMap(rows.first);
  }

  Future<int> insert(Producer producer) => _db.insert(DatabaseSchema.producers, ProducerModel.toMap(producer));

  Future<void> update(Producer producer) =>
      _db.update(DatabaseSchema.producers, ProducerModel.toMap(producer), where: 'id = ?', whereArgs: [producer.id]);
}
