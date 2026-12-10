import 'package:material_ui/material_ui.dart';

import '../../../../app/app_scope.dart';
import '../../../../core/error/result.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/info_widgets.dart';
import '../../../../core/widgets/load_controller.dart';
import '../../../producer/domain/entities/producer.dart';
import '../../domain/entities/catalog_offer.dart';
import '../widgets/offer_card.dart';
import '../widgets/offer_list.dart';

typedef _ProfileData = ({Producer producer, List<CatalogOffer> offers});

/// Perfil público do produtor: propriedade, contato e ofertas publicadas.
class ProducerProfileScreen extends StatefulWidget {
  const ProducerProfileScreen({super.key, required this.producerId});

  final int producerId;

  @override
  State<ProducerProfileScreen> createState() => _ProducerProfileScreenState();
}

class _ProducerProfileScreenState extends State<ProducerProfileScreen> {
  LoadController<_ProfileData>? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final deps = AppScope.of(context).deps;
    _controller ??= LoadController<_ProfileData>(() async {
      final producer = await deps.getProducer(widget.producerId);
      final offers = await deps.getProducerCatalog(widget.producerId);
      if (producer.failureOrNull ?? offers.failureOrNull case final failure?) return Fail(failure);
      return Success((producer: producer.valueOrNull!, offers: offers.valueOrNull!));
    })
      ..load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Perfil do produtor')),
        body: LoadBuilder<_ProfileData>(
          controller: _controller!,
          builder: (context, data) {
            final p = data.producer;
            final theme = Theme.of(context);
            return ListView(padding: const EdgeInsets.all(20), children: [
              Row(children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: theme.colorScheme.primary,
                  child: const Icon(Icons.agriculture, color: Colors.white, size: 30),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.farmName, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                    Text(p.location, style: theme.textTheme.bodyMedium),
                  ]),
                ),
              ]),
              if (p.description.isNotEmpty) ...[const SizedBox(height: 16), Text(p.description, style: theme.textTheme.bodyLarge)],
              const SizedBox(height: 16),
              SectionCard(title: 'Propriedade', icon: Icons.landscape_outlined, children: [
                InfoRow('Município', p.city),
                InfoRow('Estado', p.state),
                if (p.areaHectares != null) InfoRow('Área', '${formatNumber(p.areaHectares!)} ha'),
                InfoRow('Ofertas publicadas', '${data.offers.length}'),
              ]),
              const SizedBox(height: 16),
              SectionCard(title: 'Contato', icon: Icons.contact_phone_outlined, children: [
                if (p.phone.isEmpty && p.email.isEmpty) const Text('O produtor não informou contato.'),
                if (p.phone.isNotEmpty) SelectableText('Telefone: ${p.phone}'),
                if (p.email.isNotEmpty) SelectableText('E-mail: ${p.email}'),
              ]),
              const SizedBox(height: 24),
              Text('Ofertas', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              if (data.offers.isEmpty) const Text('Este produtor ainda não publicou ofertas.'),
              for (final item in data.offers) ...[
                OfferCard(item: item, onTap: () => openOffer(context, item.id, _controller!.load)),
                const SizedBox(height: 12),
              ],
            ]);
          },
        ),
      );
}
