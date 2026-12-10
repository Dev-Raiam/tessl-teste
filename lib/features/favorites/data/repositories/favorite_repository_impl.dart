import '../../../../core/error/result.dart';
import '../../domain/entities/favorite.dart';
import '../../domain/repositories/favorite_repository.dart';
import '../datasources/favorite_local_datasource.dart';

class FavoriteRepositoryImpl implements FavoriteRepository {
  const FavoriteRepositoryImpl(this._dataSource);

  final FavoriteLocalDataSource _dataSource;

  @override
  Future<Result<void>> add(int userId, int offerId) =>
      guard(() => _dataSource.insert(userId, offerId), message: 'Não foi possível salvar o favorito.');

  @override
  Future<Result<void>> remove(int userId, int offerId) =>
      guard(() => _dataSource.delete(userId, offerId), message: 'Não foi possível remover o favorito.');

  @override
  Future<Result<List<Favorite>>> listByUser(int userId) => guard(() => _dataSource.byUser(userId));
}
