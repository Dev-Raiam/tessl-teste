import '../../../../core/error/result.dart';
import '../entities/soy_offer.dart';

/// Gestão das ofertas pelo produtor. Permissões são verificadas nos casos de uso.
abstract interface class OfferRepository {
  /// Grava a oferta e copia as imagens novas para o armazenamento local.
  Future<Result<SoyOffer>> create(SoyOffer offer);

  /// Atualiza a oferta, apaga as imagens removidas e grava as novas.
  Future<Result<SoyOffer>> update(SoyOffer offer);

  Future<Result<void>> delete(int offerId);

  Future<Result<void>> setAvailability(int offerId, bool isAvailable);

  Future<Result<SoyOffer>> getById(int offerId);

  Future<Result<List<SoyOffer>>> getByProducer(int producerId);
}
