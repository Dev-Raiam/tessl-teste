import 'package:flutter_test/flutter_test.dart';
import 'package:sojavitrine/core/error/failures.dart';
import 'package:sojavitrine/features/auth/domain/entities/user.dart';
import 'package:sojavitrine/features/producer/domain/entities/producer.dart';

import '../helpers.dart';

void main() {
  late TestApp app;

  setUp(() async => app = await TestApp.create());
  tearDown(() => app.close());

  test('registers, keeps the session, logs out and logs back in', () async {
    final registered = await app.deps.registerUser(name: 'Ana', email: ' Ana@Fazenda.com ', password: 'segredo', role: UserRole.producer);
    expect(registered.valueOrNull!.email, 'ana@fazenda.com');
    expect((await app.deps.getCurrentUser()).valueOrNull?.id, registered.valueOrNull!.id);

    await app.deps.logoutUser();
    expect((await app.deps.getCurrentUser()).valueOrNull, isNull);

    final login = await app.deps.loginUser(email: 'ana@fazenda.com', password: 'segredo');
    expect(login.valueOrNull!.role, UserRole.producer);
  });

  test('rejects duplicate e-mails, wrong passwords and invalid input', () async {
    await app.deps.registerUser(name: 'Ana', email: 'ana@fazenda.com', password: 'segredo', role: UserRole.buyer);
    final duplicate = await app.deps.registerUser(name: 'Outra', email: 'ana@fazenda.com', password: 'segredo', role: UserRole.buyer);
    expect(duplicate.failureOrNull, isA<AuthFailure>());

    expect((await app.deps.loginUser(email: 'ana@fazenda.com', password: 'errada')).failureOrNull, isA<AuthFailure>());

    final invalid = await app.deps.registerUser(name: '', email: 'x', password: '1', role: UserRole.buyer);
    expect((invalid.failureOrNull! as ValidationFailure).fieldErrors.keys, containsAll(['name', 'email', 'password']));
  });

  test('passwords are stored hashed', () async {
    await app.deps.registerUser(name: 'Ana', email: 'ana@fazenda.com', password: 'segredo', role: UserRole.buyer);
    final rows = await app.deps.database.query('users');
    expect(rows.single['password_hash'], isNot(contains('segredo')));
  });

  test('only producers save a property profile, and only their own', () async {
    final buyer = await app.user(UserRole.buyer);
    final asBuyer = await app.deps.saveProducerProfile(buyer, Producer(userId: buyer.id, farmName: 'X', state: 'MT', city: 'Sorriso'));
    expect(asBuyer.failureOrNull, isA<PermissionFailure>());

    final producer = await app.user(UserRole.producer);
    final forOther = await app.deps.saveProducerProfile(producer, Producer(userId: buyer.id, farmName: 'X', state: 'MT', city: 'Sorriso'));
    expect(forOther.failureOrNull, isA<PermissionFailure>());

    final invalid = await app.deps.saveProducerProfile(producer, Producer(userId: producer.id, farmName: '', state: 'XX', city: ''));
    expect((invalid.failureOrNull! as ValidationFailure).fieldErrors.keys, containsAll(['farmName', 'state', 'city']));

    final created = await app.deps.saveProducerProfile(producer, Producer(userId: producer.id, farmName: 'Boa Vista', state: 'MT', city: 'Sorriso'));
    final edited = await app.deps.saveProducerProfile(producer, Producer(userId: producer.id, farmName: 'Boa Vista II', state: 'MT', city: 'Sorriso'));
    expect(edited.valueOrNull!.id, created.valueOrNull!.id);
    expect((await app.deps.getProducerForUser(producer)).valueOrNull!.farmName, 'Boa Vista II');
  });
}
