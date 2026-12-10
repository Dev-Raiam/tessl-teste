import 'package:sojavitrine/app/dependencies.dart';
import 'package:sojavitrine/core/database/app_database.dart';
import 'package:sojavitrine/core/storage/image_storage.dart';
import 'package:sojavitrine/features/auth/data/datasources/session_storage.dart';
import 'package:sojavitrine/features/auth/domain/entities/user.dart';
import 'package:sojavitrine/features/offers/domain/entities/product_image.dart';
import 'package:sojavitrine/features/offers/domain/entities/soy_offer.dart';
import 'package:sojavitrine/features/producer/domain/entities/producer.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Guarda as imagens só em memória, registrando o que foi salvo e apagado.
class FakeImageStorage implements ImageStorage {
  final saved = <String>[];
  final deleted = <String>[];
  final deletedOffers = <int>[];

  @override
  Future<String> save(String sourcePath, int offerId) async {
    final path = '/stored/$offerId/${saved.length}.jpg';
    saved.add(path);
    return path;
  }

  @override
  Future<void> delete(String path) async => deleted.add(path);

  @override
  Future<void> deleteAllFor(int offerId) async => deletedOffers.add(offerId);
}

/// App completo sobre um banco SQLite em memória, sem dados de exemplo.
class TestApp {
  TestApp._(this.deps, this.images);

  final AppDependencies deps;
  final FakeImageStorage images;

  static Future<TestApp> create() async {
    sqfliteFfiInit();
    final db = await AppDatabase.open(factory: databaseFactoryFfiNoIsolate, path: inMemoryDatabasePath);
    final images = FakeImageStorage();
    final deps = await AppDependencies.create(database: db, session: InMemorySessionStorage(), images: images, seed: false);
    return TestApp._(deps, images);
  }

  Future<void> close() => deps.database.close();

  var _emails = 0;

  Future<User> user(UserRole role) async {
    final result = await deps.registerUser(name: 'Usuário', email: 'u${_emails++}@teste.com', password: 'segredo', role: role);
    return result.valueOrNull!;
  }

  /// Produtor com perfil de propriedade criado.
  Future<(User, Producer)> producer({String state = 'MT', String city = 'Sorriso', String farm = 'Fazenda Teste'}) async {
    final u = await user(UserRole.producer);
    final p = await deps.saveProducerProfile(u, Producer(userId: u.id, farmName: farm, state: state, city: city));
    return (u, p.valueOrNull!);
  }

  Future<SoyOffer> offer(User owner, {int priceCents = 13000, double volume = 1000, bool isGmo = true, String title = 'Soja', List<String> images = const []}) async {
    final result = await deps.createOffer(
      owner,
      draft(priceCents: priceCents, volume: volume, isGmo: isGmo, title: title, images: images),
    );
    return result.valueOrNull!;
  }
}

SoyOffer draft({int priceCents = 13000, double volume = 1000, bool isGmo = true, String title = 'Soja', List<String> images = const []}) =>
    SoyOffer(
      title: title,
      priceCents: priceCents,
      availableVolume: volume,
      isGmo: isGmo,
      images: [for (final path in images) ProductImage(filePath: path)],
    );
