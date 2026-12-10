import 'package:material_ui/material_ui.dart';

import '../../domain/entities/catalog_offer.dart';
import '../screens/offer_details_screen.dart';
import 'offer_card.dart';

/// Grade responsiva de cards que abre os detalhes da oferta.
class OfferGrid extends StatelessWidget {
  const OfferGrid({super.key, required this.items, this.padding = const EdgeInsets.all(16), this.onReturn});

  final List<CatalogOffer> items;
  final EdgeInsets padding;

  /// Chamado ao voltar dos detalhes, para recarregar a lista se preciso.
  final VoidCallback? onReturn;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
        final columns = (constraints.maxWidth / 360).floor().clamp(1, 4);
        final width = (constraints.maxWidth - padding.horizontal - (columns - 1) * 12) / columns;
        return SingleChildScrollView(
          padding: padding,
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final item in items) OfferCard(item: item, width: width, onTap: () => openOffer(context, item.id, onReturn)),
            ],
          ),
        );
      });
}

Future<void> openOffer(BuildContext context, int offerId, [VoidCallback? onReturn]) async {
  await Navigator.of(context).push(MaterialPageRoute(builder: (_) => OfferDetailsScreen(offerId: offerId)));
  onReturn?.call();
}
