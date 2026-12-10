import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../../offers/domain/entities/soy_offer.dart';
import '../../domain/entities/offer_filter.dart';

/// Painel de filtros do catálogo. Devolve o novo [OfferFilter] ao aplicar.
Future<OfferFilter?> showFilterSheet(BuildContext context, OfferFilter current, Map<String, List<String>> locations) =>
    showModalBottomSheet<OfferFilter>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _FilterSheet(current: current, locations: locations),
    );

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.current, required this.locations});

  final OfferFilter current;
  final Map<String, List<String>> locations;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String? _state = widget.current.state;
  late String? _city = widget.current.city;
  late SoyGrade? _grade = widget.current.grade;
  late bool? _isGmo = widget.current.isGmo;
  late bool _onlyAvailable = widget.current.onlyAvailable;
  late final _minPrice = TextEditingController(text: _money(widget.current.minPriceCents));
  late final _maxPrice = TextEditingController(text: _money(widget.current.maxPriceCents));
  late final _minVolume = TextEditingController(text: widget.current.minVolume == null ? '' : formatNumber(widget.current.minVolume!));

  static String _money(int? cents) => cents == null ? '' : formatNumber(cents / 100);

  @override
  void dispose() {
    _minPrice.dispose();
    _maxPrice.dispose();
    _minVolume.dispose();
    super.dispose();
  }

  void _apply() => Navigator.of(context).pop(OfferFilter(
        query: widget.current.query,
        sort: widget.current.sort,
        state: _state,
        city: _city,
        minPriceCents: parseCents(_minPrice.text),
        maxPriceCents: parseCents(_maxPrice.text),
        minVolume: parseDecimal(_minVolume.text),
        grade: _grade,
        isGmo: _isGmo,
        onlyAvailable: _onlyAvailable,
      ));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cities = widget.locations[_state] ?? const <String>[];
    const gap = SizedBox(height: 20);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Filtrar ofertas', style: theme.textTheme.titleLarge),
            gap,
            Text('Localização', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Row(children: [
              SizedBox(
                width: 120,
                child: DropdownButtonFormField<String?>(
                  initialValue: _state,
                  decoration: const InputDecoration(labelText: 'UF'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Todas')),
                    for (final uf in widget.locations.keys) DropdownMenuItem(value: uf, child: Text(uf)),
                  ],
                  onChanged: (v) => setState(() {
                    _state = v;
                    _city = null;
                  }),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String?>(
                  key: ValueKey(_state),
                  initialValue: _city,
                  decoration: const InputDecoration(labelText: 'Município'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Todos')),
                    for (final city in cities) DropdownMenuItem(value: city, child: Text(city)),
                  ],
                  onChanged: _state == null ? null : (v) => setState(() => _city = v),
                ),
              ),
            ]),
            gap,
            Text('Preço (R\$ por unidade)', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: _numberField(_minPrice, 'Mínimo')),
              const SizedBox(width: 12),
              Expanded(child: _numberField(_maxPrice, 'Máximo')),
            ]),
            gap,
            _numberField(_minVolume, 'Volume mínimo disponível'),
            gap,
            Text('Qualidade', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              ChoiceChip(label: const Text('Todas'), selected: _grade == null, onSelected: (_) => setState(() => _grade = null)),
              for (final grade in SoyGrade.values)
                ChoiceChip(label: Text(grade.label), selected: _grade == grade, onSelected: (_) => setState(() => _grade = grade)),
            ]),
            gap,
            Text('Tipo de semente', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              for (final (value, label) in [(null, 'Todas'), (true, 'Transgênica'), (false, 'Convencional')])
                ChoiceChip(label: Text(label), selected: _isGmo == value, onSelected: (_) => setState(() => _isGmo = value)),
            ]),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Somente ofertas disponíveis'),
              value: _onlyAvailable,
              onChanged: (v) => setState(() => _onlyAvailable = v),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(widget.current.cleared()),
                  child: const Text('Limpar'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: FilledButton(onPressed: _apply, child: const Text('Aplicar'))),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _numberField(TextEditingController controller, String label) => TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
      );
}
