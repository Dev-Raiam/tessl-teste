import 'package:material_ui/material_ui.dart';

import '../../../../app/app_scope.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/info_widgets.dart';
import '../../../../core/widgets/load_controller.dart';
import '../../domain/entities/catalog_offer.dart';
import '../widgets/favorite_button.dart';
import '../widgets/image_gallery.dart';
import 'producer_profile_screen.dart';

/// Detalhes de uma oferta: fotos, preço, volume, qualidade, produção e produtor.
class OfferDetailsScreen extends StatefulWidget {
  const OfferDetailsScreen({super.key, required this.offerId});

  final int offerId;

  @override
  State<OfferDetailsScreen> createState() => _OfferDetailsScreenState();
}

class _OfferDetailsScreenState extends State<OfferDetailsScreen> {
  LoadController<CatalogOffer>? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final get = AppScope.of(context).deps.getCatalogOffer;
    _controller ??= LoadController(() => get(widget.offerId))..load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Detalhes da oferta'),
          actions: [FavoriteButton(offerId: widget.offerId)],
        ),
        body: LoadBuilder<CatalogOffer>(controller: _controller!, builder: (context, item) => _Details(item: item)),
      );
}

class _Details extends StatelessWidget {
  const _Details({required this.item});

  final CatalogOffer item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final offer = item.offer;
    final producer = item.producer;
    const gap = SizedBox(height: 16);
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        ImageGallery(paths: [for (final i in offer.images) i.filePath]),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: 8, runSpacing: 8, children: [
              if (!offer.isAvailable) const UnavailableTag(),
              Tag(offer.grade.label),
              Tag(offer.isGmo ? 'Transgênica' : 'Convencional'),
              if (offer.harvest.isNotEmpty) Tag('Safra ${offer.harvest}'),
            ]),
            const SizedBox(height: 12),
            Text(offer.title, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text.rich(TextSpan(children: [
              TextSpan(
                text: formatCents(offer.priceCents),
                style: theme.textTheme.headlineMedium?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w800),
              ),
              TextSpan(text: '  por ${offer.unit.label.toLowerCase()}', style: theme.textTheme.bodyMedium),
            ])),
            if (!offer.isAvailable) ...[
              const SizedBox(height: 8),
              Text('O produtor marcou esta oferta como indisponível no momento.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error)),
            ],
            if (offer.description.isNotEmpty) ...[gap, Text(offer.description, style: theme.textTheme.bodyLarge)],
            gap,
            SectionCard(title: 'Comercialização', icon: Icons.sell_outlined, children: [
              InfoRow('Preço', '${formatCents(offer.priceCents)} / ${offer.unit.short}'),
              InfoRow('Unidade de venda', offer.unit.label),
              InfoRow('Volume disponível', '${formatNumber(offer.availableVolume)} ${offer.volumeUnit.short}'),
              if (offer.updatedAt != null) InfoRow('Atualizada em', formatDate(offer.updatedAt!)),
            ]),
            gap,
            SectionCard(title: 'Qualidade', icon: Icons.verified_outlined, children: [
              InfoRow('Classificação', offer.grade.label),
              InfoRow('Umidade', formatPercent(offer.moisture)),
              InfoRow('Impurezas', formatPercent(offer.impurities)),
              InfoRow('Grãos avariados', formatPercent(offer.damagedGrains)),
              InfoRow('Grãos esverdeados', formatPercent(offer.greenGrains)),
              InfoRow('Semente', offer.isGmo ? 'Transgênica' : 'Convencional'),
              if (offer.certifications.isNotEmpty) InfoRow('Certificações', offer.certifications),
            ]),
            gap,
            SectionCard(title: 'Origem e produção', icon: Icons.agriculture_outlined, children: [
              InfoRow('Propriedade', producer.farmName),
              InfoRow('Localização', producer.location),
              if (offer.harvest.isNotEmpty) InfoRow('Safra', offer.harvest),
              if (producer.areaHectares != null) InfoRow('Área da propriedade', '${formatNumber(producer.areaHectares!)} ha'),
              if (offer.productionInfo.isNotEmpty) ...[const SizedBox(height: 8), Text(offer.productionInfo)],
            ]),
            gap,
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: CircleAvatar(
                  backgroundColor: theme.colorScheme.primary,
                  child: const Icon(Icons.agriculture, color: Colors.white),
                ),
                title: Text(producer.farmName, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Ver perfil do produtor e contato'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ProducerProfileScreen(producerId: producer.id!)),
                ),
              ),
            ),
          ]),
        ),
      ],
    );
  }
}
