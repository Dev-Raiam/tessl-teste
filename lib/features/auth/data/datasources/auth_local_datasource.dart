import 'package:sqflite/sqflite.dart';

import '../../../../core/database/schema.dart';
import '../../domain/entities/user.dart';
import '../models/user_model.dart';

class AuthLocalDataSource {
  const AuthLocalDataSource(this._db);

  final Database _db;

  Future<UserModel?> findByEmail(String email) async {
    final rows = await _db.query(DatabaseSchema.users, where: 'email = ?', whereArgs: [email], limit: 1);
    return rows.isEmpty ? null : UserModel.fromMap(rows.first);
  }

  Future<UserModel?> findById(int id) async {
    final rows = await _db.query(DatabaseSchema.users, where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : UserModel.fromMap(rows.first);
  }

  Future<int> insert({
    required String name,
    required String email,
    required String passwordHash,
    required String passwordSalt,
    required UserRole role,
    required DateTime createdAt,
  }) =>
      _db.insert(DatabaseSchema.users, {
        'name': name,
        'email': email,
        'password_hash': passwordHash,
        'password_salt': passwordSalt,
        'role': role.name,
        'created_at': createdAt.millisecondsSinceEpoch,
      });
}
