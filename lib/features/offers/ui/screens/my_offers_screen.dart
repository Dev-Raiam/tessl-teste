import 'package:material_ui/material_ui.dart';

import '../../../../app/app_scope.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/info_widgets.dart';
import '../../../../core/widgets/load_controller.dart';
import '../../../../core/widgets/offer_image.dart';
import '../../../../core/widgets/states.dart';
import '../../domain/entities/soy_offer.dart';
import '../controllers/my_offers_controller.dart';
import 'offer_form_screen.dart';

/// Ofertas do produtor logado, com criação, edição, disponibilidade e exclusão.
class MyOffersScreen extends StatefulWidget {
  const MyOffersScreen({super.key});

  @override
  State<MyOffersScreen> createState() => _MyOffersScreenState();
}

class _MyOffersScreenState extends State<MyOffersScreen> {
  MyOffersController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = AppScope.of(context);
    _controller ??= MyOffersController(
      user: scope.session.user!,
      getMyOffers: scope.deps.getMyOffers,
      delete: scope.deps.deleteOffer,
      setAvailability: scope.deps.setOfferAvailability,
    )..load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _openForm([SoyOffer? offer]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => OfferFormScreen(offerId: offer?.id)),
    );
    if (saved == true) {
      await _controller!.load();
      if (mounted) showMessage(context, offer == null ? 'Oferta publicada no catálogo.' : 'Oferta atualizada.');
    }
  }

  Future<void> _confirmDelete(SoyOffer offer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir oferta?'),
        content: Text('"${offer.title}" e suas fotos serão removidas do catálogo. Esta ação não pode ser desfeita.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Excluir')),
        ],
      ),
    );
    if (confirmed != true) return;
    final failure = await _controller!.remove(offer);
    if (mounted) showMessage(context, failure?.message ?? 'Oferta excluída.');
  }

  Future<void> _toggle(SoyOffer offer) async {
    final failure = await _controller!.toggleAvailability(offer);
    if (!mounted) return;
    showMessage(context, failure?.message ?? (offer.isAvailable ? 'Oferta marcada como indisponível.' : 'Oferta disponível novamente.'));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Minhas ofertas')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _openForm,
          icon: const Icon(Icons.add),
          label: const Text('Nova oferta'),
        ),
        body: LoadBuilder<List<SoyOffer>>(
          controller: _controller!,
          builder: (context, offers) {
            if (offers.isEmpty) {
              return MessageView(
                icon: Icons.inventory_2_outlined,
                title: 'Você ainda não tem ofertas',
                message: 'Cadastre sua primeira oferta de soja para aparecer no catálogo.',
                actionLabel: 'Cadastrar oferta',
                onAction: _openForm,
              );
            }
            return RefreshIndicator(
              onRefresh: _controller!.load,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                itemCount: offers.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) => _OfferTile(
                  offer: offers[i],
                  onEdit: () => _openForm(offers[i]),
                  onToggle: () => _toggle(offers[i]),
                  onDelete: () => _confirmDelete(offers[i]),
                ),
              ),
            );
          },
        ),
      );
}

class _OfferTile extends StatelessWidget {
  const _OfferTile({required this.offer, required this.onEdit, required this.onToggle, required this.onDelete});

  final SoyOffer offer;
  final VoidCallback onEdit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox.square(
                dimension: 84,
                child: Opacity(opacity: offer.isAvailable ? 1 : 0.5, child: OfferImage(path: offer.coverImage)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(offer.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('${formatCents(offer.priceCents)} / ${offer.unit.short}',
                    style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w700)),
                Text('${formatNumber(offer.availableVolume)} ${offer.volumeUnit.short} · ${offer.images.length} fotos',
                    style: theme.textTheme.bodySmall),
                const SizedBox(height: 6),
                offer.isAvailable ? const Tag('Disponível', icon: Icons.check_circle_outline) : const UnavailableTag(),
              ]),
            ),
            PopupMenuButton<VoidCallback>(
              onSelected: (action) => action(),
              itemBuilder: (_) => [
                PopupMenuItem(value: onEdit, child: const Text('Editar')),
                PopupMenuItem(value: onToggle, child: Text(offer.isAvailable ? 'Marcar como indisponível' : 'Marcar como disponível')),
                PopupMenuItem(value: onDelete, child: const Text('Excluir')),
              ],
            ),
          ]),
        ),
      ),
    );
  }
}
