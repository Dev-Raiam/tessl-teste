import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/producer.dart';
import '../../domain/repositories/producer_repository.dart';
import '../datasources/producer_local_datasource.dart';

class ProducerRepositoryImpl implements ProducerRepository {
  const ProducerRepositoryImpl(this._dataSource);

  final ProducerLocalDataSource _dataSource;

  @override
  Future<Result<Producer?>> getByUser(int userId) => guard(() => _dataSource.findByUser(userId));

  @override
  Future<Result<Producer>> getById(int id) => guard(() async {
        final producer = await _dataSource.findById(id);
        if (producer == null) throw const NotFoundFailure('Produtor não encontrado.');
        return producer;
      });

  @override
  Future<Result<Producer>> save(Producer producer) => guard(() async {
        if (producer.id == null) {
          final id = await _dataSource.insert(producer);
          return producer.copyWith(id: id);
        }
        await _dataSource.update(producer);
        return producer;
      });
}
