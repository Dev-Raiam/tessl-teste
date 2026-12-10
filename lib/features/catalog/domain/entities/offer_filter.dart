import '../../../offers/domain/entities/soy_offer.dart';

enum OfferSort {
  recent('Mais recentes'),
  priceAsc('Menor preço'),
  priceDesc('Maior preço'),
  volumeDesc('Maior volume');

  const OfferSort(this.label);

  final String label;
}

/// Critérios de busca do catálogo. Campos nulos não filtram.
class OfferFilter {
  const OfferFilter({
    this.query = '',
    this.state,
    this.city,
    this.minPriceCents,
    this.maxPriceCents,
    this.minVolume,
    this.grade,
    this.isGmo,
    this.onlyAvailable = true,
    this.producerId,
    this.sort = OfferSort.recent,
    this.limit,
  });

  /// Texto procurado no título, na descrição, na propriedade e no município.
  final String query;
  final String? state;
  final String? city;
  final int? minPriceCents;
  final int? maxPriceCents;
  final double? minVolume;
  final SoyGrade? grade;
  final bool? isGmo;
  final bool onlyAvailable;
  final int? producerId;
  final OfferSort sort;
  final int? limit;

  /// Quantos filtros, além da busca por texto e da ordenação, estão ativos.
  int get activeCount => [
        state,
        city,
        minPriceCents,
        maxPriceCents,
        minVolume,
        grade,
        isGmo,
        if (!onlyAvailable) false,
      ].whereType<Object>().length;

  OfferFilter copyWith({String? query, OfferSort? sort}) => OfferFilter(
        query: query ?? this.query,
        state: state,
        city: city,
        minPriceCents: minPriceCents,
        maxPriceCents: maxPriceCents,
        minVolume: minVolume,
        grade: grade,
        isGmo: isGmo,
        onlyAvailable: onlyAvailable,
        producerId: producerId,
        sort: sort ?? this.sort,
        limit: limit,
      );

  /// Mantém a busca por texto e a ordenação e remove os demais filtros.
  OfferFilter cleared() => OfferFilter(query: query, sort: sort);
}
