import '../../../../core/error/failures.dart';
import '../../../../core/widgets/load_controller.dart';
import '../../../auth/domain/entities/user.dart';
import '../../domain/entities/soy_offer.dart';
import '../../domain/usecases/offer_usecases.dart';

/// Lista de ofertas do produtor logado e as ações sobre elas.
class MyOffersController extends LoadController<List<SoyOffer>> {
  MyOffersController({required this.user, required GetMyOffers getMyOffers, required this.delete, required this.setAvailability})
      : super(() => getMyOffers(user));

  final User user;
  final DeleteOffer delete;
  final SetOfferAvailability setAvailability;

  Future<Failure?> remove(SoyOffer offer) async {
    final result = await delete(user, offer.id!);
    await load();
    return result.failureOrNull;
  }

  Future<Failure?> toggleAvailability(SoyOffer offer) async {
    final result = await setAvailability(user, offer.id!, !offer.isAvailable);
    await load();
    return result.failureOrNull;
  }
}
