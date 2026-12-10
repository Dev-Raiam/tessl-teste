import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/utils/brazil_states.dart';
import '../../../../core/validation/validators.dart';
import '../../../auth/domain/entities/user.dart';
import '../entities/producer.dart';
import '../repositories/producer_repository.dart';

class GetProducerForUser {
  const GetProducerForUser(this._repository);

  final ProducerRepository _repository;

  Future<Result<Producer?>> call(User user) =>
      user.isProducer ? _repository.getByUser(user.id) : Future.value(const Success(null));
}

class GetProducer {
  const GetProducer(this._repository);

  final ProducerRepository _repository;

  Future<Result<Producer>> call(int id) => _repository.getById(id);
}

/// Cria ou atualiza o perfil da propriedade. Só produtores têm perfil, e cada
/// um só edita o seu.
class SaveProducerProfile {
  const SaveProducerProfile(this._repository);

  final ProducerRepository _repository;

  Future<Result<Producer>> call(User actor, Producer profile) async {
    if (!actor.isProducer) {
      return const Fail(PermissionFailure('Somente produtores podem ter perfil de propriedade.'));
    }
    if (profile.userId != actor.id) {
      return const Fail(PermissionFailure('Você só pode editar o perfil da sua propriedade.'));
    }
    final errors = <String, String>{
      'farmName': ?Validators.required(profile.farmName, 'Nome da propriedade'),
      if (!brazilStates.contains(profile.state)) 'state': 'Selecione o estado.',
      'city': ?Validators.required(profile.city, 'Município'),
      'email': ?Validators.optionalEmail(profile.email),
      if ((profile.areaHectares ?? 0) < 0) 'areaHectares': 'A área não pode ser negativa.',
    };
    if (errors.isNotEmpty) return Fail(ValidationFailure(errors.values.first, fieldErrors: errors));

    final existing = await _repository.getByUser(actor.id);
    if (existing case Fail(:final failure)) return Fail(failure);
    final current = existing.valueOrNull;
    final toSave = current == null ? profile.copyWith() : profile.copyWith(id: current.id, createdAt: current.createdAt);
    return _repository.save(toSave);
  }
}
