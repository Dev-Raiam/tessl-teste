import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Uma etapa do [Wizard]: um campo do cadastro com título e explicação.
class WizardStep {
  const WizardStep({required this.title, this.subtitle, this.fields = const [], required this.child});

  final String title;
  final String? subtitle;

  /// Chaves das `fieldErrors` de `ValidationFailure` exibidas nesta etapa.
  final List<String> fields;
  final Widget child;
}

/// Cadastro passo a passo: um campo por página, barra de progresso no topo e
/// botões Cancelar e Avançar embaixo. Na última etapa, Avançar vira Salvar.
///
/// Cada etapa tem o próprio `Form`: Avançar só valida a etapa atual e Salvar
/// valida todas antes de chamar [onSave]. Os valores ficam nos controllers de
/// quem monta o wizard, então são preservados entre as etapas.
class Wizard extends StatefulWidget {
  const Wizard({
    super.key,
    required this.steps,
    required this.onSave,
    this.onCancel,
    this.saving,
    this.errors = const {},
  });

  final List<WizardStep> steps;
  final VoidCallback onSave;

  /// Padrão: volta para a tela anterior.
  final VoidCallback? onCancel;
  final ValueListenable<bool>? saving;

  /// Erros devolvidos ao salvar. Quando mudam, o wizard volta para a primeira
  /// etapa com erro.
  final Map<String, String> errors;

  @override
  State<Wizard> createState() => _WizardState();
}

class _WizardState extends State<Wizard> {
  final _pages = PageController();
  final _notSaving = ValueNotifier(false);
  late List<GlobalKey<FormState>> _forms = _keys();
  var _index = 0;

  List<GlobalKey<FormState>> _keys() => [for (final _ in widget.steps) GlobalKey<FormState>()];

  bool get _isLast => _index == widget.steps.length - 1;

  @override
  void didUpdateWidget(Wizard old) {
    super.didUpdateWidget(old);
    if (old.steps.length != widget.steps.length) _forms = _keys();
    if (widget.errors.isNotEmpty && !identical(old.errors, widget.errors)) {
      final step = widget.steps.indexWhere((s) => s.fields.any(widget.errors.containsKey));
      if (step >= 0) WidgetsBinding.instance.addPostFrameCallback((_) => _goTo(step));
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    _notSaving.dispose();
    super.dispose();
  }

  void _goTo(int step) {
    if (!mounted || step == _index) return;
    FocusScope.of(context).unfocus();
    setState(() => _index = step);
    _pages.animateToPage(step, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  bool _validate(int step) => _forms[step].currentState?.validate() ?? true;

  void _next() {
    if (!_validate(_index)) return;
    if (!_isLast) return _goTo(_index + 1);
    for (var i = 0; i < widget.steps.length; i++) {
      if (!_validate(i)) return _goTo(i);
    }
    FocusScope.of(context).unfocus();
    widget.onSave();
  }

  void _cancel() {
    if (widget.onCancel case final onCancel?) return onCancel();
    final navigator = Navigator.of(context);
    if (navigator.canPop()) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final steps = widget.steps;
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(_index - 1);
      },
      child: Column(children: [
        LinearProgressIndicator(value: (_index + 1) / steps.length),
        Expanded(
          child: PageView(
            controller: _pages,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final (i, step) in steps.indexed)
                _StepPage(formKey: _forms[i], step: step, number: i + 1, total: steps.length),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: ValueListenableBuilder(
              valueListenable: widget.saving ?? _notSaving,
              builder: (context, saving, _) => Row(children: [
                Expanded(child: OutlinedButton(onPressed: saving ? null : _cancel, child: const Text('Cancelar'))),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: saving ? null : _next,
                    child: Text(_isLast ? (saving ? 'Salvando...' : 'Salvar') : 'Avançar'),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

class _StepPage extends StatefulWidget {
  const _StepPage({required this.formKey, required this.step, required this.number, required this.total});

  final GlobalKey<FormState> formKey;
  final WizardStep step;
  final int number;
  final int total;

  @override
  State<_StepPage> createState() => _StepPageState();
}

// Mantém as etapas já visitadas montadas para que Salvar valide todas.
class _StepPageState extends State<_StepPage> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final step = widget.step;
    return Form(
      key: widget.formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        children: [
          Text('Etapa ${widget.number} de ${widget.total}', style: theme.textTheme.labelMedium),
          const SizedBox(height: 4),
          Text(step.title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          if (step.subtitle case final subtitle?) ...[
            const SizedBox(height: 4),
            Text(subtitle, style: theme.textTheme.bodyMedium),
          ],
          const SizedBox(height: 24),
          step.child,
        ],
      ),
    );
  }
}
