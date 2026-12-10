import 'package:material_ui/material_ui.dart';

import '../../../../app/app_scope.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/validation/validators.dart';
import '../../../../core/widgets/offer_image.dart';
import '../../../../core/widgets/states.dart';
import '../../domain/entities/product_image.dart';
import '../../domain/entities/soy_offer.dart';
import '../../domain/offer_rules.dart';
import '../controllers/offer_form_controller.dart';

/// Cadastro e edição de oferta. Devolve `true` ao salvar.
class OfferFormScreen extends StatefulWidget {
  const OfferFormScreen({super.key, this.offerId});

  final int? offerId;

  @override
  State<OfferFormScreen> createState() => _OfferFormScreenState();
}

class _OfferFormScreenState extends State<OfferFormScreen> {
  final _form = GlobalKey<FormState>();
  OfferFormController? _controller;
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _price = TextEditingController();
  final _volume = TextEditingController();
  final _harvest = TextEditingController();
  final _moisture = TextEditingController();
  final _impurities = TextEditingController();
  final _damaged = TextEditingController();
  final _green = TextEditingController();
  final _certifications = TextEditingController();
  final _production = TextEditingController();
  var _unit = SaleUnit.sack60kg;
  var _volumeUnit = SaleUnit.sack60kg;
  var _grade = SoyGrade.type1;
  var _isGmo = true;

  List<TextEditingController> get _fields =>
      [_title, _description, _price, _volume, _harvest, _moisture, _impurities, _damaged, _green, _certifications, _production];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    final scope = AppScope.of(context);
    _controller = OfferFormController(
      user: scope.session.user!,
      offerId: widget.offerId,
      getOwnOffer: scope.deps.getOwnOffer,
      createOffer: scope.deps.createOffer,
      updateOffer: scope.deps.updateOffer,
    );
    _controller!.load().then((_) => _fill(_controller!.initial));
  }

  void _fill(SoyOffer? offer) {
    if (offer == null || !mounted) return;
    String n(double? v) => v == null ? '' : formatNumber(v);
    setState(() {
      _title.text = offer.title;
      _description.text = offer.description;
      _price.text = formatNumber(offer.priceCents / 100);
      _volume.text = n(offer.availableVolume);
      _harvest.text = offer.harvest;
      _moisture.text = n(offer.moisture);
      _impurities.text = n(offer.impurities);
      _damaged.text = n(offer.damagedGrains);
      _green.text = n(offer.greenGrains);
      _certifications.text = offer.certifications;
      _production.text = offer.productionInfo;
      _unit = offer.unit;
      _volumeUnit = offer.volumeUnit;
      _grade = offer.grade;
      _isGmo = offer.isGmo;
    });
  }

  @override
  void dispose() {
    for (final c in _fields) {
      c.dispose();
    }
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) {
      showMessage(context, 'Revise os campos destacados.');
      return;
    }
    final failure = await _controller!.save(SoyOffer(
      title: _title.text,
      description: _description.text,
      priceCents: parseCents(_price.text) ?? 0,
      unit: _unit,
      availableVolume: parseDecimal(_volume.text) ?? -1,
      volumeUnit: _volumeUnit,
      harvest: _harvest.text,
      moisture: parseDecimal(_moisture.text),
      impurities: parseDecimal(_impurities.text),
      damagedGrains: parseDecimal(_damaged.text),
      greenGrains: parseDecimal(_green.text),
      grade: _grade,
      isGmo: _isGmo,
      certifications: _certifications.text,
      productionInfo: _production.text,
    ));
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop(true);
    } else {
      showMessage(context, failure.message);
    }
  }

  Future<void> _pick(bool camera) async {
    final error = await _controller!.pickImages(camera: camera);
    if (error != null && mounted) showMessage(context, error);
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller!;
    return Scaffold(
      appBar: AppBar(title: Text(controller.isEditing ? 'Editar oferta' : 'Nova oferta')),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          if (controller.loading) return const LoadingView();
          if (controller.loadError case final error?) return MessageView.error(message: error);
          final errors = controller.fieldErrors;
          return Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                const _Header('Fotos', 'Até ${OfferRules.maxImages} fotos. A primeira é a capa.'),
                _ImagesPicker(controller: controller, onPick: _pick),
                const _Header('Dados da oferta', null),
                TextFormField(
                  controller: _title,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(labelText: 'Título', hintText: 'Ex.: Soja em grão safra 2025/26', errorText: errors['title']),
                  validator: (v) => Validators.required(v, 'Título'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _description,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Descrição', alignLabelWithHint: true),
                ),
                const _Header('Preço e volume', null),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: TextFormField(
                      controller: _price,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: 'Preço (R\$)', prefixText: 'R\$ ', errorText: errors['price']),
                      validator: Validators.price,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: _unitField('Por', _unit, (u) => _unit = u)),
                ]),
                const SizedBox(height: 16),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: TextFormField(
                      controller: _volume,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: 'Volume disponível', errorText: errors['volume']),
                      validator: Validators.volume,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: _unitField('Unidade', _volumeUnit, (u) => _volumeUnit = u)),
                ]),
                const _Header('Qualidade', 'Os percentuais são opcionais, mas ajudam o comprador a comparar.'),
                DropdownButtonFormField<SoyGrade>(
                  initialValue: _grade,
                  decoration: const InputDecoration(labelText: 'Classificação'),
                  items: [for (final g in SoyGrade.values) DropdownMenuItem(value: g, child: Text(g.label))],
                  onChanged: (g) => setState(() => _grade = g ?? _grade),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: _percent(_moisture, 'Umidade (%)', errors['moisture'])),
                  const SizedBox(width: 12),
                  Expanded(child: _percent(_impurities, 'Impurezas (%)', errors['impurities'])),
                ]),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: _percent(_damaged, 'Avariados (%)', errors['damagedGrains'])),
                  const SizedBox(width: 12),
                  Expanded(child: _percent(_green, 'Esverdeados (%)', errors['greenGrains'])),
                ]),
                const SizedBox(height: 16),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('Transgênica')),
                    ButtonSegment(value: false, label: Text('Convencional')),
                  ],
                  selected: {_isGmo},
                  onSelectionChanged: (s) => setState(() => _isGmo = s.first),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _certifications,
                  decoration: const InputDecoration(labelText: 'Certificações', hintText: 'Ex.: RTRS, laudo de proteína'),
                ),
                const _Header('Origem e produção', 'A localização vem do perfil da sua propriedade.'),
                TextFormField(
                  controller: _harvest,
                  decoration: InputDecoration(labelText: 'Safra', hintText: '2025/26', errorText: errors['harvest']),
                  validator: Validators.harvest,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _production,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Informações sobre a produção',
                    hintText: 'Manejo, cultivar, colheita, armazenagem...',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 28),
                ValueListenableBuilder(
                  valueListenable: controller.saving,
                  builder: (context, saving, _) => FilledButton(
                    onPressed: saving ? null : _save,
                    child: Text(saving ? 'Salvando...' : (controller.isEditing ? 'Salvar alterações' : 'Publicar oferta')),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _unitField(String label, SaleUnit value, ValueChanged<SaleUnit> onChanged) => DropdownButtonFormField<SaleUnit>(
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [for (final u in SaleUnit.values) DropdownMenuItem(value: u, child: Text(u.label, overflow: TextOverflow.ellipsis))],
        onChanged: (u) => setState(() => onChanged(u ?? value)),
      );

  Widget _percent(TextEditingController controller, String label, String? error) => TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label, errorText: error),
        validator: Validators.optionalPercent,
      );
}

