import 'package:material_ui/material_ui.dart';

import '../../../../app/app_scope.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/brazil_states.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/validation/validators.dart';
import '../../../../core/widgets/states.dart';
import '../../../auth/domain/entities/user.dart';
import '../../domain/entities/producer.dart';

/// Cria (primeiro acesso) ou edita o perfil da propriedade do produtor.
class ProducerProfileFormScreen extends StatefulWidget {
  const ProducerProfileFormScreen({super.key, required this.user, this.initial, required this.onSaved});

  final User user;
  final Producer? initial;
  final ValueChanged<Producer> onSaved;

  @override
  State<ProducerProfileFormScreen> createState() => _ProducerProfileFormScreenState();
}

class _ProducerProfileFormScreenState extends State<ProducerProfileFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _farmName = TextEditingController(text: widget.initial?.farmName);
  late final _description = TextEditingController(text: widget.initial?.description);
  late final _city = TextEditingController(text: widget.initial?.city);
  late final _phone = TextEditingController(text: widget.initial?.phone);
  late final _email = TextEditingController(text: widget.initial?.email ?? widget.user.email);
  late final _area = TextEditingController(
    text: widget.initial?.areaHectares == null ? '' : formatNumber(widget.initial!.areaHectares!),
  );
  late String? _state = widget.initial?.state;
  final _saving = ValueNotifier(false);
  Map<String, String> _errors = const {};

  bool get _isSetup => widget.initial == null;

  @override
  void dispose() {
    for (final c in [_farmName, _description, _city, _phone, _email, _area]) {
      c.dispose();
    }
    _saving.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _errors = const {});
    if (!_form.currentState!.validate()) return;
    _saving.value = true;
    final result = await AppScope.of(context).deps.saveProducerProfile(
          widget.user,
          Producer(
            id: widget.initial?.id,
            userId: widget.user.id,
            farmName: _farmName.text,
            description: _description.text,
            state: _state ?? '',
            city: _city.text,
            phone: _phone.text,
            email: _email.text,
            areaHectares: parseDecimal(_area.text),
            createdAt: widget.initial?.createdAt,
          ),
        );
    if (!mounted) return;
    _saving.value = false;
    result.fold((producer) {
      if (!_isSetup) showMessage(context, 'Perfil da propriedade salvo.');
      widget.onSaved(producer);
    }, (failure) {
      if (failure is ValidationFailure) setState(() => _errors = failure.fieldErrors);
      showMessage(context, failure.message);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isSetup ? 'Perfil da propriedade' : 'Minha propriedade'),
        actions: [
          if (_isSetup)
            TextButton(onPressed: AppScope.of(context).session.signOut, child: const Text('Sair')),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (_isSetup) ...[
              Text('Antes de cadastrar ofertas, conte aos compradores sobre a sua propriedade.',
                  style: theme.textTheme.bodyLarge),
              const SizedBox(height: 20),
            ],
            TextFormField(
              controller: _farmName,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: 'Nome da propriedade', errorText: _errors['farmName']),
              validator: (v) => Validators.required(v, 'Nome da propriedade'),
            ),
            const SizedBox(height: 16),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                width: 110,
                child: DropdownButtonFormField<String>(
                  initialValue: _state,
                  decoration: InputDecoration(labelText: 'UF', errorText: _errors['state']),
                  items: [for (final uf in brazilStates) DropdownMenuItem(value: uf, child: Text(uf))],
                  onChanged: (v) => setState(() => _state = v),
                  validator: (v) => v == null ? 'Obrigatório' : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _city,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: 'Município', errorText: _errors['city']),
                  validator: (v) => Validators.required(v, 'Município'),
                ),
              ),
            ]),
            const SizedBox(height: 16),
            TextFormField(
              controller: _area,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: 'Área (hectares)', errorText: _errors['areaHectares']),
              validator: Validators.optionalPositive,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _description,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Sobre a propriedade e a produção',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            Text('Contato para compradores', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Telefone / WhatsApp', prefixIcon: Icon(Icons.phone_outlined)),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: 'E-mail de contato', prefixIcon: const Icon(Icons.mail_outline), errorText: _errors['email']),
              validator: Validators.optionalEmail,
            ),
            const SizedBox(height: 28),
            ValueListenableBuilder(
              valueListenable: _saving,
              builder: (context, saving, _) => FilledButton(
                onPressed: saving ? null : _save,
                child: Text(saving ? 'Salvando...' : (_isSetup ? 'Criar perfil' : 'Salvar alterações')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
