import 'package:flutter_test/flutter_test.dart';

import '../support/store.dart';

void main() {
  group('settings', () {
    test('falls back to system defaults on a fresh install', () async {
      final store = await openTestStore();
      expect(store.themeMode, 'system');
      expect(store.localeCode, isNull);
      expect(store.lowDataMode, isFalse);
      expect(store.hideMature, isTrue, reason: 'mature content is hidden by default');
    });

    test('records the first launch once', () async {
      final store = await openTestStore();
      expect(store.firstLaunch, isNull);
      await store.ensureFirstLaunch();
      final recorded = store.firstLaunch;
      expect(recorded, isNotNull);

      await store.ensureFirstLaunch();
      expect(
        store.firstLaunch,
        recorded,
        reason: 'must not move on every launch',
      );
    });

    test('clearing the locale falls back to the device language', () async {
      final store = await openTestStore();
      await store.setLocaleCode('tr');
      expect(store.localeCode, 'tr');
      await store.setLocaleCode(null);
      expect(store.localeCode, isNull);
    });
  });

  group('library sets', () {
    test('toggle flips membership in both directions', () async {
      final store = await openTestStore();
      await store.toggleFavourite('elden-ring');
      expect(store.favourites, {'elden-ring'});
      await store.toggleFavourite('elden-ring');
      expect(store.favourites, isEmpty);
    });

    test('sets stay independent and de-duplicated', () async {
      final store = await openTestStore();
      await store.setFavourite('a', true);
      await store.setFavourite('a', true);
      await store.setWishlist('b', true);
      await store.setPlayed('c', true);
      expect(store.favourites, {'a'});
      expect(store.wishlist, {'b'});
      expect(store.played, {'c'});
    });

    test('personal ratings and notes round trip', () async {
      final store = await openTestStore();
      await store.setMyRating('a', 4.5);
      await store.setMyNote('a', '  great pacing  ');
      expect(store.myRatings['a'], 4.5);
      expect(store.myNotes['a'], 'great pacing');

      await store.setMyRating('a', null);
      await store.setMyNote('a', '   ');
      expect(store.myRatings, isEmpty);
      expect(store.myNotes, isEmpty);
    });

    test('notes are truncated instead of bloating preferences', () async {
      final store = await openTestStore();
      await store.setMyNote('a', 'x' * 900);
      expect(store.myNotes['a']!.length, 500);
    });
  });

  group('history and snapshots', () {
    test('newest visit wins and the list is capped', () async {
      final store = await openTestStore();
      for (var i = 0; i < 40; i++) {
        await store.pushHistory({'slug': 'game-$i', 'name': 'Game $i'});
      }
      expect(store.history.length, 30);
      expect(store.history.first, 'game-39');
      expect(store.history, isNot(contains('game-0')));
    });

    test('reopening a game moves it to the top without duplicating', () async {
      final store = await openTestStore();
      await store.pushHistory({'slug': 'a'});
      await store.pushHistory({'slug': 'b'});
      await store.pushHistory({'slug': 'a'});
      expect(store.history, ['a', 'b']);
    });

    test('a snapshot without a slug is ignored', () async {
      final store = await openTestStore();
      await store.putSnapshot({'name': 'no slug'});
      expect(store.snapshots, isEmpty);
    });

    test('snapshot store keeps the most recent 250 games', () async {
      final store = await openTestStore();
      for (var i = 0; i < 260; i++) {
        await store.putSnapshot({'slug': 'g$i', 'name': 'G$i'});
      }
      expect(store.snapshots.length, 250);
      expect(store.snapshotFor('g259'), isNotNull);
      expect(store.snapshotFor('g0'), isNull);
    });

    test('snapshots referenced by library data survive eviction', () async {
      final store = await openTestStore();
      await store.putSnapshot({'slug': 'favourite'});
      await store.setFavourite('favourite', true);
      await store.putSnapshot({'slug': 'rated'});
      await store.setMyRating('rated', 4);
      await store.putSnapshot({'slug': 'history'});
      await store.pushHistory({'slug': 'history'});

      for (var i = 0; i < 260; i++) {
        await store.putSnapshot({'slug': 'g$i'});
      }

      expect(store.snapshotFor('favourite'), isNotNull);
      expect(store.snapshotFor('rated'), isNotNull);
      expect(store.snapshotFor('history'), isNotNull);
      expect(store.snapshots.length, 250);
    });
  });

  group('search history', () {
    test(
      'ignores short terms, is case-insensitive and caps the list',
      () async {
        final store = await openTestStore();
        await store.pushSearchTerm('z');
        expect(store.searchHistory, isEmpty);

        for (final term in ['Zelda', 'Hades', 'zelda']) {
          await store.pushSearchTerm(term);
        }
        expect(store.searchHistory, ['zelda', 'Hades']);

        for (var i = 0; i < 15; i++) {
          await store.pushSearchTerm('term-$i');
        }
        expect(store.searchHistory.length, 12);
        expect(store.searchHistory.first, 'term-14');
      },
    );
  });

  group('library export/import', () {
    test('export captures library data but not device settings', () async {
      final store = await openTestStore();
      await store.setFavourite('a', true);
      await store.setWishlist('b', true);
      await store.setPlayed('c', true);
      await store.setMyRating('a', 4.5);
      await store.setMyNote('a', 'great');
      await store.pushHistory({'slug': 'a', 'name': 'A'});
      await store.setThemeMode('dark');

      final exported = store.exportLibrary();

      expect(exported['app'], 'oyunradar');
      expect(exported['format'], 'library-export');
      expect(exported['favourites'], contains('a'));
      expect(exported['wishlist'], contains('b'));
      expect(exported['played'], contains('c'));
      expect(exported['ratings'], {'a': 4.5});
      expect(exported['notes'], {'a': 'great'});
      expect(exported['history'], ['a']);
      expect(exported.containsKey('themeMode'), isFalse);
    });

    test('import merges into an empty store', () async {
      final source = await openTestStore();
      await source.setFavourite('a', true);
      await source.setMyRating('a', 5);
      await source.pushHistory({'slug': 'a'});
      final exported = Map<String, dynamic>.from(source.exportLibrary());

      final target = await openTestStore();
      expect(await target.importLibrary(exported), isTrue);

      expect(target.favourites, {'a'});
      expect(target.myRatings['a'], 5);
      expect(target.history, ['a']);
    });

    test('import unions sets and keeps existing values on conflict', () async {
      final source = await openTestStore();
      await source.setFavourite('shared', true);
      await source.setFavourite('imported-only', true);
      await source.setMyRating('shared', 1);
      await source.setMyNote('shared', 'from file');
      final exported = Map<String, dynamic>.from(source.exportLibrary());

      final target = await openTestStore();
      await target.setFavourite('shared', true);
      await target.setFavourite('existing-only', true);
      await target.setMyRating('shared', 4);
      await target.setMyNote('shared', 'kept');

      expect(await target.importLibrary(exported), isTrue);

      expect(target.favourites, {'shared', 'existing-only', 'imported-only'});
      expect(
        target.myRatings['shared'],
        1,
        reason: 'the file is an explicit restore, so its values win',
      );
      expect(target.myNotes['shared'], 'from file');
    });

    test('import rejects payloads that are not OyunRadar exports', () async {
      final store = await openTestStore();
      await store.setFavourite('a', true);

      expect(await store.importLibrary({'hello': 'world'}), isFalse);
      expect(await store.importLibrary({'app': 'other', 'format': 'x'}), isFalse);
      expect(store.favourites, {'a'}, reason: 'nothing may change on failure');
    });
  });

  group('resetLibrary', () {
    test('wipes user data but keeps device settings', () async {
      final store = await openTestStore();
      await store.setFavourite('a', true);
      await store.setMyRating('a', 5);
      await store.pushHistory({'slug': 'a'});
      await store.pushSearchTerm('zelda');
      await store.setThemeMode('dark');
      await store.setLowDataMode(true);

      await store.resetLibrary();

      expect(store.favourites, isEmpty);
      expect(store.myRatings, isEmpty);
      expect(store.history, isEmpty);
      expect(store.snapshots, isEmpty);
      expect(store.searchHistory, isEmpty);
      expect(store.themeMode, 'dark');
      expect(store.lowDataMode, isTrue);
    });
  });

  group('corrupt storage', () {
    test('unreadable values fall back to empty instead of crashing', () async {
      final store = await openTestStore({
        'library.favourites': 'not json',
        'library.myRatings': '{"a": "not a number"}',
        'library.history': '{"also":"wrong"}',
      });
      expect(store.favourites, isEmpty);
      expect(store.myRatings, isEmpty);
      expect(store.history, isEmpty);
      expect(store.searchHistory, isEmpty);
    });
  });
}
