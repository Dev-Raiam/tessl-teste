import '../../domain/entities/product_image.dart';
import '../../domain/entities/soy_offer.dart';

abstract final class OfferModel {
  static SoyOffer fromMap(Map<String, Object?> map, {List<ProductImage> images = const []}) => SoyOffer(
        id: map['id']! as int,
        producerId: map['producer_id']! as int,
        title: map['title']! as String,
        description: map['description'] as String? ?? '',
        priceCents: map['price_cents']! as int,
        unit: SaleUnit.values.byName(map['unit']! as String),
        availableVolume: (map['available_volume']! as num).toDouble(),
        volumeUnit: SaleUnit.values.byName(map['volume_unit']! as String),
        harvest: map['harvest'] as String? ?? '',
        moisture: (map['moisture'] as num?)?.toDouble(),
        impurities: (map['impurities'] as num?)?.toDouble(),
        damagedGrains: (map['damaged_grains'] as num?)?.toDouble(),
        greenGrains: (map['green_grains'] as num?)?.toDouble(),
        grade: SoyGrade.values.byName(map['grade']! as String),
        isGmo: map['is_gmo'] == 1,
        certifications: map['certifications'] as String? ?? '',
        productionInfo: map['production_info'] as String? ?? '',
        isAvailable: map['is_available'] == 1,
        images: images,
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']! as int),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at']! as int),
      );

  static Map<String, Object?> toMap(SoyOffer o) => {
        if (o.id != null) 'id': o.id,
        'producer_id': o.producerId,
        'title': o.title.trim(),
        'description': o.description.trim(),
        'price_cents': o.priceCents,
        'unit': o.unit.name,
        'available_volume': o.availableVolume,
        'volume_unit': o.volumeUnit.name,
        'harvest': o.harvest.trim(),
        'moisture': o.moisture,
        'impurities': o.impurities,
        'damaged_grains': o.damagedGrains,
        'green_grains': o.greenGrains,
        'grade': o.grade.name,
        'is_gmo': o.isGmo ? 1 : 0,
        'certifications': o.certifications.trim(),
        'production_info': o.productionInfo.trim(),
        'is_available': o.isAvailable ? 1 : 0,
        'created_at': (o.createdAt ?? DateTime.now()).millisecondsSinceEpoch,
        'updated_at': (o.updatedAt ?? DateTime.now()).millisecondsSinceEpoch,
      };

  static ProductImage imageFromMap(Map<String, Object?> map) => ProductImage(
        id: map['id']! as int,
        offerId: map['offer_id']! as int,
        filePath: map['file_path']! as String,
        position: map['position']! as int,
      );
}
