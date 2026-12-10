import 'package:sqflite/sqflite.dart';

import '../core/database/schema.dart';
import '../features/auth/data/datasources/password_hasher.dart';

/// Dados de exemplo gravados na primeira execução, para o catálogo não abrir vazio.
/// Contas: `produtor@sojavitrine.app` e `comprador@sojavitrine.app`, senha `soja123`.
abstract final class SeedData {
  static const demoPassword = 'soja123';

  static Future<void> insertIfEmpty(Database db) async {
    final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM ${DatabaseSchema.users}'));
    if ((count ?? 0) > 0) return;

    final hasher = PasswordHasher();
    final now = DateTime.now();
    await db.transaction((txn) async {
      Future<int> user(String name, String email, String role) {
        final salt = hasher.newSalt();
        return txn.insert(DatabaseSchema.users, {
          'name': name,
          'email': email,
          'password_hash': hasher.hash(demoPassword, salt),
          'password_salt': salt,
          'role': role,
          'created_at': now.millisecondsSinceEpoch,
        });
      }

      Future<int> producer(int userId, String farm, String state, String city, double area, String description, String phone) =>
          txn.insert(DatabaseSchema.producers, {
            'user_id': userId,
            'farm_name': farm,
            'description': description,
            'state': state,
            'city': city,
            'phone': phone,
            'email': '',
            'area_hectares': area,
            'created_at': now.millisecondsSinceEpoch,
          });

      var age = 0;
      Future<void> offer(int producerId, Map<String, Object?> values) {
        age++;
        final at = now.subtract(Duration(hours: age * 7)).millisecondsSinceEpoch;
        return txn.insert(DatabaseSchema.offers, {
          'producer_id': producerId,
          'unit': 'sack60kg',
          'volume_unit': 'sack60kg',
          'harvest': '2025/26',
          'grade': 'type1',
          'is_gmo': 1,
          'is_available': 1,
          'created_at': at,
          'updated_at': at,
          ...values,
        });
      }

      final ana = await user('Ana Ribeiro', 'produtor@sojavitrine.app', 'producer');
      final jose = await user('José Moreira', 'jose@sojavitrine.app', 'producer');
      final carla = await user('Carla Tanaka', 'carla@sojavitrine.app', 'producer');
      await user('Comprador Demo', 'comprador@sojavitrine.app', 'buyer');

      final boaVista = await producer(ana, 'Fazenda Boa Vista', 'MT', 'Sorriso', 1850,
          'Propriedade familiar com plantio direto e rotação soja e milho desde 1998.', '(66) 99999-0101');
      final santaLuzia = await producer(jose, 'Sítio Santa Luzia', 'PR', 'Cascavel', 420,
          'Produção de soja convencional com manejo integrado de pragas.', '(45) 98888-0202');
      final cerrado = await producer(carla, 'Agropecuária Cerrado Verde', 'GO', 'Rio Verde', 3200,
          'Grãos armazenados em silos próprios com controle de umidade e temperatura.', '(64) 97777-0303');

      await offer(boaVista, {
        'title': 'Soja em grão safra 2025/26',
        'description': 'Lote padrão exportação, colhido em fevereiro, armazenado em silo próprio.',
        'price_cents': 13450,
        'available_volume': 12000,
        'moisture': 13.5, 'impurities': 0.8, 'damaged_grains': 2.5, 'green_grains': 1.2,
        'certifications': 'RTRS',
        'production_info': 'Plantio direto, cultivar de ciclo médio, produtividade de 64 sc/ha.',
      });
      await offer(boaVista, {
        'title': 'Soja disponível para retirada imediata',
        'description': 'Volume pronto para carregamento na fazenda.',
        'price_cents': 13200,
        'available_volume': 3500,
        'moisture': 14, 'impurities': 1, 'damaged_grains': 3.8, 'green_grains': 2,
        'grade': 'type2',
        'production_info': 'Colheita mecanizada, secagem em secador próprio.',
      });
      await offer(santaLuzia, {
        'title': 'Soja convencional não transgênica',
        'description': 'Ideal para indústria de alimentos e mercados que exigem soja convencional.',
        'price_cents': 15800,
        'available_volume': 2200,
        'is_gmo': 0,
        'moisture': 12.8, 'impurities': 0.5, 'damaged_grains': 1.5, 'green_grains': 0.8,
        'certifications': 'Soja livre de OGM (laudo por lote)',
        'production_info': 'Sementes convencionais, segregação total na colheita e armazenagem.',
      });
      await offer(santaLuzia, {
        'title': 'Soja safrinha em tonelada',
        'description': 'Venda por tonelada, retirada em armazém da cooperativa.',
        'price_cents': 224000,
        'unit': 'ton',
        'available_volume': 180,
        'volume_unit': 'ton',
        'harvest': '2024/25',
        'moisture': 14, 'impurities': 1, 'damaged_grains': 4, 'green_grains': 3,
        'grade': 'type2',
        'is_available': 0,
      });
      await offer(cerrado, {
        'title': 'Soja de alta proteína',
        'description': 'Lote com teor de proteína acima de 38%, laudo disponível.',
        'price_cents': 14100,
        'available_volume': 25000,
        'moisture': 13, 'impurities': 0.7, 'damaged_grains': 2, 'green_grains': 1,
        'certifications': 'ISO 22000 no armazém',
        'production_info': 'Irrigação por pivô central em parte da área, colheita em março.',
      });
      await offer(cerrado, {
        'title': 'Soja fora de padrão para ração',
        'description': 'Grãos com avaria acima do padrão, indicados para ração animal.',
        'price_cents': 10900,
        'available_volume': 6000,
        'moisture': 14, 'impurities': 2.5, 'damaged_grains': 9, 'green_grains': 6,
        'grade': 'outOfStandard',
      });
    });
  }
}
