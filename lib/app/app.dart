import 'package:material_ui/material_ui.dart';

import '../core/widgets/soja_logo.dart';
import '../features/auth/domain/entities/user.dart';
import '../features/auth/ui/controllers/session_controller.dart';
import '../features/auth/ui/screens/login_screen.dart';
import '../features/favorites/ui/controllers/favorites_controller.dart';
import 'app_scope.dart';
import 'dependencies.dart';
import 'shells.dart';
import 'theme.dart';

class SojaVitrineApp extends StatefulWidget {
  const SojaVitrineApp({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<SojaVitrineApp> createState() => _SojaVitrineAppState();
}

class _SojaVitrineAppState extends State<SojaVitrineApp> {
  late final SessionController _session = widget.deps.createSession()..restore();

  @override
  void dispose() {
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppScope(
        deps: widget.deps,
        session: _session,
        child: MaterialApp(
          title: 'SojaVitrine',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          home: ListenableBuilder(
            listenable: _session,
            builder: (context, _) => switch (_session.status) {
              SessionStatus.loading => const _Splash(),
              SessionStatus.signedOut => const LoginScreen(),
              SessionStatus.signedIn => _SignedIn(key: ValueKey(_session.user!.id), user: _session.user!),
            },
          ),
        ),
      );
}

/// Cria os favoritos do usuário logado e abre a área do seu perfil.
class _SignedIn extends StatefulWidget {
  const _SignedIn({super.key, required this.user});

  final User user;

  @override
  State<_SignedIn> createState() => _SignedInState();
}

class _SignedInState extends State<_SignedIn> {
  FavoritesController? _favorites;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _favorites ??= AppScope.of(context).deps.createFavorites(widget.user)..load();
  }

  @override
  void dispose() {
    _favorites?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    return AppScope(
      deps: scope.deps,
      session: scope.session,
      favorites: _favorites,
      child: widget.user.isProducer ? ProducerGate(user: widget.user) : BuyerShell(user: widget.user),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) => const Scaffold(
        backgroundColor: AppColors.forest,
        body: Center(child: SojaLogo(size: 48, onDark: true, vertical: true)),
      );
}
