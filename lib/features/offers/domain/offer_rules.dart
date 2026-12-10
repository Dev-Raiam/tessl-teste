import '../../../core/error/failures.dart';
import '../../../core/validation/validators.dart';
import 'entities/soy_offer.dart';

/// Regras de negócio de uma oferta de soja.
abstract final class OfferRules {
  static const maxImages = 8;

  /// Devolve a falha de validação da oferta, ou `null` quando ela é válida.
  static ValidationFailure? validate(SoyOffer offer) {
    final errors = <String, String>{
      if (offer.title.trim().isEmpty) 'title': 'Título é obrigatório.',
      if (offer.priceCents <= 0) 'price': 'O preço deve ser maior que zero.',
      if (offer.availableVolume < 0) 'volume': 'O volume não pode ser negativo.',
      if (!Validators.isHarvest(offer.harvest.trim())) 'harvest': 'Use o formato 2025/26.',
      for (final (field, value) in [
        ('moisture', offer.moisture),
        ('impurities', offer.impurities),
        ('damagedGrains', offer.damagedGrains),
        ('greenGrains', offer.greenGrains),
      ])
        if (value != null && !Validators.isPercent(value)) field: 'Informe um percentual entre 0 e 100.',
      if (offer.images.length > maxImages) 'images': 'Uma oferta pode ter no máximo $maxImages fotos.',
    };
    return errors.isEmpty ? null : ValidationFailure(errors.values.first, fieldErrors: errors);
  }
}
