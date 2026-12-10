import 'package:sqflite/sqflite.dart';

import '../../../../core/database/schema.dart';
import '../../domain/entities/product_image.dart';
import '../../domain/entities/soy_offer.dart';
import '../models/offer_model.dart';

/// Acesso SQL às tabelas de ofertas e imagens. Também é usado pelo catálogo
/// e pelos favoritos para carregar as imagens das ofertas que listam.
class OfferLocalDataSource {
  const OfferLocalDataSource(this._db);

  final Database _db;

  Future<int> insert(SoyOffer offer) => _db.insert(DatabaseSchema.offers, OfferModel.toMap(offer));

  Future<void> update(SoyOffer offer) =>
      _db.update(DatabaseSchema.offers, OfferModel.toMap(offer), where: 'id = ?', whereArgs: [offer.id]);

  Future<void> delete(int id) => _db.delete(DatabaseSchema.offers, where: 'id = ?', whereArgs: [id]);

  Future<void> setAvailability(int id, bool isAvailable) => _db.update(
        DatabaseSchema.offers,
        {'is_available': isAvailable ? 1 : 0, 'updated_at': DateTime.now().millisecondsSinceEpoch},
        where: 'id = ?',
        whereArgs: [id],
      );

  Future<SoyOffer?> findById(int id) async {
    final rows = await _db.query(DatabaseSchema.offers, where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    final images = await imagesFor([id]);
    return OfferModel.fromMap(rows.first, images: images[id] ?? const []);
  }

  Future<List<SoyOffer>> findByProducer(int producerId) async {
    final rows = await _db.query(
      DatabaseSchema.offers,
      where: 'producer_id = ?',
      whereArgs: [producerId],
      orderBy: 'updated_at DESC',
    );
    final images = await imagesFor(rows.map((r) => r['id']! as int).toList());
    return [for (final r in rows) OfferModel.fromMap(r, images: images[r['id']] ?? const [])];
  }

  /// Imagens das ofertas, agrupadas por id da oferta e ordenadas por posição.
  Future<Map<int, List<ProductImage>>> imagesFor(List<int> offerIds) async {
    if (offerIds.isEmpty) return const {};
    final rows = await _db.query(
      DatabaseSchema.images,
      where: 'offer_id IN (${List.filled(offerIds.length, '?').join(',')})',
      whereArgs: offerIds,
      orderBy: 'position ASC, id ASC',
    );
    final result = <int, List<ProductImage>>{};
    for (final row in rows) {
      final image = OfferModel.imageFromMap(row);
      result.putIfAbsent(image.offerId!, () => []).add(image);
    }
    return result;
  }

  Future<int> insertImage(int offerId, String filePath, int position) =>
      _db.insert(DatabaseSchema.images, {'offer_id': offerId, 'file_path': filePath, 'position': position});

  Future<void> updateImagePosition(int imageId, int position) =>
      _db.update(DatabaseSchema.images, {'position': position}, where: 'id = ?', whereArgs: [imageId]);

  Future<void> deleteImage(int imageId) => _db.delete(DatabaseSchema.images, where: 'id = ?', whereArgs: [imageId]);
}
