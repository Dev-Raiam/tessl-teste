import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'schema.dart';

/// Abre o banco SQLite local do SojaVitrine.
class AppDatabase {
  AppDatabase._();

  static const fileName = 'sojavitrine.db';

  /// Abre o banco no diretório padrão do aparelho. Em testes, passe um
  /// [factory] (por exemplo o do `sqflite_common_ffi`) e [path] `inMemoryDatabasePath`.
  static Future<Database> open({DatabaseFactory? factory, String? path}) async {
    final dbFactory = factory ?? databaseFactory;
    final dbPath = path ?? p.join(await dbFactory.getDatabasesPath(), fileName);
    return dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: DatabaseSchema.version,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: DatabaseSchema.create,
        onUpgrade: DatabaseSchema.upgrade,
      ),
    );
  }
}
