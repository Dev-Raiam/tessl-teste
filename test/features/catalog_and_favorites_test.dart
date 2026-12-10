import 'package:flutter_test/flutter_test.dart';
import 'package:sojavitrine/core/error/failures.dart';
import 'package:sojavitrine/features/auth/domain/entities/user.dart';
import 'package:sojavitrine/features/catalog/domain/entities/offer_filter.dart';
import 'package:sojavitrine/features/offers/domain/entities/soy_offer.dart';

import '../helpers.dart';

void main() {
  late TestApp app;

  setUp(() async => app = await TestApp.create());
  tearDown(() => app.close());

  Future<List<String>> titles(OfferFilter filter) async =>
      [for (final item in (await app.deps.searchOffers(filter)).valueOrNull!) item.offer.title];

  Future<void> seed() async {
    final (mt, _) = await app.producer(state: 'MT', city: 'Sorriso', farm: 'Boa Vista');
    final (pr, _) = await app.producer(state: 'PR', city: 'Cascavel', farm: 'Santa Luzia');
    await app.offer(mt, title: 'Barata MT', priceCents: 12000, volume: 5000);
    await app.offer(mt, title: 'Cara MT', priceCents: 15000, volume: 100);
    final hidden = await app.offer(pr, title: 'Convencional PR', priceCents: 16000, volume: 800, isGmo: false);
    await app.offer(pr, title: 'Pausada PR', priceCents: 11000, volume: 50);
    final paused = (await app.deps.searchOffers(const OfferFilter(query: 'pausada'))).valueOrNull!.single;
    await app.deps.setOfferAvailability(pr, paused.id, false);
    expect(hidden.isGmo, isFalse);
  }

  test('the catalog shows offers from every producer with their profile', () async {
    await seed();
    final items = (await app.deps.searchOffers(const OfferFilter())).valueOrNull!;
    expect(items, hasLength(3));
    expect(items.map((i) => i.producer.farmName).toSet(), {'Boa Vista', 'Santa Luzia'});
  });

  test('unavailable offers are hidden by default and flagged when shown', () async {
    await seed();
    expect(await titles(const OfferFilter()), isNot(contains('Pausada PR')));
    final all = (await app.deps.searchOffers(const OfferFilter(onlyAvailable: false, sort: OfferSort.priceAsc))).valueOrNull!;
    expect(all.last.offer.title, 'Pausada PR', reason: 'unavailable offers come after available ones');
    expect(all.last.offer.isAvailable, isFalse);
  });

  test('filters by location, price, volume, seed type and text', () async {
    await seed();
    expect(await titles(const OfferFilter(state: 'PR')), ['Convencional PR']);
    expect(await titles(const OfferFilter(city: 'Sorriso', sort: OfferSort.priceAsc)), ['Barata MT', 'Cara MT']);
    expect(await titles(const OfferFilter(minPriceCents: 13000, maxPriceCents: 15500)), ['Cara MT']);
    expect(await titles(const OfferFilter(minVolume: 700, sort: OfferSort.volumeDesc)), ['Barata MT', 'Convencional PR']);
    expect(await titles(const OfferFilter(isGmo: false)), ['Convencional PR']);
    expect(await titles(const OfferFilter(grade: SoyGrade.type2)), isEmpty);
    expect(await titles(const OfferFilter(query: 'santa')), ['Convencional PR']);
    expect(await titles(const OfferFilter(sort: OfferSort.priceDesc)), ['Convencional PR', 'Cara MT', 'Barata MT']);
  });

  test('locations list the states and cities that have offers', () async {
    await seed();
    expect((await app.deps.getOfferLocations()).valueOrNull, {'MT': ['Sorriso'], 'PR': ['Cascavel']});
  });

  test('producer profile lists all its offers, including unavailable ones', () async {
    await seed();
    final pr = (await app.deps.searchOffers(const OfferFilter(state: 'PR'))).valueOrNull!.single.producer;
    final offers = (await app.deps.getProducerCatalog(pr.id!)).valueOrNull!;
    expect(offers.map((o) => o.offer.title), unorderedEquals(['Convencional PR', 'Pausada PR']));
  });

  test('buyers add and remove favorites', () async {
    await seed();
    final buyer = await app.user(UserRole.buyer);
    final offers = (await app.deps.searchOffers(const OfferFilter(sort: OfferSort.priceAsc))).valueOrNull!;

    await app.deps.toggleFavorite(buyer, offers[0].id, favorite: true);
    await app.deps.toggleFavorite(buyer, offers[1].id, favorite: true);
    await app.deps.toggleFavorite(buyer, offers[1].id, favorite: true);
    expect((await app.deps.getFavoriteIds(buyer)).valueOrNull, {offers[0].id, offers[1].id});

    await app.deps.toggleFavorite(buyer, offers[0].id, favorite: false);
    final favorites = (await app.deps.getFavoriteOffers(buyer)).valueOrNull!;
    expect(favorites.map((f) => f.id), [offers[1].id]);

    final other = await app.user(UserRole.buyer);
    expect((await app.deps.getFavoriteIds(other)).valueOrNull, isEmpty);
  });

  test('producers cannot save favorites, and deleted offers leave the favorites', () async {
    final (owner, _) = await app.producer();
    final offer = await app.offer(owner);
    expect((await app.deps.toggleFavorite(owner, offer.id!, favorite: true)).failureOrNull, isA<PermissionFailure>());

    final buyer = await app.user(UserRole.buyer);
    await app.deps.toggleFavorite(buyer, offer.id!, favorite: true);
    await app.deps.deleteOffer(owner, offer.id!);
    expect((await app.deps.getFavoriteOffers(buyer)).valueOrNull, isEmpty);
  });
}
