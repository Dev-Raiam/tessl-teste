import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/auth_usecases.dart';

enum SessionStatus { loading, signedOut, signedIn }

/// Sessão do usuário logado. A UI decide o que mostrar a partir de [status] e [user].
class SessionController extends ChangeNotifier {
  SessionController({required this.register, required this.login, required this.logout, required this.currentUser});

  final RegisterUser register;
  final LoginUser login;
  final LogoutUser logout;
  final GetCurrentUser currentUser;

  SessionStatus status = SessionStatus.loading;
  User? user;
  final busy = ValueNotifier(false);

  Future<void> restore() async {
    final result = await currentUser();
    _setUser(result.valueOrNull);
  }

  /// Faz login e devolve a falha, ou `null` quando deu certo.
  Future<Failure?> signIn(String email, String password) =>
      _run(() => login(email: email, password: password));

  Future<Failure?> signUp({required String name, required String email, required String password, required UserRole role}) =>
      _run(() => register(name: name, email: email, password: password, role: role));

  Future<void> signOut() async {
    await logout();
    _setUser(null);
  }

  Future<Failure?> _run(Future<Result<User>> Function() action) async {
    busy.value = true;
    final result = await action();
    busy.value = false;
    return result.fold((user) {
      _setUser(user);
      return null;
    }, (failure) => failure);
  }

  void _setUser(User? value) {
    user = value;
    status = value == null ? SessionStatus.signedOut : SessionStatus.signedIn;
    notifyListeners();
  }

  @override
  void dispose() {
    busy.dispose();
    super.dispose();
  }
}
