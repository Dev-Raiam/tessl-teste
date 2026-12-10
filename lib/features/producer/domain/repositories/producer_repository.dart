import '../../../../core/error/result.dart';
import '../entities/producer.dart';

abstract interface class ProducerRepository {
  /// O perfil do produtor ligado ao usuário, ou `null` se ainda não foi criado.
  Future<Result<Producer?>> getByUser(int userId);

  Future<Result<Producer>> getById(int id);

  /// Cria o perfil quando [Producer.id] é nulo, senão atualiza.
  Future<Result<Producer>> save(Producer producer);
}
