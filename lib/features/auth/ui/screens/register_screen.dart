import 'package:material_ui/material_ui.dart';

import '../../../../app/app_scope.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/validation/validators.dart';
import '../../../../core/widgets/states.dart';
import '../../domain/entities/user.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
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
    if (!_form.currentState!.validate()) return;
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
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Criar conta')),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text('Como você vai usar o SojaVitrine?', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              SegmentedButton<UserRole>(
                segments: const [
                  ButtonSegment(value: UserRole.buyer, label: Text('Comprador'), icon: Icon(Icons.search)),
                  ButtonSegment(value: UserRole.producer, label: Text('Produtor'), icon: Icon(Icons.agriculture)),
                ],
                selected: {_role},
                onSelectionChanged: (s) => setState(() => _role = s.first),
              ),
              const SizedBox(height: 8),
              Text(
                _role == UserRole.producer
                    ? 'Cadastre sua propriedade e divulgue suas ofertas de soja.'
                    : 'Explore o catálogo, compare ofertas e salve favoritos.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: 'Nome completo', errorText: _errors['name']),
                validator: (v) => Validators.required(v, 'Nome'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(labelText: 'E-mail', errorText: _errors['email']),
                validator: Validators.email,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: InputDecoration(labelText: 'Senha', helperText: 'Mínimo de 6 caracteres', errorText: _errors['password']),
                validator: Validators.password,
              ),
              const SizedBox(height: 28),
              ValueListenableBuilder(
                valueListenable: session.busy,
                builder: (context, busy, _) => FilledButton(
                  onPressed: busy ? null : _submit,
                  child: Text(busy ? 'Criando conta...' : 'Criar conta'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
