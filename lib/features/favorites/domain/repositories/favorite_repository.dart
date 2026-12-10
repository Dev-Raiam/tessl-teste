import '../../../../core/error/result.dart';
import '../entities/favorite.dart';

abstract interface class FavoriteRepository {
  Future<Result<void>> add(int userId, int offerId);

  Future<Result<void>> remove(int userId, int offerId);

  /// Favoritos do usuário, do mais recente ao mais antigo.
  Future<Result<List<Favorite>>> listByUser(int userId);
}
