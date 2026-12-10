import 'package:flutter_test/flutter_test.dart';
import 'package:sojavitrine/core/error/failures.dart';
import 'package:sojavitrine/features/auth/domain/entities/user.dart';
import 'package:sojavitrine/features/offers/domain/entities/product_image.dart';

import '../helpers.dart';

void main() {
  late TestApp app;

  setUp(() async => app = await TestApp.create());
  tearDown(() => app.close());

  test('a producer with a property profile creates an offer linked to it', () async {
    final (user, producer) = await app.producer();
    final result = await app.deps.createOffer(user, draft(images: ['/picked/a.jpg', '/picked/b.jpg']));

    final offer = result.valueOrNull!;
    expect(offer.producerId, producer.id);
    expect(offer.isAvailable, isTrue);
    expect(offer.images.map((i) => i.filePath), ['/stored/${offer.id}/0.jpg', '/stored/${offer.id}/1.jpg']);
  });

  test('buyers cannot create offers', () async {
    final buyer = await app.user(UserRole.buyer);
    final result = await app.deps.createOffer(buyer, draft());
    expect(result.failureOrNull, isA<PermissionFailure>());
  });

  test('a producer must create the property profile before offering', () async {
    final producer = await app.user(UserRole.producer);
    final result = await app.deps.createOffer(producer, draft());
    expect(result.failureOrNull, isA<PermissionFailure>());
  });

  test('invalid offers are rejected before saving', () async {
    final (user, _) = await app.producer();
    final result = await app.deps.createOffer(user, draft(priceCents: 0));
    expect(result.failureOrNull, isA<ValidationFailure>());
    expect((await app.deps.getMyOffers(user)).valueOrNull, isEmpty);
  });

  test('producers cannot edit, delete or change availability of offers from others', () async {
    final (owner, _) = await app.producer();
    final (other, _) = await app.producer(farm: 'Outra');
    final offer = await app.offer(owner);

    expect((await app.deps.updateOffer(other, offer)).failureOrNull, isA<PermissionFailure>());
    expect((await app.deps.deleteOffer(other, offer.id!)).failureOrNull, isA<PermissionFailure>());
    expect((await app.deps.setOfferAvailability(other, offer.id!, false)).failureOrNull, isA<PermissionFailure>());
    expect((await app.deps.getOwnOffer(other, offer.id!)).failureOrNull, isA<PermissionFailure>());

    final buyer = await app.user(UserRole.buyer);
    expect((await app.deps.deleteOffer(buyer, offer.id!)).failureOrNull, isA<PermissionFailure>());

    expect((await app.deps.getCatalogOffer(offer.id!)).valueOrNull?.offer.isAvailable, isTrue);
  });

  test('the owner edits, changes availability and deletes the offer', () async {
    final (owner, _) = await app.producer();
    final offer = await app.offer(owner, images: ['/picked/a.jpg', '/picked/b.jpg']);

    final kept = offer.images.last;
    final updated = await app.deps.updateOffer(
      owner,
      offer.copyWith(images: [kept, const ProductImage(filePath: '/picked/c.jpg')]),
    );
    expect(updated.isSuccess, isTrue);
    expect(updated.valueOrNull!.images.first.id, kept.id);
    expect(updated.valueOrNull!.images, hasLength(2));
    expect(app.images.deleted, [offer.images.first.filePath]);

    expect((await app.deps.setOfferAvailability(owner, offer.id!, false)).isSuccess, isTrue);
    expect((await app.deps.getOwnOffer(owner, offer.id!)).valueOrNull!.isAvailable, isFalse);

    expect((await app.deps.deleteOffer(owner, offer.id!)).isSuccess, isTrue);
    expect((await app.deps.getMyOffers(owner)).valueOrNull, isEmpty);
    expect(app.images.deletedOffers, [offer.id]);
  });

  test('my offers lists only the producer own offers', () async {
    final (ana, _) = await app.producer();
    final (jose, _) = await app.producer(farm: 'José');
    await app.offer(ana, title: 'Da Ana');
    await app.offer(jose, title: 'Do José');

    final mine = (await app.deps.getMyOffers(ana)).valueOrNull!;
    expect(mine.map((o) => o.title), ['Da Ana']);
  });
}
