import 'package:flutter_test/flutter_test.dart';
import 'package:oyunradar/data/models/game_query.dart';
import 'package:oyunradar/state/list_target.dart';

void main() {
  group('ListTarget query mapping', () {
    test('a genre id becomes a server-side filter', () {
      final target = const ListTarget(kind: EntityKind.genre, id: 83, name: 'RPG');
      expect(target.query.genres, [83]);
      expect(target.query.ordering, GameOrdering.rating);
      expect(target.title, 'RPG');
    });

    test('tags filter by slug, not by id', () {
      final target = const ListTarget(kind: EntityKind.tag, slug: 'open-world');
      expect(target.query.tags, ['open-world']);
      expect(target.query.platforms, isEmpty);
      expect(target.entityKey, 'open-world');
    });

    test('a console family filters with parent_platforms', () {
      final target = const ListTarget(kind: EntityKind.family, id: 2, name: 'PlayStation');
      expect(target.query.parentPlatforms, [2]);
      expect(target.query.platforms, isEmpty);
      expect(target.query.toQueryMap()['parent_platforms'], '2');
      expect(target.entityKey, '2');
      expect(
        ListTarget.fromQueryParameters(target.queryParameters).kind,
        EntityKind.family,
      );
    });

    test('stores sort by popularity because ratings are meaningless there', () {
      expect(
        const ListTarget(kind: EntityKind.store, id: 5).query.ordering,
        GameOrdering.added,
      );
    });

    test('an empty search falls back to rating order', () {
      expect(
        const ListTarget(kind: EntityKind.search, term: '').query.ordering,
        GameOrdering.rating,
      );
      final withTerm = const ListTarget(kind: EntityKind.search, term: 'hollow');
      expect(withTerm.query.ordering, GameOrdering.matches);
      expect(withTerm.query.toQueryMap()['search'], 'hollow');
    });

    test('a known section id reuses the home shelf query', () {
      final target = const ListTarget(kind: EntityKind.section, sectionId: 'mobile');
      expect(target.query.platforms, [21, 3]);
      expect(target.query.minVotes, 20);
      expect(target.query.hasLocalRefinement, isTrue);
    });

    test('an unknown section id degrades to the full catalogue', () {
      final target = const ListTarget(kind: EntityKind.section, sectionId: 'nope');
      expect(target.query.toQueryMap()['ordering'], GameOrdering.rating.value);
      expect(target.query.activeFilterCount, 0);
    });
  });

  group('deep links', () {
    test('query parameters round trip', () {
      const original = ListTarget(
        kind: EntityKind.platform,
        id: 187,
        name: 'PS5',
        slug: 'playstation5',
      );
      final restored = ListTarget.fromQueryParameters(original.queryParameters);
      expect(restored.kind, EntityKind.platform);
      expect(restored.id, 187);
      expect(restored.name, 'PS5');
      expect(restored.slug, 'playstation5');
      expect(restored.location, original.location);
    });

    test('an unknown kind falls back to search instead of a broken screen', () {
      final restored = ListTarget.fromQueryParameters({'kind': 'wat', 'term': 'x'});
      expect(restored.kind, EntityKind.search);
    });

    test('location escapes reserved characters and survives decoding', () {
      const original = ListTarget(
        kind: EntityKind.search,
        term: 'ratchet & clank',
        name: 'Sıfır ı ı',
      );
      final location = original.location;
      expect(location, startsWith('/games?'));
      final decoded = ListTarget.fromQueryParameters(Uri.parse(location).queryParameters);
      expect(decoded.term, 'ratchet & clank');
      expect(decoded.name, 'Sıfır ı ı');
    });

    test('empty optional parameters are omitted', () {
      final params = const ListTarget(kind: EntityKind.search).queryParameters;
      expect(params.keys, ['kind']);
    });
  });
}
