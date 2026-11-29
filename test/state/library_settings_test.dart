import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oyunradar/data/models/game_models.dart';
import 'package:oyunradar/state/library.dart';
import 'package:oyunradar/state/providers.dart';

import '../support/store.dart';

GameSummary game(int id, {String? slug, double rating = 0}) => GameSummary(
  id: id,
  slug: slug ?? 'game-$id',
  name: 'Game $id',
  rating: rating,
);

Future<ProviderContainer> container() async {
  final store = await openTestStore();
  final container = ProviderContainer(
    overrides: [localStoreProvider.overrideWithValue(store)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('the library starts empty on a fresh device', () async {
    final c = await container();
    final state = c.read(libraryProvider);
    expect(state.favourites, isEmpty);
    expect(state.savedCount, 0);
    expect(state.of(LibraryTab.liked), isEmpty);
  });

  test('liking a game stores it and its offline snapshot', () async {
    final c = await container();
    final added = await c
        .read(libraryProvider.notifier)
        .toggleLiked(game(1, slug: 'elden-ring'));
    expect(added, isTrue);

    var state = c.read(libraryProvider);
    expect(state.isLiked('elden-ring'), isTrue);
    expect(state.savedCount, 1);
    expect(state.of(LibraryTab.liked).single.name, 'Game 1');

    final again = await c
        .read(libraryProvider.notifier)
        .toggleLiked(game(1, slug: 'elden-ring'));
    expect(again, isFalse);
    state = c.read(libraryProvider);
    expect(state.isLiked('elden-ring'), isFalse);
  });

  test('the three lists stay separate', () async {
    final c = await container();
    final controller = c.read(libraryProvider.notifier);
    await controller.toggleLiked(game(1, slug: 'a'));
    await controller.toggleWishlist(game(2, slug: 'b'));
    await controller.togglePlayed(game(3, slug: 'c'));

    final state = c.read(libraryProvider);
    expect(state.favourites, {'a'});
    expect(state.wishlist, {'b'});
    expect(state.played, {'c'});
    expect(state.savedCount, 3);
  });

  test('ratings and notes are readable per slug', () async {
    final c = await container();
    final controller = c.read(libraryProvider.notifier);
    await controller.setRating(game(1, slug: 'a'), 4.5);
    await controller.setNote(game(1, slug: 'a'), 'finished it in 30h');

    var state = c.read(libraryProvider);
    expect(state.ratingFor('a'), 4.5);
    expect(state.noteFor('a'), 'finished it in 30h');

    await controller.setRating(game(1, slug: 'a'), null);
    await controller.setNote(game(1, slug: 'a'), '  ');
    state = c.read(libraryProvider);
    expect(state.ratingFor('a'), isNull);
    expect(state.noteFor('a'), isNull);
  });

  test('opening a detail screen records history once, newest first', () async {
    final c = await container();
    final controller = c.read(libraryProvider.notifier);
    await controller.didOpen(game(1, slug: 'a'));
    await controller.didOpen(game(2, slug: 'b'));
    await controller.didOpen(game(1, slug: 'a'));

    final state = c.read(libraryProvider);
    expect(state.historySlugs, ['a', 'b']);
    expect(state.of(LibraryTab.history).map((g) => g.slug), ['a', 'b']);
  });

  test('clearHistory empties the trail but keeps favourites', () async {
    final c = await container();
    final controller = c.read(libraryProvider.notifier);
    await controller.toggleLiked(game(1, slug: 'a'));
    await controller.didOpen(game(2, slug: 'b'));

    await controller.clearHistory();
    final state = c.read(libraryProvider);
    expect(state.historySlugs, isEmpty);
    expect(state.isLiked('a'), isTrue);
  });

  test('resetLibrary wipes everything the user created', () async {
    final c = await container();
    final controller = c.read(libraryProvider.notifier);
    await controller.toggleLiked(game(1, slug: 'a'));
    await controller.setRating(game(1, slug: 'a'), 5);
    await controller.didOpen(game(2, slug: 'b'));

    await controller.resetLibrary();
    final state = c.read(libraryProvider);
    expect(state.favourites, isEmpty);
    expect(state.ratings, isEmpty);
    expect(state.historySlugs, isEmpty);
    expect(state.games, isEmpty);
  });

  test('the tab badge only counts favourites', () async {
    final c = await container();
    final controller = c.read(libraryProvider.notifier);
    await controller.toggleLiked(game(1, slug: 'a'));
    await controller.toggleWishlist(game(2, slug: 'b'));
    expect(c.read(libraryBadgeProvider), 1);
  });

  test('settings mirror the store and drive the ads switch', () async {
    final store = await openTestStore();
    final c = ProviderContainer(
      overrides: [localStoreProvider.overrideWithValue(store)],
    );
    addTearDown(c.dispose);

    expect(c.read(settingsControllerProvider).adsVisible, isTrue);

    await c
        .read(settingsControllerProvider.notifier)
        .grantAdFree(const Duration(days: 3));
    expect(c.read(settingsControllerProvider).adsVisible, isFalse);
    expect(store.premiumActive, isTrue);

    await c.read(settingsControllerProvider.notifier).setAdsEnabled(false);
    expect(c.read(adsVisibleProvider), isFalse);
  });

  test('an ad-free entitlement expires without restarting the app', () async {
    final store = await openTestStore();
    await store.grantPremium(const Duration(milliseconds: 80));
    final c = ProviderContainer(
      overrides: [localStoreProvider.overrideWithValue(store)],
    );
    addTearDown(c.dispose);

    expect(c.read(settingsControllerProvider).premiumActive, isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 140));
    expect(c.read(settingsControllerProvider).premiumActive, isFalse);
    expect(c.read(adsVisibleProvider), isTrue);
  });

  test('theme and language choices are persisted', () async {
    final store = await openTestStore();
    final c = ProviderContainer(
      overrides: [localStoreProvider.overrideWithValue(store)],
    );
    addTearDown(c.dispose);
    final controller = c.read(settingsControllerProvider.notifier);

    await controller.setThemeMode(ThemeMode.dark);
    await controller.setLocale(const Locale('tr'));
    expect(store.themeMode, 'dark');
    expect(store.localeCode, 'tr');
    expect(c.read(settingsControllerProvider).themeMode, ThemeMode.dark);
    expect(c.read(settingsControllerProvider).locale, const Locale('tr'));

    await controller.setLocale(null);
    expect(c.read(settingsControllerProvider).locale, isNull);
  });

  test('low-data mode picks the smallest image tier', () async {
    const full = AppSettings();
    expect(full.imageWidth, 640);
    expect(const AppSettings(highResImages: true).imageWidth, 1280);
    expect(
      const AppSettings(lowData: true, highResImages: true).imageWidth,
      200,
      reason: 'low-data wins over high-res',
    );
  });
}
