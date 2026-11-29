import 'package:flutter_test/flutter_test.dart';
import 'package:oyunradar/data/models/media_models.dart';

void main() {
  test('the default review query targets the first catalogue page', () {
    const query = ReviewQuery();
    expect(query.page, 1);
    expect(query.hasFilters, isFalse);
    expect(query.location, '/reviews');
  });

  test('valid route parameters become typed review filters', () {
    final query = ReviewQuery.fromQueryParameters(const {
      'game': '3498',
      'platform': '4',
      'developer': '123',
      'publisher': '456',
      'page': '3',
    });

    expect(query.game, 3498);
    expect(query.platform, 4);
    expect(query.developer, 123);
    expect(query.publisher, 456);
    expect(query.page, 3);
    expect(query.hasFilters, isTrue);
    expect(query.toQueryParameters(), const {
      'game': '3498',
      'platform': '4',
      'developer': '123',
      'publisher': '456',
      'page': '3',
    });
  });

  test('invalid route parameters are discarded safely', () {
    final query = ReviewQuery.fromQueryParameters(const {
      'game': '0',
      'platform': '-1',
      'developer': 'abc',
      'publisher': '',
      'page': '0',
    });

    expect(query.game, isNull);
    expect(query.platform, isNull);
    expect(query.developer, isNull);
    expect(query.publisher, isNull);
    expect(query.page, 1);
    expect(query.location, '/reviews');
  });

  test('changing platform preserves game and publisher filters', () {
    const initial = ReviewQuery(game: 3498, publisher: 456, platform: 4);
    final allPlatforms = initial.copyWith(clearPlatform: true);
    final playStation = allPlatforms.copyWith(platform: 187, page: 2);

    expect(allPlatforms.game, 3498);
    expect(allPlatforms.publisher, 456);
    expect(allPlatforms.platform, isNull);
    expect(playStation.platform, 187);
    expect(playStation.page, 2);
    expect(initial.platform, 4, reason: 'the source query stays immutable');
  });

  test('equal review queries share provider identity', () {
    const first = ReviewQuery(game: 3498, platform: 4, page: 2);
    const second = ReviewQuery(game: 3498, platform: 4, page: 2);

    expect(first, second);
    expect(first.hashCode, second.hashCode);
    expect(first.copyWith(page: 3), isNot(first));
  });
}
