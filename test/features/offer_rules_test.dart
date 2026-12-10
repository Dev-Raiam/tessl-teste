import 'package:flutter_test/flutter_test.dart';
import 'package:sojavitrine/features/offers/domain/entities/product_image.dart';
import 'package:sojavitrine/features/offers/domain/entities/soy_offer.dart';
import 'package:sojavitrine/features/offers/domain/offer_rules.dart';

void main() {
  const valid = SoyOffer(title: 'Soja', priceCents: 13000, availableVolume: 100);

  test('a complete offer is valid', () {
    expect(OfferRules.validate(valid), isNull);
  });

  test('requires a title, a positive price and a non-negative volume', () {
    const offer = SoyOffer(title: ' ', priceCents: 0, availableVolume: -1);
    final failure = OfferRules.validate(offer)!;
    expect(failure.fieldErrors.keys, containsAll(['title', 'price', 'volume']));
  });

  test('quality percentages must be between 0 and 100', () {
    const offer = SoyOffer(title: 'Soja', priceCents: 1, availableVolume: 0, moisture: 101, impurities: -1, greenGrains: 0);
    expect(OfferRules.validate(offer)!.fieldErrors.keys, unorderedEquals(['moisture', 'impurities']));
  });

  test('harvest must look like 2025/26', () {
    expect(OfferRules.validate(valid.copyWithHarvest('2025')), isNotNull);
    expect(OfferRules.validate(valid.copyWithHarvest('2025/26')), isNull);
  });

  test('accepts at most 8 images', () {
    final images = [for (var i = 0; i < 9; i++) ProductImage(filePath: '$i.jpg')];
    expect(OfferRules.validate(valid.copyWith(images: images))!.fieldErrors, contains('images'));
    expect(OfferRules.validate(valid.copyWith(images: images.take(8).toList())), isNull);
  });
}

extension on SoyOffer {
  SoyOffer copyWithHarvest(String harvest) =>
      SoyOffer(title: title, priceCents: priceCents, availableVolume: availableVolume, harvest: harvest);
}
