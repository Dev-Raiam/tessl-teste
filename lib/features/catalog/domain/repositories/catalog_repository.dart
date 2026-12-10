import '../../../../core/error/result.dart';
import '../entities/catalog_offer.dart';
import '../entities/offer_filter.dart';

/// Leitura do catálogo compartilhado de ofertas de soja.
abstract interface class CatalogRepository {
  Future<Result<List<CatalogOffer>>> search(OfferFilter filter);

  Future<Result<CatalogOffer>> getById(int offerId);

  /// As ofertas com os ids informados, na ordem informada.
  Future<Result<List<CatalogOffer>>> getByIds(List<int> offerIds);

  /// Estados e municípios que têm ofertas, para os filtros de localização.
  Future<Result<Map<String, List<String>>>> locations();
}
