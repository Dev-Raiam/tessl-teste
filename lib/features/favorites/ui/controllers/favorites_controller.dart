import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failures.dart';
import '../../../auth/domain/entities/user.dart';
import '../../domain/usecases/favorite_usecases.dart';

/// Ids das ofertas favoritas do comprador logado, compartilhados entre o
/// catálogo, os detalhes e a aba de favoritos.
class FavoritesController extends ValueNotifier<Set<int>> {
  FavoritesController({required this.user, required this.getIds, required this.toggleFavorite}) : super(const {});

  final User user;
  final GetFavoriteIds getIds;
  final ToggleFavorite toggleFavorite;

  bool get enabled => user.isBuyer;

  Future<void> load() async {
    final result = await getIds(user);
    if (result.valueOrNull case final ids?) value = ids;
  }

  bool isFavorite(int offerId) => value.contains(offerId);

  /// Inverte o favorito e devolve a falha, ou `null` quando deu certo.
  Future<Failure?> toggle(int offerId) async {
    final favorite = !isFavorite(offerId);
    final result = await toggleFavorite(user, offerId, favorite: favorite);
    return result.fold((_) {
      value = favorite ? {...value, offerId} : ({...value}..remove(offerId));
      return null;
    }, (failure) => failure);
  }
}
