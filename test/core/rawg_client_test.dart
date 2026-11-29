import 'package:flutter_test/flutter_test.dart';
import 'package:oyunradar/core/config/app_config.dart';
import 'package:oyunradar/core/network/api_exception.dart';
import 'package:oyunradar/core/network/rawg_client.dart';
import 'package:oyunradar/core/network/response_cache.dart';
import 'package:oyunradar/data/rawg_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late RawgClient subject;
  final configured = AppConfig.hasBackend;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues(const {});
    subject = await RawgClient.create(deviceId: 'oyunradar-test');
  });

  setUp(() async {
    await subject.cache.clear();
  });

  test(
    'fresh cache is readable before backend configuration is checked',
    () async {
      subject.cache.put('games', const {'count': 1});

      expect(await subject.getJson('games'), const {'count': 1});
    },
    skip: configured,
  );

  test('stale cache remains available without a configured backend', () async {
    subject.cache.restore(
      'games',
      CacheEntry(
        data: const {'count': 2},
        storedAt: DateTime.now().subtract(const Duration(days: 2)),
        ttl: const Duration(hours: 12),
      ),
    );

    expect(await subject.getJson('games'), const {'count': 2});
  }, skip: configured);

  test(
    'an uncached request reports the missing backend without networking',
    () async {
      await expectLater(
        subject.getJson('games'),
        throwsA(isA<BackendNotConfiguredException>()),
      );
    },
    skip: configured,
  );

  test(
    'repository reads cached game detail before backend configuration',
    () async {
      const slug = 'grand-theft-auto-v';
      subject.cache.put('games/$slug', const {
        'id': 3498,
        'slug': slug,
        'name': 'Grand Theft Auto V',
        'screenshots_count': 0,
        'movies_count': 0,
        'achievements_count': 0,
        'reviews_text_count': 0,
        'additions_count': 0,
      });

      final detail = await RawgRepository(subject).game(slug);

      expect(detail.summary.name, 'Grand Theft Auto V');
    },
    skip: configured,
  );

  test('cache older than the stale limit is not served', () async {
    subject.cache.restore(
      'games',
      CacheEntry(
        data: const {'count': 3},
        storedAt: DateTime.now().subtract(
          AppConfig.maxStaleCacheAge + const Duration(days: 1),
        ),
        ttl: const Duration(hours: 12),
      ),
    );

    await expectLater(
      subject.getJson('games'),
      throwsA(isA<BackendNotConfiguredException>()),
    );
    expect(subject.cache.memory('games'), isNull);
  }, skip: configured);
}
