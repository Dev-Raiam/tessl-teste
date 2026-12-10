import 'package:sqflite/sqflite.dart';

/// Esquema do banco local. Cada nova versão ganha uma entrada em [_migrations].
abstract final class DatabaseSchema {
  static const version = 1;

  static const users = 'users';
  static const producers = 'producers';
  static const offers = 'soy_offers';
  static const images = 'product_images';
  static const favorites = 'favorites';

  static const _v1 = [
    '''
    CREATE TABLE users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      email TEXT NOT NULL UNIQUE,
      password_hash TEXT NOT NULL,
      password_salt TEXT NOT NULL,
      role TEXT NOT NULL CHECK (role IN ('producer', 'buyer')),
      created_at INTEGER NOT NULL
    )
    ''',
    '''
    CREATE TABLE producers (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
      farm_name TEXT NOT NULL,
      description TEXT NOT NULL DEFAULT '',
      state TEXT NOT NULL,
      city TEXT NOT NULL,
      phone TEXT NOT NULL DEFAULT '',
      email TEXT NOT NULL DEFAULT '',
      area_hectares REAL,
      created_at INTEGER NOT NULL
    )
    ''',
    '''
    CREATE TABLE soy_offers (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      producer_id INTEGER NOT NULL REFERENCES producers(id) ON DELETE CASCADE,
      title TEXT NOT NULL,
      description TEXT NOT NULL DEFAULT '',
      price_cents INTEGER NOT NULL CHECK (price_cents > 0),
      unit TEXT NOT NULL,
      available_volume REAL NOT NULL CHECK (available_volume >= 0),
      volume_unit TEXT NOT NULL,
      harvest TEXT NOT NULL DEFAULT '',
      moisture REAL,
      impurities REAL,
      damaged_grains REAL,
      green_grains REAL,
      grade TEXT NOT NULL,
      is_gmo INTEGER NOT NULL DEFAULT 1,
      certifications TEXT NOT NULL DEFAULT '',
      production_info TEXT NOT NULL DEFAULT '',
      is_available INTEGER NOT NULL DEFAULT 1,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL
    )
    ''',
    '''
    CREATE TABLE product_images (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      offer_id INTEGER NOT NULL REFERENCES soy_offers(id) ON DELETE CASCADE,
      file_path TEXT NOT NULL,
      position INTEGER NOT NULL DEFAULT 0
    )
    ''',
    '''
    CREATE TABLE favorites (
      user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      offer_id INTEGER NOT NULL REFERENCES soy_offers(id) ON DELETE CASCADE,
      created_at INTEGER NOT NULL,
      PRIMARY KEY (user_id, offer_id)
    )
    ''',
    'CREATE INDEX idx_offers_producer ON soy_offers(producer_id)',
    'CREATE INDEX idx_offers_price ON soy_offers(price_cents)',
    'CREATE INDEX idx_producers_state ON producers(state, city)',
    'CREATE INDEX idx_images_offer ON product_images(offer_id, position)',
  ];

  static const Map<int, List<String>> _migrations = {1: _v1};

  static Future<void> create(Database db, int version) => upgrade(db, 0, version);

  static Future<void> upgrade(Database db, int from, int to) async {
    final batch = db.batch();
    for (var v = from + 1; v <= to; v++) {
      for (final statement in _migrations[v] ?? const <String>[]) {
        batch.execute(statement);
      }
    }
    await batch.commit(noResult: true);
  }
}
