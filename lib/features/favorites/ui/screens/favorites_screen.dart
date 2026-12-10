import 'package:material_ui/material_ui.dart';

import '../../../../app/app_scope.dart';
import '../../../../core/widgets/load_controller.dart';
import '../../../../core/widgets/states.dart';
import '../../../catalog/domain/entities/catalog_offer.dart';
import '../../../catalog/ui/widgets/offer_list.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  LoadController<List<CatalogOffer>>? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = AppScope.of(context);
    _controller ??= LoadController(() => scope.deps.getFavoriteOffers(scope.session.user!))..load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final favorites = AppScope.of(context).favorites!;
    return Scaffold(
      appBar: AppBar(title: const Text('Favoritos')),
      body: LoadBuilder<List<CatalogOffer>>(
        controller: _controller!,
        builder: (context, items) => ValueListenableBuilder(
          valueListenable: favorites,
          builder: (context, ids, _) {
            final visible = items.where((i) => ids.contains(i.id)).toList();
            if (visible.isEmpty) {
              return const MessageView(
                icon: Icons.favorite_border,
                title: 'Nenhum favorito ainda',
                message: 'Toque no coração de uma oferta para guardá-la aqui.',
              );
            }
            return OfferGrid(items: visible, onReturn: _controller!.load);
          },
        ),
      ),
    );
  }
}
