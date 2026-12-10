import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/password_hasher.dart';
import '../datasources/session_storage.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._dataSource, this._session, {PasswordHasher? hasher}) : _hasher = hasher ?? PasswordHasher();

  final AuthLocalDataSource _dataSource;
  final SessionStorage _session;
  final PasswordHasher _hasher;

  @override
  Future<Result<User>> register({required String name, required String email, required String password, required UserRole role}) =>
      guard(() async {
        if (await _dataSource.findByEmail(email) != null) {
          throw const AuthFailure('Já existe uma conta com este e-mail.');
        }
        final salt = _hasher.newSalt();
        final now = DateTime.now();
        final id = await _dataSource.insert(
          name: name,
          email: email,
          passwordHash: _hasher.hash(password, salt),
          passwordSalt: salt,
          role: role,
          createdAt: now,
        );
        await _session.write(id);
        return User(id: id, name: name, email: email, role: role, createdAt: now);
      });

  @override
  Future<Result<User>> login({required String email, required String password}) => guard(() async {
        final model = await _dataSource.findByEmail(email);
        if (model == null || !_hasher.verify(password, model.passwordSalt, model.passwordHash)) {
          throw const AuthFailure('E-mail ou senha incorretos.');
        }
        await _session.write(model.user.id);
        return model.user;
      });

  @override
  Future<Result<void>> logout() => guard(_session.clear);

  @override
  Future<Result<User?>> currentUser() => guard(() async {
        final id = await _session.read();
        if (id == null) return null;
        final model = await _dataSource.findById(id);
        if (model == null) await _session.clear();
        return model?.user;
      });
}
