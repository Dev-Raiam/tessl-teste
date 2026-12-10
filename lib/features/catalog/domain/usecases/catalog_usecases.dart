import '../../../../core/error/result.dart';
import '../entities/catalog_offer.dart';
import '../entities/offer_filter.dart';
import '../repositories/catalog_repository.dart';

class SearchOffers {
  const SearchOffers(this._repository);

  final CatalogRepository _repository;

  Future<Result<List<CatalogOffer>>> call(OfferFilter filter) => _repository.search(filter);
}

class GetCatalogOffer {
  const GetCatalogOffer(this._repository);

  final CatalogRepository _repository;

  Future<Result<CatalogOffer>> call(int offerId) => _repository.getById(offerId);
}

/// Ofertas de um produtor para o perfil público. Mostra também as
/// indisponíveis, que aparecem com selo.
class GetProducerCatalog {
  const GetProducerCatalog(this._repository);

  final CatalogRepository _repository;

  Future<Result<List<CatalogOffer>>> call(int producerId) =>
      _repository.search(OfferFilter(producerId: producerId, onlyAvailable: false));
}

class GetOfferLocations {
  const GetOfferLocations(this._repository);

  final CatalogRepository _repository;

  Future<Result<Map<String, List<String>>>> call() => _repository.locations();
}
