import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sojavitrine/app/app.dart';
import 'package:sojavitrine/app/dependencies.dart';
import 'package:sojavitrine/core/database/app_database.dart';
import 'package:sojavitrine/features/auth/data/datasources/session_storage.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'helpers.dart';

void main() {
  testWidgets('the demo buyer logs in and sees the seeded offers', (tester) async {
    sqfliteFfiInit();
    final deps = (await tester.runAsync(() async {
      final db = await AppDatabase.open(factory: databaseFactoryFfiNoIsolate, path: inMemoryDatabasePath);
      return AppDependencies.create(database: db, session: InMemorySessionStorage(), images: FakeImageStorage());
    }))!;
    addTearDown(() => tester.runAsync(deps.database.close));

    await tester.pumpWidget(SojaVitrineApp(deps: deps));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
    expect(find.text('Entrar'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'comprador@sojavitrine.app');
    await tester.enterText(find.byType(TextFormField).at(1), 'soja123');
    await tester.tap(find.text('Entrar'));
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
    }

    expect(find.text('Ofertas recentes'), findsOneWidget);
    expect(find.text('Soja em grão safra 2025/26'), findsWidgets);
    expect(find.text('Soja safrinha em tonelada'), findsNothing, reason: 'unavailable offers stay out of the home page');
  });
}
