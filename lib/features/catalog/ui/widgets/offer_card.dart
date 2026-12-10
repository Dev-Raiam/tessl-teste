import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/info_widgets.dart';
import '../../../../core/widgets/offer_image.dart';
import '../../domain/entities/catalog_offer.dart';
import 'favorite_button.dart';

/// Card de oferta do catálogo: foto em destaque, preço, volume e origem.
class OfferCard extends StatelessWidget {
  const OfferCard({super.key, required this.item, required this.onTap, this.width});

  final CatalogOffer item;
  final VoidCallback onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final offer = item.offer;
    return SizedBox(
      width: width,
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 10,
                child: Stack(fit: StackFit.expand, children: [
                  Opacity(opacity: offer.isAvailable ? 1 : 0.55, child: OfferImage(path: offer.coverImage)),
                  Positioned(left: 10, top: 10, child: offer.isAvailable ? Tag(offer.grade.label, color: Colors.white) : const UnavailableTag()),
                  Positioned(right: 4, top: 4, child: FavoriteButton(offerId: item.id, compact: true)),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(offer.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text.rich(TextSpan(children: [
                      TextSpan(
                        text: formatCents(offer.priceCents),
                        style: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: ' / ${offer.unit.short}', style: theme.textTheme.bodySmall),
                    ])),
                    const SizedBox(height: 6),
                    _Line(icon: Icons.inventory_2_outlined, text: '${formatNumber(offer.availableVolume)} ${offer.volumeUnit.short} disponíveis'),
                    _Line(icon: Icons.place_outlined, text: '${item.producer.farmName} · ${item.producer.location}'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 4),
        Expanded(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: color))),
      ]),
    );
  }
}