class _Header extends StatelessWidget {
  const _Header(this.title, this.subtitle);

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        if (subtitle != null) Text(subtitle!, style: theme.textTheme.bodySmall),
      ]),
    );
  }
}

class _ImagesPicker extends StatelessWidget {
  const _ImagesPicker({required this.controller, required this.onPick});

  final OfferFormController controller;
  final ValueChanged<bool> onPick;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<List<ProductImage>>(
        valueListenable: controller.images,
        builder: (context, images, _) => SizedBox(
          height: 100,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            for (final (i, image) in images.indexed)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox.square(
                    dimension: 100,
                    child: Stack(fit: StackFit.expand, children: [
                      GestureDetector(onTap: () => controller.makeCover(image), child: OfferImage(path: image.filePath)),
                      if (i == 0)
                        Positioned(
                          left: 4,
                          bottom: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
                            child: const Text('Capa', style: TextStyle(color: Colors.white, fontSize: 11)),
                          ),
                        ),
                      Positioned(
                        right: 0,
                        top: 0,
                        child: IconButton(
                          tooltip: 'Remover foto',
                          visualDensity: VisualDensity.compact,
                          style: IconButton.styleFrom(backgroundColor: Colors.black45, foregroundColor: Colors.white),
                          onPressed: () => controller.removeImage(image),
                          icon: const Icon(Icons.close, size: 16),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            if (images.length < OfferRules.maxImages) ...[
              _AddButton(icon: Icons.photo_library_outlined, label: 'Galeria', onTap: () => onPick(false)),
              const SizedBox(width: 8),
              _AddButton(icon: Icons.photo_camera_outlined, label: 'Câmera', onTap: () => onPick(true)),
            ],
          ]),
        ),
      );
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Ink(
        width: 100,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: scheme.primary.withValues(alpha: 0.3)),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: scheme.primary),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: scheme.primary, fontSize: 12)),
        ]),
      ),
    );
  }
}
