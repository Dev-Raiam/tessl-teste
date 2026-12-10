import 'package:material_ui/material_ui.dart';

import '../core/widgets/load_controller.dart';
import '../features/auth/domain/entities/user.dart';
import '../features/auth/ui/screens/account_screen.dart';
import '../features/catalog/ui/screens/catalog_screen.dart';
import '../features/catalog/ui/screens/home_screen.dart';
import '../features/favorites/ui/screens/favorites_screen.dart';
import '../features/offers/ui/screens/my_offers_screen.dart';
import '../features/producer/domain/entities/producer.dart';
import '../features/producer/ui/screens/producer_profile_form_screen.dart';
import 'app_scope.dart';

/// Navegação por abas compartilhada pelos dois perfis.
class _TabShell extends StatefulWidget {
  const _TabShell({required this.tabs});

  final List<(NavigationDestination, Widget Function())> tabs;

  @override
  State<_TabShell> createState() => _TabShellState();
}

class _TabShellState extends State<_TabShell> {
  var _index = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: KeyedSubtree(key: ValueKey(_index), child: widget.tabs[_index].$2()),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [for (final tab in widget.tabs) tab.$1],
        ),
      );
}

class BuyerShell extends StatelessWidget {
  const BuyerShell({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) => _TabShell(tabs: [
        (const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Início'), () => const HomeScreen()),
        (const NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront), label: 'Catálogo'), () => const CatalogScreen()),
        (const NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'Favoritos'), () => const FavoritesScreen()),
        (const NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Conta'), () => const AccountScreen()),
      ]);
}

/// Exige o perfil da propriedade antes de abrir a área do produtor.
class ProducerGate extends StatefulWidget {
  const ProducerGate({super.key, required this.user});

  final User user;

  @override
  State<ProducerGate> createState() => _ProducerGateState();
}

class _ProducerGateState extends State<ProducerGate> {
  LoadController<Producer?>? _producer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final deps = AppScope.of(context).deps;
    _producer ??= LoadController(() => deps.getProducerForUser(widget.user))..load();
  }

  @override
  void dispose() {
    _producer?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _producer!,
        builder: (context, _) {
          final controller = _producer!;
          if (controller.loading && controller.data == null) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (controller.error != null) {
            return Scaffold(body: LoadBuilder<Producer?>(controller: controller, builder: (_, _) => const SizedBox()));
          }
          if (controller.data == null) {
            return ProducerProfileFormScreen(user: widget.user, onSaved: (_) => controller.load());
          }
          return _TabShell(tabs: [
            (const NavigationDestination(icon: Icon(Icons.inventory_2_outlined), selectedIcon: Icon(Icons.inventory_2), label: 'Minhas ofertas'), () => const MyOffersScreen()),
            (const NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront), label: 'Catálogo'), () => const CatalogScreen()),
            (const NavigationDestination(icon: Icon(Icons.agriculture_outlined), selectedIcon: Icon(Icons.agriculture), label: 'Propriedade'),
                () => ProducerProfileFormScreen(user: widget.user, initial: controller.data, onSaved: (_) => controller.load())),
            (const NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Conta'), () => const AccountScreen()),
          ]);
        },
      );
}
