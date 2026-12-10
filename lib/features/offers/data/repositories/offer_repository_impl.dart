import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/storage/image_storage.dart';
import '../../domain/entities/product_image.dart';
import '../../domain/entities/soy_offer.dart';
import '../../domain/repositories/offer_repository.dart';
import '../datasources/offer_local_datasource.dart';

class OfferRepositoryImpl implements OfferRepository {
  const OfferRepositoryImpl(this._dataSource, this._images);

  final OfferLocalDataSource _dataSource;
  final ImageStorage _images;

  @override
  Future<Result<SoyOffer>> create(SoyOffer offer) => guard(() async {
        final id = await _dataSource.insert(offer);
        await _syncImages(id, const [], offer.images);
        return (await _dataSource.findById(id))!;
      }, message: 'Não foi possível salvar a oferta.');

  @override
  Future<Result<SoyOffer>> update(SoyOffer offer) => guard(() async {
        final id = offer.id!;
        final current = await _dataSource.findById(id);
        if (current == null) throw const NotFoundFailure('Oferta não encontrada.');
        await _dataSource.update(offer);
        await _syncImages(id, current.images, offer.images);
        return (await _dataSource.findById(id))!;
      }, message: 'Não foi possível atualizar a oferta.');

  /// Apaga as imagens que saíram da lista, copia as novas e grava a ordem.
  Future<void> _syncImages(int offerId, List<ProductImage> current, List<ProductImage> wanted) async {
    final keptIds = {for (final image in wanted) if (image.isStored) image.id};
    for (final image in current.where((i) => !keptIds.contains(i.id))) {
      await _dataSource.deleteImage(image.id!);
      await _images.delete(image.filePath);
    }
    for (final (position, image) in wanted.indexed) {
      if (image.isStored) {
        await _dataSource.updateImagePosition(image.id!, position);
      } else {
        final path = image.filePath.startsWith(assetImagePrefix) ? image.filePath : await _images.save(image.filePath, offerId);
        await _dataSource.insertImage(offerId, path, position);
      }
    }
  }

  @override
  Future<Result<void>> delete(int offerId) => guard(() async {
        await _dataSource.delete(offerId);
        await _images.deleteAllFor(offerId);
      }, message: 'Não foi possível excluir a oferta.');

  @override
  Future<Result<void>> setAvailability(int offerId, bool isAvailable) =>
      guard(() => _dataSource.setAvailability(offerId, isAvailable));

  @override
  Future<Result<SoyOffer>> getById(int offerId) => guard(() async {
        final offer = await _dataSource.findById(offerId);
        if (offer == null) throw const NotFoundFailure('Oferta não encontrada.');
        return offer;
      });

  @override
  Future<Result<List<SoyOffer>>> getByProducer(int producerId) => guard(() => _dataSource.findByProducer(producerId));
}
