import 'package:material_ui/material_ui.dart';

import '../features/auth/ui/controllers/session_controller.dart';
import '../features/favorites/ui/controllers/favorites_controller.dart';
import 'dependencies.dart';

/// Dá às telas acesso às dependências, à sessão e aos favoritos do usuário logado.
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.deps, required this.session, this.favorites, required super.child});

  final AppDependencies deps;
  final SessionController session;
  final FavoritesController? favorites;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope não encontrado.');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      deps != oldWidget.deps || session != oldWidget.session || favorites != oldWidget.favorites;
}
