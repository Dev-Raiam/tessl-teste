import 'package:material_ui/material_ui.dart';

import '../../../../app/app_scope.dart';
import '../../../../core/widgets/states.dart';
import '../../domain/entities/offer_filter.dart';
import '../controllers/catalog_controller.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/offer_list.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  CatalogController? _controller;
  late final _search = TextEditingController(text: widget.initialQuery);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller ??= CatalogController(
      AppScope.of(context).deps.searchOffers,
      initial: OfferFilter(query: widget.initialQuery),
    )..load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _openFilters() async {
    final controller = _controller!;
    final locations = await AppScope.of(context).deps.getOfferLocations();
    if (!mounted) return;
    final filter = await showFilterSheet(context, controller.filter, locations.valueOrNull ?? const {});
    if (filter != null) controller.applyFilter(filter);
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller!;
    return Scaffold(
      appBar: AppBar(title: const Text('Catálogo de soja')),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _search,
                  onChanged: controller.setQuery,
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    hintText: 'Buscar por oferta, propriedade ou município',
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Badge(
                isLabelVisible: controller.filter.activeCount > 0,
                label: Text('${controller.filter.activeCount}'),
                child: IconButton.filledTonal(tooltip: 'Filtros', onPressed: _openFilters, icon: const Icon(Icons.tune)),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              Text('${controller.results.length} ofertas', style: Theme.of(context).textTheme.bodySmall),
              const Spacer(),
              DropdownButton<OfferSort>(
                value: controller.filter.sort,
                underline: const SizedBox(),
                items: [for (final s in OfferSort.values) DropdownMenuItem(value: s, child: Text(s.label))],
                onChanged: (s) => s == null ? null : controller.setSort(s),
              ),
            ]),
          ),
          if (controller.loading) const LinearProgressIndicator(minHeight: 2),
          Expanded(child: _results(controller)),
        ]),
      ),
    );
  }

  Widget _results(CatalogController controller) {
    if (controller.error case final error?) return MessageView.error(message: error, onRetry: controller.load);
    if (controller.results.isEmpty && !controller.loading) {
      return MessageView(
        icon: Icons.search_off,
        title: 'Nenhuma oferta encontrada',
        message: 'Tente outra busca ou ajuste os filtros.',
        actionLabel: controller.filter.activeCount > 0 ? 'Limpar filtros' : null,
        onAction: () => controller.applyFilter(controller.filter.cleared()),
      );
    }
    return RefreshIndicator(
      onRefresh: controller.load,
      child: OfferGrid(items: controller.results, onReturn: controller.load),
    );
  }
}
