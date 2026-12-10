import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../producer/domain/entities/producer.dart';
import '../../../producer/domain/repositories/producer_repository.dart';
import '../entities/soy_offer.dart';
import '../offer_rules.dart';
import '../repositories/offer_repository.dart';

/// Base dos casos de uso do produtor: resolve o perfil do usuário e verifica
/// que só produtores, e só o dono da oferta, a alteram.
abstract class _ProducerAction {
  const _ProducerAction(this.offers, this.producers);

  final OfferRepository offers;
  final ProducerRepository producers;

  Future<Result<Producer>> producerOf(User actor) async {
    if (!actor.isProducer) {
      return const Fail(PermissionFailure('Somente produtores podem gerenciar ofertas de soja.'));
    }
    final result = await producers.getByUser(actor.id);
    return switch (result) {
      Success(value: final producer?) => Success(producer),
      Success() => const Fail(PermissionFailure('Crie o perfil da sua propriedade antes de cadastrar ofertas.')),
      Fail(:final failure) => Fail(failure),
    };
  }

  /// Carrega a oferta e confirma que ela pertence ao produtor do [actor].
  Future<Result<SoyOffer>> ownedOffer(User actor, int offerId) async {
    final producer = await producerOf(actor);
    if (producer case Fail(:final failure)) return Fail(failure);
    final offer = await offers.getById(offerId);
    if (offer case Fail(:final failure)) return Fail(failure);
    final value = offer.valueOrNull!;
    if (value.producerId != producer.valueOrNull!.id) {
      return const Fail(PermissionFailure('Você só pode alterar as suas próprias ofertas.'));
    }
    return Success(value);
  }
}

class CreateOffer extends _ProducerAction {
  const CreateOffer(super.offers, super.producers);

  Future<Result<SoyOffer>> call(User actor, SoyOffer draft) async {
    final producer = await producerOf(actor);
    if (producer case Fail(:final failure)) return Fail(failure);
    if (OfferRules.validate(draft) case final failure?) return Fail(failure);
    final now = DateTime.now();
    return offers.create(draft.copyWith(producerId: producer.valueOrNull!.id, createdAt: now, updatedAt: now));
  }
}

class UpdateOffer extends _ProducerAction {
  const UpdateOffer(super.offers, super.producers);

  Future<Result<SoyOffer>> call(User actor, SoyOffer offer) async {
    final id = offer.id;
    if (id == null) return const Fail(NotFoundFailure('Oferta não encontrada.'));
    final existing = await ownedOffer(actor, id);
    if (existing case Fail(:final failure)) return Fail(failure);
    if (OfferRules.validate(offer) case final failure?) return Fail(failure);
    final current = existing.valueOrNull!;
    return offers.update(offer.copyWith(producerId: current.producerId, createdAt: current.createdAt, updatedAt: DateTime.now()));
  }
}

class DeleteOffer extends _ProducerAction {
  const DeleteOffer(super.offers, super.producers);

  Future<Result<void>> call(User actor, int offerId) async {
    final existing = await ownedOffer(actor, offerId);
    if (existing case Fail(:final failure)) return Fail(failure);
    return offers.delete(offerId);
  }
}

class SetOfferAvailability extends _ProducerAction {
  const SetOfferAvailability(super.offers, super.producers);

  Future<Result<void>> call(User actor, int offerId, bool isAvailable) async {
    final existing = await ownedOffer(actor, offerId);
    if (existing case Fail(:final failure)) return Fail(failure);
    return offers.setAvailability(offerId, isAvailable);
  }
}

class GetMyOffers extends _ProducerAction {
  const GetMyOffers(super.offers, super.producers);

  Future<Result<List<SoyOffer>>> call(User actor) async {
    final producer = await producerOf(actor);
    if (producer case Fail(:final failure)) return Fail(failure);
    return offers.getByProducer(producer.valueOrNull!.id!);
  }
}

class GetOwnOffer extends _ProducerAction {
  const GetOwnOffer(super.offers, super.producers);

  Future<Result<SoyOffer>> call(User actor, int offerId) => ownedOffer(actor, offerId);
}
