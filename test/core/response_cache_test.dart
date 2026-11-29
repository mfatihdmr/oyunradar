import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:oyunradar/core/config/app_config.dart';
import 'package:oyunradar/core/network/response_cache.dart';

/// The cache is a process-wide singleton on purpose. The mock store must be
/// installed exactly once, before the instance is created, otherwise the test
/// and the cache end up reading two different SharedPreferences objects.
late ResponseCache subject;

/// `_persist` is fire-and-forget, so disk assertions need one queue drain.
Future<void> settled() => pumpEventQueue();

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues(const {});
    subject = await ResponseCache.instance();
  });

  test('a written entry is readable from both tiers', () async {
    subject.put('games/1', {'count': 2, 'results': <Object>[]});

    final memory = subject.memory('games/1');
    expect(memory, isNotNull);
    expect(memory!.isFresh, isTrue);
    expect(memory.data['count'], 2);

    await settled();
    final disk = await subject.persisted('games/1');
    expect(disk, isNotNull);
    expect(disk!.data['count'], 2);
    expect(disk.ttl, AppConfig.cacheTtl);
  });

  test('an expired entry is kept but reported as stale', () async {
    subject.put('stale', {'a': 1}, ttl: Duration.zero);
    expect(subject.memory('stale')!.isFresh, isFalse);
    await settled();
    final disk = await subject.persisted('stale');
    expect(
      disk!.isFresh,
      isFalse,
      reason: 'stale data still serves offline mode',
    );
  });

  test('restoring a disk entry preserves its original freshness', () async {
    await subject.clear();
    final storedAt = DateTime.now().subtract(const Duration(days: 2));
    subject.restore(
      'restored',
      CacheEntry(
        data: const {'a': 1},
        storedAt: storedAt,
        ttl: const Duration(hours: 12),
      ),
    );

    expect(subject.memory('restored')!.storedAt, storedAt);
    expect(subject.memory('restored')!.isFresh, isFalse);
    await settled();
    expect(await subject.persisted('restored'), isNull);
  });

  test('remove drops an entry from both tiers', () async {
    subject.put('removable', {'a': 1});
    await settled();
    expect(await subject.persisted('removable'), isNotNull);

    await subject.remove('removable');
    expect(subject.memory('removable'), isNull);
    expect(await subject.persisted('removable'), isNull);
  });

  test('the disk tier stays within its byte budget', () async {
    await subject.clear();
    final blob = 'x' * (850 * 1024);
    final writes = AppConfig.maxDiskCacheBytes ~/ (850 * 1024) + 2;
    for (var i = 0; i < writes; i++) {
      subject.put('large-$i', {'blob': blob});
    }

    await settled();
    expect(subject.diskBytes, lessThanOrEqualTo(AppConfig.maxDiskCacheBytes));
    expect(subject.diskEntries, lessThan(writes));
  });

  test('unknown and corrupt keys resolve to null', () async {
    await subject.clear();
    expect(subject.memory('missing'), isNull);
    expect(await subject.persisted('missing'), isNull);

    subject.put('broken', {'a': 1});
    await settled();
    final prefs = await SharedPreferences.getInstance();
    final keys =
        prefs.getKeys().where((k) => k.startsWith('cache.v1.')).toList();
    expect(keys, hasLength(1));
    await prefs.setString(keys.single, '{{{ not json');
    expect(await subject.persisted('broken'), isNull);
  });

  test('clear() drops memory and disk, and the counter follows', () async {
    subject.put('a', {'x': 1});
    subject.put('b', {'x': 2});
    await settled();
    expect(subject.diskEntries, greaterThanOrEqualTo(2));

    await subject.clear();
    expect(subject.memory('a'), isNull);
    expect(await subject.persisted('a'), isNull);
    expect(subject.diskEntries, 0);
  });

  test('the memory tier stops growing at the configured ceiling', () async {
    await subject.clear();
    for (var i = 0; i < AppConfig.maxCacheEntries + 25; i++) {
      subject.put('key-$i', {'i': i});
    }
    expect(
      subject.memory('key-0'),
      isNull,
      reason: 'the oldest entry is evicted',
    );
    expect(subject.memory('key-${AppConfig.maxCacheEntries + 24}'), isNotNull);
  });

  test(
    'in-flight markers expire so a stuck request cannot block retries',
    () async {
      expect(subject.hasInflight('games/1'), isFalse);
      subject.markInflight('games/1');
      expect(subject.hasInflight('games/1'), isTrue);
      // A marker older than the window must not block a retry forever.
      subject.clearInflight('games/1');
      subject.markInflight('games/1');
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(
        subject.hasInflight(
          'games/1',
          within: const Duration(milliseconds: 10),
        ),
        isFalse,
      );
      subject.clearInflight('games/1');
      expect(subject.hasInflight('games/1'), isFalse);
    },
  );
}
