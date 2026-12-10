import 'package:material_ui/material_ui.dart';

const _forest = Color(0xFF245C3A);
const _leaf = Color(0xFF70A85A);
const _gold = Color(0xFFD5A85A);
const _natural = Color(0xFFF5F5EB);

/// Símbolo do SojaVitrine: uma vagem de soja com três grãos e uma folha.
/// Mesma arte dos arquivos em `assets/brand/`.
class SojaSymbol extends StatelessWidget {
  const SojaSymbol({super.key, this.size = 48, this.onDark = false});

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _SymbolPainter(onDark: onDark));
}

/// Logo horizontal: símbolo e nome lado a lado.
class SojaLogo extends StatelessWidget {
  const SojaLogo({super.key, this.size = 40, this.onDark = false, this.vertical = false});

  final double size;
  final bool onDark;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontSize: size * 0.62, fontWeight: FontWeight.w700, letterSpacing: -0.5, height: 1);
    final name = Text.rich(
      TextSpan(children: [
        TextSpan(text: 'Soja', style: style.copyWith(color: onDark ? _natural : _forest)),
        TextSpan(text: 'Vitrine', style: style.copyWith(color: onDark ? _gold : _leaf)),
      ]),
    );
    final symbol = SojaSymbol(size: size, onDark: onDark);
    return vertical
        ? Column(mainAxisSize: MainAxisSize.min, children: [symbol, SizedBox(height: size * 0.25), name])
        : Row(mainAxisSize: MainAxisSize.min, children: [symbol, SizedBox(width: size * 0.25), name]);
  }
}

class _SymbolPainter extends CustomPainter {
  _SymbolPainter({required this.onDark});

  final bool onDark;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.scale(s);

    final leaf = Path()
      ..moveTo(50, 88)
      ..cubicTo(52, 60, 66, 40, 92, 30)
      ..cubicTo(88, 58, 74, 80, 50, 88)
      ..close();
    canvas.drawPath(leaf, Paint()..color = _leaf);
    canvas.drawPath(
      Path()
        ..moveTo(52, 86)
        ..quadraticBezierTo(66, 60, 88, 34),
      Paint()
        ..color = onDark ? _forest : _natural
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    canvas.save();
    canvas.translate(40, 52);
    canvas.rotate(-0.55);
    final pod = RRect.fromRectAndRadius(const Rect.fromLTWH(-16, -38, 32, 76), const Radius.circular(16));
    canvas.drawRRect(pod, Paint()..color = onDark ? _natural : _forest);
    final grain = Paint()..color = _gold;
    for (final y in [-22.0, 0.0, 22.0]) {
      canvas.drawOval(Rect.fromCenter(center: Offset(0, y), width: 18, height: 16), grain);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SymbolPainter oldDelegate) => oldDelegate.onDark != onDark;
}
