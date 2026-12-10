import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sojavitrine/app/app.dart';
import 'package:sojavitrine/app/dependencies.dart';
import 'package:sojavitrine/core/database/app_database.dart';
import 'package:sojavitrine/core/validation/validators.dart';
import 'package:sojavitrine/core/widgets/wizard.dart';
import 'package:sojavitrine/features/auth/data/datasources/session_storage.dart';
import 'package:sojavitrine/features/auth/domain/entities/user.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'helpers.dart';

double? _progress(WidgetTester tester) => tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value;

void main() {
  group('Wizard', () {
    late TextEditingController name;
    late TextEditingController city;
    late int saves;

    Future<void> open(WidgetTester tester) async {
      name = TextEditingController();
      city = TextEditingController();
      saves = 0;
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => Scaffold(
                body: Wizard(
                  onSave: () => saves++,
                  steps: [
                    WizardStep(
                      title: 'Nome',
                      child: TextFormField(controller: name, validator: (v) => Validators.required(v, 'Nome')),
                    ),
                    WizardStep(title: 'Município', child: TextFormField(controller: city)),
                  ],
                ),
              ),
            )),
            child: const Text('abrir'),
          ),
        ),
      ));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
    }

    testWidgets('shows one field per step and blocks an invalid required field', (tester) async {
      await open(tester);
      expect(find.text('Etapa 1 de 2'), findsOneWidget);
      expect(find.byType(TextFormField), findsOneWidget);
      expect(_progress(tester), 0.5);

      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();
      expect(find.text('Nome é obrigatório.'), findsOneWidget);
      expect(find.text('Etapa 1 de 2'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'Ana');
      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();
      expect(find.text('Etapa 2 de 2'), findsOneWidget);
      expect(_progress(tester), 1.0);
      expect(find.text('Avançar'), findsNothing);

      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();
      expect(saves, 1);
    });

    testWidgets('back returns to the previous step keeping its value, Cancelar leaves', (tester) async {
      await open(tester);
      await tester.enterText(find.byType(TextFormField), 'Ana');
      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Etapa 1 de 2'), findsOneWidget);
      expect(find.text('Ana'), findsOneWidget);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.byType(Wizard), findsNothing);
      expect(find.text('abrir'), findsOneWidget);
      expect(saves, 0);
    });
  });

  testWidgets('a new producer signs up and creates the farm profile step by step', (tester) async {
    sqfliteFfiInit();
    final deps = (await tester.runAsync(() async {
      final db = await AppDatabase.open(factory: databaseFactoryFfiNoIsolate, path: inMemoryDatabasePath);
      return AppDependencies.create(database: db, session: InMemorySessionStorage(), images: FakeImageStorage(), seed: false);
    }))!;
    addTearDown(() => tester.runAsync(deps.database.close));

    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    Future<void> next([String? text]) async {
      if (text != null) await tester.enterText(find.byType(TextFormField), text);
      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(SojaVitrineApp(deps: deps));
    await settle();
    await tester.tap(find.text('Criar conta'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Produtor'));
    await next();
    await next('Ana Souza');
    await next('ana@fazenda.com');
    await tester.enterText(find.byType(TextFormField), 'segredo');
    await tester.pump();
    await tester.tap(find.text('Salvar'));
    await settle();

    final user = (await tester.runAsync(() => deps.getCurrentUser()))!.valueOrNull!;
    expect(user.role, UserRole.producer);
    expect(user.name, 'Ana Souza');

    expect(find.text('Perfil da propriedade'), findsOneWidget);
    await next('Fazenda Boa Vista');
    await next();
    expect(find.text('Obrigatório'), findsOneWidget, reason: 'the state is required');
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AC').last);
    await tester.pumpAndSettle();
    await next();
    await next('Sorriso');
    await next('1200');
    await next();
    await next('65 99999-0000');
    expect(find.text('ana@fazenda.com'), findsOneWidget, reason: 'the contact e-mail starts as the account e-mail');
    await tester.tap(find.text('Salvar'));
    await settle();

    expect(find.text('Minhas ofertas'), findsWidgets);
    final producer = (await tester.runAsync(() => deps.getProducerForUser(user)))!.valueOrNull!;
    expect(producer.farmName, 'Fazenda Boa Vista');
    expect(producer.state, 'AC');
    expect(producer.city, 'Sorriso');
    expect(producer.areaHectares, 1200);
    expect(producer.phone, '65 99999-0000');
  });

  testWidgets('a producer publishes an offer one field per step', (tester) async {
    final app = (await tester.runAsync(TestApp.create))!;
    addTearDown(() => tester.runAsync(app.close));
    final (user, _) = (await tester.runAsync(app.producer))!;

    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    Future<void> next([String? text]) async {
      if (text != null) await tester.enterText(find.byType(TextFormField), text);
      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(SojaVitrineApp(deps: app.deps));
    await settle();
    await tester.tap(find.text('Nova oferta'));
    await settle();

    expect(find.text('Fotos'), findsOneWidget);
    await next();
    await next();
    expect(find.text('Título é obrigatório.'), findsOneWidget);
    await next('Soja do wizard');
    await next();
    await next('135,50');
    await next();
    await next('500');
    await next();
    await next();
    for (var i = 0; i < 4; i++) {
      await next();
    }
    await tester.tap(find.text('Convencional'));
    await tester.pump();
    await next();
    await next();
    await next('2025/26');
    expect(find.text('Etapa 16 de 16'), findsOneWidget);
    await tester.tap(find.text('Salvar'));
    await settle();

    expect(find.byType(Wizard), findsNothing);
    final offers = (await tester.runAsync(() => app.deps.getMyOffers(user)))!.valueOrNull!;
    expect(offers.single.title, 'Soja do wizard');
    expect(offers.single.priceCents, 13550);
    expect(offers.single.availableVolume, 500);
    expect(offers.single.isGmo, isFalse);
    expect(offers.single.harvest, '2025/26');
  });
}
