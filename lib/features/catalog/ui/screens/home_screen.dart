import 'package:material_ui/material_ui.dart';

import '../../../../app/app_scope.dart';
import '../../../../app/theme.dart';
import '../../../../core/error/result.dart';
import '../../../../core/widgets/load_controller.dart';
import '../../../../core/widgets/soja_logo.dart';
import '../../domain/entities/catalog_offer.dart';
import '../../domain/entities/offer_filter.dart';
import '../widgets/offer_card.dart';
import '../widgets/offer_list.dart';
import 'catalog_screen.dart';

typedef _HomeData = ({List<CatalogOffer> recent, List<CatalogOffer> bestPrice});

/// Página inicial do comprador: busca rápida, ofertas recentes e melhores preços.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  LoadController<_HomeData>? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final search = AppScope.of(context).deps.searchOffers;
    _controller ??= LoadController<_HomeData>(() async {
      final recent = await search(const OfferFilter(limit: 8));
      final cheap = await search(const OfferFilter(sort: OfferSort.priceAsc, limit: 8));
      if (recent.failureOrNull ?? cheap.failureOrNull case final failure?) return Fail(failure);
      return Success((recent: recent.valueOrNull!, bestPrice: cheap.valueOrNull!));
    })
      ..load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _openCatalog(String query) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => CatalogScreen(initialQuery: query)));

  @override
  Widget build(BuildContext context) {
    final user = AppScope.of(context).session.user!;
    final theme = Theme.of(context);
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _controller!.load,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              color: AppColors.forest,
              padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 16, 20, 24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const SojaLogo(size: 30, onDark: true),
                const SizedBox(height: 20),
                Text('Olá, ${user.name.split(' ').first}', style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white)),
                const SizedBox(height: 4),
                Text('Encontre ofertas de soja direto de quem produz.',
                    style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.mist)),
                const SizedBox(height: 16),
                TextField(
                  textInputAction: TextInputAction.search,
                  onSubmitted: _openCatalog,
                  decoration: const InputDecoration(hintText: 'Buscar ofertas de soja', prefixIcon: Icon(Icons.search)),
                ),
              ]),
            ),
            LoadBuilder<_HomeData>(
              controller: _controller!,
              builder: (context, data) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _Section(title: 'Ofertas recentes', items: data.recent, onReturn: _controller!.load, onSeeAll: () => _openCatalog('')),
                _Section(title: 'Melhores preços', items: data.bestPrice, onReturn: _controller!.load, onSeeAll: () => _openCatalog('')),
                const SizedBox(height: 24),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.items, required this.onSeeAll, required this.onReturn});

  final String title;
  final List<CatalogOffer> items;
  final VoidCallback onSeeAll;
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 8, 8),
        child: Row(children: [
          Expanded(child: Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
          TextButton(onPressed: onSeeAll, child: const Text('Ver todas')),
        ]),
      ),
      if (items.isEmpty)
        const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: Text('Ainda não há ofertas disponíveis.'))
      else
        SizedBox(
          height: 330,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) => Align(
              alignment: Alignment.topCenter,
              child: OfferCard(item: items[i], width: 260, onTap: () => openOffer(context, items[i].id, onReturn)),
            ),
          ),
        ),
    ]);
  }
}
