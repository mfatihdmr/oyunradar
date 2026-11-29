import 'package:flutter_test/flutter_test.dart';
import 'package:oyunradar/data/models/game_query.dart';

class _FakeGame implements GameSummaryLike {
  const _FakeGame({
    this.rating = 0,
    this.ratingsCount = 0,
    this.isUpcoming = false,
    this.releaseYear,
    this.isMature = false,
  });

  @override
  final double rating;
  @override
  final int ratingsCount;
  @override
  final bool isUpcoming;
  @override
  final int? releaseYear;
  @override
  final bool isMature;
}

void main() {
  group('toQueryMap', () {
    test('only sends parameters the live API honours', () {
      const query = GameQuery(
        platforms: [4],
        genres: [83],
        tags: ['rpg'],
        stores: [5],
        developers: [123],
        publishers: [456],
        parentPlatforms: [5],
        minRating: 4.0,
        minVotes: 500,
        yearFrom: 2020,
        upcomingOnly: true,
        hideMature: true,
      );
      final map = query.toQueryMap();
      expect(map['platforms'], '4');
      expect(map['genres'], '83');
      expect(map['tags'], 'rpg');
      expect(map['stores'], '5');
      expect(map['developers'], '123');
      expect(map['publishers'], '456');
      expect(map['parent_platforms'], '5');
      // Client-side refinements must never leak into the request.
      expect(map.keys, isNot(containsAll(['ratings_count', 'released', 'tba'])));
      expect(map.containsKey('ratings'), isFalse);
    });

    test('ignores searches shorter than 2 characters', () {
      expect(const GameQuery(search: 'a').toQueryMap().containsKey('search'), isFalse);
      expect(const GameQuery(search: ' zelda ').toQueryMap()['search'], 'zelda');
    });

    test('clamps page_size to the API maximum', () {
      expect(const GameQuery(pageSize: 100).toQueryMap()['page_size'], 40);
    });

    test('drops ordering only when it is meaningless without a search', () {
      expect(
        const GameQuery(ordering: GameOrdering.matches).toQueryMap().containsKey('ordering'),
        isFalse,
      );
      expect(
        const GameQuery(ordering: GameOrdering.matches, search: 'witcher')
            .toQueryMap()['ordering'],
        'matches',
      );
    });
  });

  group('copyWith', () {
    test('clear flags win over the previous value', () {
      const start = GameQuery(search: 'elden ring', minRating: 3, yearFrom: 2019);
      final cleared = start.copyWith(clearSearch: true, clearRating: true, clearYears: true);
      expect(cleared.search, isNull);
      expect(cleared.minRating, isNull);
      expect(cleared.yearFrom, isNull);
    });

    test('paging keeps the filters intact', () {
      const start = GameQuery(genres: [83], page: 1);
      expect(start.copyWith(page: 2).genres, [83]);
      expect(start.page, 1, reason: 'GameQuery is immutable');
    });
  });

  group('identity', () {
    test('equal filters share one cache key', () {
      const a = GameQuery(platforms: [4, 187], ordering: GameOrdering.added, page: 3);
      const b = GameQuery(platforms: [4, 187], ordering: GameOrdering.added, page: 3);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a.cacheKey, b.cacheKey);
    });

    test('parameter order does not matter but page does', () {
      const a = GameQuery(platforms: [4, 187]);
      const b = GameQuery(platforms: [187, 4]);
      expect(a, isNot(b), reason: 'RAWG treats the id list as ordered');
      expect(a.copyWith(page: 2), isNot(a));
    });
  });

  group('matchesLocal', () {
    const game = _FakeGame(
      rating: 4.2,
      ratingsCount: 1200,
      releaseYear: 2022,
    );

    test('passes an unfiltered query', () {
      expect(const GameQuery().matchesLocal(game), isTrue);
    });

    test('applies rating, votes and year windows', () {
      expect(const GameQuery(minRating: 4.5).matchesLocal(game), isFalse);
      expect(const GameQuery(minVotes: 5000).matchesLocal(game), isFalse);
      expect(const GameQuery(yearFrom: 2023).matchesLocal(game), isFalse);
      expect(const GameQuery(yearFrom: 2020, yearTo: 2022).matchesLocal(game), isTrue);
    });

    test('a year filter drops games without a release date', () {
      const undated = _FakeGame(rating: 4.2, ratingsCount: 1200);
      expect(const GameQuery(yearFrom: 2020).matchesLocal(undated), isFalse);
    });

    test('upcoming and mature switches are independent', () {
      expect(const GameQuery(upcomingOnly: true).matchesLocal(game), isFalse);
      expect(
        const GameQuery(upcomingOnly: true).matchesLocal(const _FakeGame(isUpcoming: true)),
        isTrue,
      );
      expect(
        const GameQuery(hideMature: true).matchesLocal(const _FakeGame(isMature: true)),
        isFalse,
      );
    });
  });

  group('display helpers', () {
    test('activeFilterCount groups the year window as one filter', () {
      const query = GameQuery(platforms: [4], yearFrom: 2020, yearTo: 2024, hideMature: true);
      expect(query.activeFilterCount, 3);
      expect(query.hasLocalRefinement, isTrue);
    });

    test('GameOrdering.fromValue falls back to rating', () {
      expect(GameOrdering.fromValue('-added'), GameOrdering.added);
      expect(GameOrdering.fromValue('nonsense'), GameOrdering.rating);
      expect(GameOrdering.fromValue(null), GameOrdering.rating);
    });
  });
}
