import 'package:material_ui/material_ui.dart';

import '../../../../app/app_scope.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/brazil_states.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/validation/validators.dart';
import '../../../../core/widgets/states.dart';
import '../../../../core/widgets/wizard.dart';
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
  Key _wizardKey = UniqueKey();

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

  /// No primeiro acesso, cancelar sai da conta, como o botão Sair. Na aba da
  /// propriedade, descarta as alterações e volta à primeira etapa.
  void _cancel() {
    if (_isSetup) {
      AppScope.of(context).session.signOut();
      return;
    }
    final initial = widget.initial!;
    _farmName.text = initial.farmName;
    _description.text = initial.description;
    _city.text = initial.city;
    _phone.text = initial.phone;
    _email.text = initial.email;
    _area.text = initial.areaHectares == null ? '' : formatNumber(initial.areaHectares!);
    setState(() {
      _state = initial.state;
      _errors = const {};
      _wizardKey = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) {
    const contact = 'Contato para compradores.';
    return Scaffold(
      appBar: AppBar(
        title: Text(_isSetup ? 'Perfil da propriedade' : 'Minha propriedade'),
        actions: [
          if (_isSetup)
            TextButton(onPressed: AppScope.of(context).session.signOut, child: const Text('Sair')),
        ],
      ),
      body: Wizard(
        key: _wizardKey,
        saving: _saving,
        errors: _errors,
        onSave: _save,
        onCancel: _cancel,
        steps: [
          WizardStep(
            title: 'Nome da propriedade',
            subtitle: _isSetup ? 'Antes de cadastrar ofertas, conte aos compradores sobre a sua propriedade.' : null,
            fields: const ['farmName'],
            child: TextFormField(
              controller: _farmName,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: 'Nome da propriedade', errorText: _errors['farmName']),
              validator: (v) => Validators.required(v, 'Nome da propriedade'),
            ),
          ),
          WizardStep(
            title: 'Estado',
            fields: const ['state'],
            child: DropdownButtonFormField<String>(
              initialValue: _state,
              decoration: InputDecoration(labelText: 'UF', errorText: _errors['state']),
              items: [for (final uf in brazilStates) DropdownMenuItem(value: uf, child: Text(uf))],
              onChanged: (v) => setState(() => _state = v),
              validator: (v) => v == null ? 'Obrigatório' : null,
            ),
          ),
          WizardStep(
            title: 'Município',
            fields: const ['city'],
            child: TextFormField(
              controller: _city,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: 'Município', errorText: _errors['city']),
              validator: (v) => Validators.required(v, 'Município'),
            ),
          ),
          WizardStep(
            title: 'Área',
            subtitle: 'Opcional.',
            fields: const ['areaHectares'],
            child: TextFormField(
              controller: _area,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: 'Área (hectares)', errorText: _errors['areaHectares']),
              validator: Validators.optionalPositive,
            ),
          ),
          WizardStep(
            title: 'Sobre a propriedade',
            subtitle: 'Opcional.',
            child: TextFormField(
              controller: _description,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Sobre a propriedade e a produção',
                alignLabelWithHint: true,
              ),
            ),
          ),
          WizardStep(
            title: 'Telefone',
            subtitle: contact,
            child: TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Telefone / WhatsApp', prefixIcon: Icon(Icons.phone_outlined)),
            ),
          ),
          WizardStep(
            title: 'E-mail',
            subtitle: contact,
            fields: const ['email'],
            child: TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: 'E-mail de contato', prefixIcon: const Icon(Icons.mail_outline), errorText: _errors['email']),
              validator: Validators.optionalEmail,
            ),
          ),
        ],
      ),
    );
  }
}
