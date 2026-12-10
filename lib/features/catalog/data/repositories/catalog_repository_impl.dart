import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/catalog_offer.dart';
import '../../domain/entities/offer_filter.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../datasources/catalog_local_datasource.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  const CatalogRepositoryImpl(this._dataSource);

  final CatalogLocalDataSource _dataSource;

  @override
  Future<Result<List<CatalogOffer>>> search(OfferFilter filter) =>
      guard(() => _dataSource.search(filter), message: 'Não foi possível carregar o catálogo.');

  @override
  Future<Result<CatalogOffer>> getById(int offerId) => guard(() async {
        final found = await _dataSource.byIds([offerId]);
        if (found.isEmpty) throw const NotFoundFailure('Esta oferta não está mais no catálogo.');
        return found.first;
      });

  @override
  Future<Result<List<CatalogOffer>>> getByIds(List<int> offerIds) => guard(() => _dataSource.byIds(offerIds));

  @override
  Future<Result<Map<String, List<String>>>> locations() => guard(_dataSource.locations);
}
