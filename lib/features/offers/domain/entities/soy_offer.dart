import 'product_image.dart';

/// Unidade de comercialização e de volume.
enum SaleUnit {
  sack60kg('Saca de 60 kg', 'saca'),
  ton('Tonelada', 't'),
  kg('Quilograma', 'kg');

  const SaleUnit(this.label, this.short);

  final String label;
  final String short;
}

/// Classificação da soja.
enum SoyGrade {
  type1('Tipo 1'),
  type2('Tipo 2'),
  outOfStandard('Fora de padrão');

  const SoyGrade(this.label);

  final String label;
}

/// Uma oferta de soja publicada por um produtor.
class SoyOffer {
  const SoyOffer({
    this.id,
    this.producerId,
    required this.title,
    this.description = '',
    required this.priceCents,
    this.unit = SaleUnit.sack60kg,
    required this.availableVolume,
    this.volumeUnit = SaleUnit.sack60kg,
    this.harvest = '',
    this.moisture,
    this.impurities,
    this.damagedGrains,
    this.greenGrains,
    this.grade = SoyGrade.type1,
    this.isGmo = true,
    this.certifications = '',
    this.productionInfo = '',
    this.isAvailable = true,
    this.images = const [],
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final int? producerId;
  final String title;
  final String description;

  /// Preço por [unit], em centavos de real.
  final int priceCents;
  final SaleUnit unit;
  final double availableVolume;
  final SaleUnit volumeUnit;

  /// Safra no formato `2025/26`.
  final String harvest;

  /// Percentuais de qualidade (0 a 100), opcionais.
  final double? moisture;
  final double? impurities;
  final double? damagedGrains;
  final double? greenGrains;
  final SoyGrade grade;

  /// `true` para soja transgênica, `false` para convencional.
  final bool isGmo;
  final String certifications;
  final String productionInfo;
  final bool isAvailable;
  final List<ProductImage> images;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String? get coverImage => images.isEmpty ? null : images.first.filePath;

  SoyOffer copyWith({
    int? id,
    int? producerId,
    bool? isAvailable,
    List<ProductImage>? images,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      SoyOffer(
        id: id ?? this.id,
        producerId: producerId ?? this.producerId,
        title: title,
        description: description,
        priceCents: priceCents,
        unit: unit,
        availableVolume: availableVolume,
        volumeUnit: volumeUnit,
        harvest: harvest,
        moisture: moisture,
        impurities: impurities,
        damagedGrains: damagedGrains,
        greenGrains: greenGrains,
        grade: grade,
        isGmo: isGmo,
        certifications: certifications,
        productionInfo: productionInfo,
        isAvailable: isAvailable ?? this.isAvailable,
        images: images ?? this.images,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
