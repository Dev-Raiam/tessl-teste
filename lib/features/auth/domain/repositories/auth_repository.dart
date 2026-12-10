import '../../../../core/error/result.dart';
import '../entities/user.dart';

abstract interface class AuthRepository {
  Future<Result<User>> register({required String name, required String email, required String password, required UserRole role});

  Future<Result<User>> login({required String email, required String password});

  Future<Result<void>> logout();

  /// O usuário da sessão salva no aparelho, ou `null` quando não há sessão.
  Future<Result<User?>> currentUser();
}
