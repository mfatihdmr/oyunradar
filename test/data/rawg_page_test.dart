import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:oyunradar/data/models/game_models.dart';
import 'package:oyunradar/data/models/rawg_page.dart';

void main() {
  group('RawgPage', () {
    RawgPage<GameSummary> page(
      int pageNumber, {
      int count = 100,
      int size = 20,
      int items = 20,
    }) => RawgPage<GameSummary>(
      results: List.generate(
        items,
        (i) => GameSummary(id: i, slug: 's$i', name: 'G$i'),
      ),
      count: count,
      page: pageNumber,
      pageSize: size,
    );

    test('hasMore stops at the last full page', () {
      expect(page(1).hasMore, isTrue);
      expect(
        page(5).hasMore,
        isFalse,
        reason: '5 * 20 == 100 items already fetched',
      );
    });

    test('local filtering can empty a page without ending pagination', () {
      expect(page(1, items: 0).hasMore, isTrue);
      expect(page(1, items: 0).isEmpty, isTrue);
      expect(page(5, items: 0).hasMore, isFalse);
    });

    test('hasMore is capped so a wrong count cannot loop forever', () {
      expect(page(60, count: 900000).hasMore, isFalse);
      expect(page(59, count: 900000).hasMore, isTrue);
    });

    test('totalPages stays inside the API window', () {
      expect(page(1, count: 95, size: 20).totalPages, 5);
      expect(page(1, count: 0).totalPages, 1);
      expect(page(1, count: 900000).totalPages, RawgPage.maxPages);
    });

    test('merge keeps the newest page metadata', () {
      final merged = RawgPage.merge([page(1), page(2)]);
      expect(merged.results.length, 40);
      expect(merged.page, 2);
      expect(merged.hasMore, isTrue);
    });

    test('parses the envelope RAWG returns', () {
      final decoded =
          jsonDecode('''
      {
        "count": 2,
        "next": "https://api.rawg.io/api/games?key=SECRET&page=2",
        "previous": null,
        "results": [
          {"id": 1, "slug": "one", "name": "One"},
          {"id": 2, "slug": "two", "name": "Two"}
        ]
      }''')
              as Map<String, dynamic>;
      final parsed = RawgPage<GameSummary>.from(
        decoded,
        GameSummary.from,
        page: 1,
      );
      expect(parsed.count, 2);
      expect(parsed.results.map((g) => g.slug), ['one', 'two']);
      expect(parsed.hasMore, isFalse);
    });
  });
}
