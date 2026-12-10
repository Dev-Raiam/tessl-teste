// Gera os ícones do app (Android e iOS) a partir do símbolo da marca.
// Uso: flutter test tool/render_app_icons.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sojavitrine/core/widgets/soja_logo.dart';

const _forest = Color(0xFF245C3A);

void main() {
  testWidgets('render app icons', (tester) async {
    final targets = <String, int>{
      for (final (dir, size) in [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)])
        'android/app/src/main/res/mipmap-$dir/ic_launcher.png': size,
      'assets/brand/app_icon.png': 1024,
    };
    final iosDir = Directory('ios/Runner/Assets.xcassets/AppIcon.appiconset');
    for (final file in iosDir.listSync().whereType<File>().where((f) => f.path.endsWith('.png'))) {
      targets[file.path] = _pngWidth(file.readAsBytesSync());
    }

    final key = GlobalKey();
    await tester.pumpWidget(Center(
      child: RepaintBoundary(
        key: key,
        child: Container(
          width: 100,
          height: 100,
          color: _forest,
          padding: const EdgeInsets.all(14),
          child: const SojaSymbol(size: 72, onDark: true),
        ),
      ),
    ));
    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;

    for (final MapEntry(key: path, value: size) in targets.entries) {
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: size / 100);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File(path).writeAsBytesSync(png!.buffer.asUint8List());
      });
    }
  });
}

int _pngWidth(List<int> bytes) => (bytes[16] << 24) | (bytes[17] << 16) | (bytes[18] << 8) | bytes[19];
