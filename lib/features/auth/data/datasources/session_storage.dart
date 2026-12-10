import 'package:shared_preferences/shared_preferences.dart';

/// Guarda o id do usuário logado entre aberturas do app.
abstract interface class SessionStorage {
  Future<int?> read();
  Future<void> write(int userId);
  Future<void> clear();
}

class SharedPreferencesSessionStorage implements SessionStorage {
  static const _key = 'session_user_id';

  @override
  Future<int?> read() async => (await SharedPreferences.getInstance()).getInt(_key);

  @override
  Future<void> write(int userId) async => (await SharedPreferences.getInstance()).setInt(_key, userId);

  @override
  Future<void> clear() async => (await SharedPreferences.getInstance()).remove(_key);
}

class InMemorySessionStorage implements SessionStorage {
  int? _userId;

  @override
  Future<int?> read() async => _userId;

  @override
  Future<void> write(int userId) async => _userId = userId;

  @override
  Future<void> clear() async => _userId = null;
}
