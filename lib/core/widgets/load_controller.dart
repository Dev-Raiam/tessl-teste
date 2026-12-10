import 'package:material_ui/material_ui.dart';

import '../error/result.dart';

/// Estado de uma carga assíncrona exposto para a UI via [ChangeNotifier].
class LoadController<T> extends ChangeNotifier {
  LoadController(this._loader);

  final Future<Result<T>> Function() _loader;

  T? data;
  String? error;
  bool loading = false;
  bool _disposed = false;

  Future<void> load() async {
    loading = true;
    error = null;
    _notify();
    final result = await _loader();
    if (_disposed) return;
    result.fold((value) => data = value, (failure) => error = failure.message);
    loading = false;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Mostra carregando, erro com nova tentativa ou o conteúdo de um [LoadController].
class LoadBuilder<T> extends StatelessWidget {
  const LoadBuilder({super.key, required this.controller, required this.builder});

  final LoadController<T> controller;
  final Widget Function(BuildContext context, T data) builder;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final data = controller.data;
          if (controller.error case final error?) {
            return _ErrorRetry(message: error, onRetry: controller.load);
          }
          if (data == null) return const Center(child: CircularProgressIndicator());
          return builder(context, data);
        },
      );
}

class _ErrorRetry extends StatelessWidget {
  const _ErrorRetry({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.error_outline, size: 48, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: const Text('Tentar novamente')),
          ]),
        ),
      );
}
