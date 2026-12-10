import '../../../../core/database/schema.dart';
import '../../../producer/data/models/producer_model.dart';
import '../../domain/entities/offer_filter.dart';

/// Monta o SQL de busca do catálogo a partir de um [OfferFilter].
class CatalogQuery {
  CatalogQuery(this.sql, this.args);

  final String sql;
  final List<Object?> args;

  static const producerPrefix = 'p_';

  static String get _select =>
      'SELECT o.*, ${ProducerModel.selectColumns('p', producerPrefix)} '
      'FROM ${DatabaseSchema.offers} o JOIN ${DatabaseSchema.producers} p ON p.id = o.producer_id';

  factory CatalogQuery.fromFilter(OfferFilter filter) {
    final where = <String>[];
    final args = <Object?>[];
    final query = filter.query.trim().toLowerCase();
    if (query.isNotEmpty) {
      where.add('(LOWER(o.title) LIKE ? OR LOWER(o.description) LIKE ? OR LOWER(p.farm_name) LIKE ? OR LOWER(p.city) LIKE ?)');
      args.addAll(List.filled(4, '%$query%'));
    }
    void add(String clause, Object? value) {
      if (value == null) return;
      where.add(clause);
      args.add(value);
    }

    add('p.state = ?', filter.state);
    add('p.city = ?', filter.city);
    add('o.price_cents >= ?', filter.minPriceCents);
    add('o.price_cents <= ?', filter.maxPriceCents);
    add('o.available_volume >= ?', filter.minVolume);
    add('o.grade = ?', filter.grade?.name);
    add('o.is_gmo = ?', filter.isGmo == null ? null : (filter.isGmo! ? 1 : 0));
    add('o.producer_id = ?', filter.producerId);
    if (filter.onlyAvailable) where.add('o.is_available = 1');

    final order = switch (filter.sort) {
      OfferSort.recent => 'o.updated_at DESC',
      OfferSort.priceAsc => 'o.price_cents ASC',
      OfferSort.priceDesc => 'o.price_cents DESC',
      OfferSort.volumeDesc => 'o.available_volume DESC',
    };
    final buffer = StringBuffer(_select);
    if (where.isNotEmpty) buffer.write(' WHERE ${where.join(' AND ')}');
    buffer.write(' ORDER BY o.is_available DESC, $order, o.id DESC');
    if (filter.limit != null) {
      buffer.write(' LIMIT ?');
      args.add(filter.limit);
    }
    return CatalogQuery(buffer.toString(), args);
  }

  factory CatalogQuery.byIds(List<int> ids) =>
      CatalogQuery('$_select WHERE o.id IN (${List.filled(ids.length, '?').join(',')})', ids);
}
