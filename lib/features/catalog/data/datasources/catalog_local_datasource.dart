import 'package:sqflite/sqflite.dart';

import '../../../../core/database/schema.dart';
import '../../../offers/data/datasources/offer_local_datasource.dart';
import '../../../offers/data/models/offer_model.dart';
import '../../../producer/data/models/producer_model.dart';
import '../../domain/entities/catalog_offer.dart';
import '../../domain/entities/offer_filter.dart';
import 'catalog_query.dart';

class CatalogLocalDataSource {
  const CatalogLocalDataSource(this._db, this._offers);

  final Database _db;
  final OfferLocalDataSource _offers;

  Future<List<CatalogOffer>> search(OfferFilter filter) => _run(CatalogQuery.fromFilter(filter));

  Future<List<CatalogOffer>> byIds(List<int> ids) async {
    if (ids.isEmpty) return const [];
    final found = {for (final o in await _run(CatalogQuery.byIds(ids))) o.id: o};
    return [for (final id in ids) ?found[id]];
  }

  Future<List<CatalogOffer>> _run(CatalogQuery query) async {
    final rows = await _db.rawQuery(query.sql, query.args);
    final images = await _offers.imagesFor(rows.map((r) => r['id']! as int).toList());
    return [
      for (final row in rows)
        CatalogOffer(
          offer: OfferModel.fromMap(row, images: images[row['id']] ?? const []),
          producer: ProducerModel.fromMap(row, prefix: CatalogQuery.producerPrefix),
        ),
    ];
  }

  Future<Map<String, List<String>>> locations() async {
    final rows = await _db.rawQuery(
      'SELECT DISTINCT p.state, p.city FROM ${DatabaseSchema.producers} p '
      'JOIN ${DatabaseSchema.offers} o ON o.producer_id = p.id ORDER BY p.state, p.city',
    );
    final result = <String, List<String>>{};
    for (final row in rows) {
      result.putIfAbsent(row['state']! as String, () => []).add(row['city']! as String);
    }
    return result;
  }
}
