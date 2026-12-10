import 'package:sqflite/sqflite.dart';

import '../../../../core/database/schema.dart';
import '../../domain/entities/favorite.dart';

class FavoriteLocalDataSource {
  const FavoriteLocalDataSource(this._db);

  final Database _db;

  Future<void> insert(int userId, int offerId) => _db.insert(
        DatabaseSchema.favorites,
        {'user_id': userId, 'offer_id': offerId, 'created_at': DateTime.now().millisecondsSinceEpoch},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );

  Future<void> delete(int userId, int offerId) =>
      _db.delete(DatabaseSchema.favorites, where: 'user_id = ? AND offer_id = ?', whereArgs: [userId, offerId]);

  Future<List<Favorite>> byUser(int userId) async {
    final rows = await _db.query(
      DatabaseSchema.favorites,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return [
      for (final r in rows)
        Favorite(
          userId: r['user_id']! as int,
          offerId: r['offer_id']! as int,
          createdAt: DateTime.fromMillisecondsSinceEpoch(r['created_at']! as int),
        ),
    ];
  }
}
