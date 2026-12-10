import 'package:material_ui/material_ui.dart';

import '../../../../app/app_scope.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/validation/validators.dart';
import '../../../../core/widgets/states.dart';
import '../../../../core/widgets/wizard.dart';
import '../../domain/entities/user.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  var _role = UserRole.buyer;
  Map<String, String> _errors = const {};

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _errors = const {});
    final navigator = Navigator.of(context);
    final failure = await AppScope.of(context)
        .session
        .signUp(name: _name.text, email: _email.text, password: _password.text, role: _role);
    if (!mounted) return;
    if (failure == null) {
      navigator.popUntil((route) => route.isFirst);
      return;
    }
    if (failure is ValidationFailure) setState(() => _errors = failure.fieldErrors);
    showMessage(context, failure.message);
  }

  @override
  Widget build(BuildContext context) {
    final session = AppScope.of(context).session;
    return Scaffold(
      appBar: AppBar(title: const Text('Criar conta')),
      body: Wizard(
        saving: session.busy,
        errors: _errors,
        onSave: _submit,
        steps: [
          WizardStep(
            title: 'Como você vai usar o SojaVitrine?',
            subtitle: _role == UserRole.producer
                ? 'Cadastre sua propriedade e divulgue suas ofertas de soja.'
                : 'Explore o catálogo, compare ofertas e salve favoritos.',
            child: SegmentedButton<UserRole>(
              segments: const [
                ButtonSegment(value: UserRole.buyer, label: Text('Comprador'), icon: Icon(Icons.search)),
                ButtonSegment(value: UserRole.producer, label: Text('Produtor'), icon: Icon(Icons.agriculture)),
              ],
              selected: {_role},
              onSelectionChanged: (s) => setState(() => _role = s.first),
            ),
          ),
          WizardStep(
            title: 'Qual é o seu nome?',
            fields: const ['name'],
            child: TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: 'Nome completo', errorText: _errors['name']),
              validator: (v) => Validators.required(v, 'Nome'),
            ),
          ),
          WizardStep(
            title: 'Qual é o seu e-mail?',
            fields: const ['email'],
            child: TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: 'E-mail', errorText: _errors['email']),
              validator: Validators.email,
            ),
          ),
          WizardStep(
            title: 'Crie uma senha',
            fields: const ['password'],
            child: TextFormField(
              controller: _password,
              obscureText: true,
              decoration: InputDecoration(labelText: 'Senha', helperText: 'Mínimo de 6 caracteres', errorText: _errors['password']),
              validator: Validators.password,
            ),
          ),
        ],
      ),
    );
  }
}
