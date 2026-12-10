import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../catalog/domain/entities/catalog_offer.dart';
import '../../../catalog/domain/repositories/catalog_repository.dart';
import '../repositories/favorite_repository.dart';

const _buyersOnly = PermissionFailure('Somente compradores podem salvar favoritos.');

/// Adiciona ou remove a oferta dos favoritos do comprador. Devolve se a
/// oferta ficou favoritada.
class ToggleFavorite {
  const ToggleFavorite(this._favorites);

  final FavoriteRepository _favorites;

  Future<Result<bool>> call(User actor, int offerId, {required bool favorite}) async {
    if (!actor.isBuyer) return const Fail(_buyersOnly);
    final result = favorite ? await _favorites.add(actor.id, offerId) : await _favorites.remove(actor.id, offerId);
    return result.fold((_) => Success(favorite), Fail.new);
  }
}

class GetFavoriteIds {
  const GetFavoriteIds(this._favorites);

  final FavoriteRepository _favorites;

  Future<Result<Set<int>>> call(User actor) async {
    if (!actor.isBuyer) return const Success({});
    final result = await _favorites.listByUser(actor.id);
    return result.fold((list) => Success({for (final f in list) f.offerId}), Fail.new);
  }
}

/// As ofertas favoritas do comprador, inclusive as que ficaram indisponíveis.
class GetFavoriteOffers {
  const GetFavoriteOffers(this._favorites, this._catalog);

  final FavoriteRepository _favorites;
  final CatalogRepository _catalog;

  Future<Result<List<CatalogOffer>>> call(User actor) async {
    if (!actor.isBuyer) return const Fail(_buyersOnly);
    final favorites = await _favorites.listByUser(actor.id);
    return switch (favorites) {
      Success(value: final list) => _catalog.getByIds([for (final f in list) f.offerId]),
      Fail(:final failure) => Fail(failure),
    };
  }
}
