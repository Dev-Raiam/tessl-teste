import '../../../offers/domain/entities/soy_offer.dart';
import '../../../producer/domain/entities/producer.dart';

/// Oferta como aparece no catálogo: a oferta e o produtor que a publicou.
class CatalogOffer {
  const CatalogOffer({required this.offer, required this.producer});

  final SoyOffer offer;
  final Producer producer;

  int get id => offer.id!;
}
