import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../storage/image_storage.dart';
import 'soja_logo.dart';

/// Exibe uma foto de oferta guardada no aparelho, um asset de exemplo ou,
/// quando não há foto, uma arte neutra com o símbolo da marca.
class OfferImage extends StatelessWidget {
  const OfferImage({super.key, this.path, this.fit = BoxFit.cover});

  final String? path;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final path = this.path;
    if (path == null || path.isEmpty) return const _Placeholder();
    final Widget image = path.startsWith(assetImagePrefix)
        ? Image.asset(path.substring(assetImagePrefix.length), fit: fit, errorBuilder: _fallback)
        : Image.file(File(path), fit: fit, errorBuilder: _fallback);
    return SizedBox.expand(child: image);
  }

  static Widget _fallback(BuildContext context, Object error, StackTrace? stackTrace) => const _Placeholder();
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE8EDE5), Color(0xFFD9E6CF)],
          ),
        ),
        child: Center(child: Opacity(opacity: 0.8, child: SojaSymbol(size: 56))),
      );
}
