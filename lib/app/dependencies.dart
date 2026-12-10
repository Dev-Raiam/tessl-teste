import 'package:sqflite/sqflite.dart';

import '../core/database/app_database.dart';
import '../core/storage/image_storage.dart';
import '../features/auth/data/datasources/auth_local_datasource.dart';
import '../features/auth/data/datasources/session_storage.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/entities/user.dart';
import '../features/auth/domain/usecases/auth_usecases.dart';
import '../features/auth/ui/controllers/session_controller.dart';
import '../features/catalog/data/datasources/catalog_local_datasource.dart';
import '../features/catalog/data/repositories/catalog_repository_impl.dart';
import '../features/catalog/domain/usecases/catalog_usecases.dart';
import '../features/favorites/data/datasources/favorite_local_datasource.dart';
import '../features/favorites/data/repositories/favorite_repository_impl.dart';
import '../features/favorites/domain/usecases/favorite_usecases.dart';
import '../features/favorites/ui/controllers/favorites_controller.dart';
import '../features/offers/data/datasources/offer_local_datasource.dart';
import '../features/offers/data/repositories/offer_repository_impl.dart';
import '../features/offers/domain/usecases/offer_usecases.dart';
import '../features/producer/data/datasources/producer_local_datasource.dart';
import '../features/producer/data/repositories/producer_repository_impl.dart';
import '../features/producer/domain/usecases/producer_usecases.dart';
import 'seed_data.dart';

/// Injeção de dependências manual: cria fontes de dados, repositórios e casos de uso.
class AppDependencies {
  AppDependencies._(this.database, SessionStorage session, ImageStorage images) {
    final offerData = OfferLocalDataSource(database);
    final authRepository = AuthRepositoryImpl(AuthLocalDataSource(database), session);
    final producerRepository = ProducerRepositoryImpl(ProducerLocalDataSource(database));
    final offerRepository = OfferRepositoryImpl(offerData, images);
    final catalogRepository = CatalogRepositoryImpl(CatalogLocalDataSource(database, offerData));
    final favoriteRepository = FavoriteRepositoryImpl(FavoriteLocalDataSource(database));

    registerUser = RegisterUser(authRepository);
    loginUser = LoginUser(authRepository);
    logoutUser = LogoutUser(authRepository);
    getCurrentUser = GetCurrentUser(authRepository);

    getProducerForUser = GetProducerForUser(producerRepository);
    getProducer = GetProducer(producerRepository);
    saveProducerProfile = SaveProducerProfile(producerRepository);

    createOffer = CreateOffer(offerRepository, producerRepository);
    updateOffer = UpdateOffer(offerRepository, producerRepository);
    deleteOffer = DeleteOffer(offerRepository, producerRepository);
    setOfferAvailability = SetOfferAvailability(offerRepository, producerRepository);
    getMyOffers = GetMyOffers(offerRepository, producerRepository);
    getOwnOffer = GetOwnOffer(offerRepository, producerRepository);

    searchOffers = SearchOffers(catalogRepository);
    getCatalogOffer = GetCatalogOffer(catalogRepository);
    getProducerCatalog = GetProducerCatalog(catalogRepository);
    getOfferLocations = GetOfferLocations(catalogRepository);

    toggleFavorite = ToggleFavorite(favoriteRepository);
    getFavoriteIds = GetFavoriteIds(favoriteRepository);
    getFavoriteOffers = GetFavoriteOffers(favoriteRepository, catalogRepository);
  }

  static Future<AppDependencies> create({
    Database? database,
    SessionStorage? session,
    ImageStorage? images,
    bool seed = true,
  }) async {
    final db = database ?? await AppDatabase.open();
    if (seed) await SeedData.insertIfEmpty(db);
    return AppDependencies._(db, session ?? SharedPreferencesSessionStorage(), images ?? LocalImageStorage());
  }

  final Database database;

  late final RegisterUser registerUser;
  late final LoginUser loginUser;
  late final LogoutUser logoutUser;
  late final GetCurrentUser getCurrentUser;

  late final GetProducerForUser getProducerForUser;
  late final GetProducer getProducer;
  late final SaveProducerProfile saveProducerProfile;

  late final CreateOffer createOffer;
  late final UpdateOffer updateOffer;
  late final DeleteOffer deleteOffer;
  late final SetOfferAvailability setOfferAvailability;
  late final GetMyOffers getMyOffers;
  late final GetOwnOffer getOwnOffer;

  late final SearchOffers searchOffers;
  late final GetCatalogOffer getCatalogOffer;
  late final GetProducerCatalog getProducerCatalog;
  late final GetOfferLocations getOfferLocations;

  late final ToggleFavorite toggleFavorite;
  late final GetFavoriteIds getFavoriteIds;
  late final GetFavoriteOffers getFavoriteOffers;

  SessionController createSession() => SessionController(
        register: registerUser,
        login: loginUser,
        logout: logoutUser,
        currentUser: getCurrentUser,
      );

  FavoritesController createFavorites(User user) =>
      FavoritesController(user: user, getIds: getFavoriteIds, toggleFavorite: toggleFavorite);
}
