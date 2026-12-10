import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/validation/validators.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class RegisterUser {
  const RegisterUser(this._repository);

  final AuthRepository _repository;

  Future<Result<User>> call({required String name, required String email, required String password, required UserRole role}) {
    final errors = <String, String>{
      'name': ?Validators.required(name, 'Nome'),
      'email': ?Validators.email(email),
      'password': ?Validators.password(password),
    };
    if (errors.isNotEmpty) {
      return Future.value(Fail(ValidationFailure(errors.values.first, fieldErrors: errors)));
    }
    return _repository.register(name: name.trim(), email: email.trim().toLowerCase(), password: password, role: role);
  }
}

class LoginUser {
  const LoginUser(this._repository);

  final AuthRepository _repository;

  Future<Result<User>> call({required String email, required String password}) {
    if (email.trim().isEmpty || password.isEmpty) {
      return Future.value(const Fail(ValidationFailure('Informe e-mail e senha.')));
    }
    return _repository.login(email: email.trim().toLowerCase(), password: password);
  }
}

class LogoutUser {
  const LogoutUser(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call() => _repository.logout();
}

class GetCurrentUser {
  const GetCurrentUser(this._repository);

  final AuthRepository _repository;

  Future<Result<User?>> call() => _repository.currentUser();
}
