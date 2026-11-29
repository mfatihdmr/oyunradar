import 'package:flutter_test/flutter_test.dart';
import 'package:oyunradar/core/config/app_config.dart';

void main() {
  group('AppConfig.apiBaseUrl', () {
    test(
      'ends with a slash so relative request paths keep the /api segment',
      () {
        expect(AppConfig.apiBaseUrl, endsWith('/'));

        final joined = Uri.parse(
          AppConfig.apiBaseUrl,
        ).resolveUri(Uri.parse('games/4545/reviews'));
        expect(joined.path, '/api/games/4545/reviews');
      },
    );

    test('nested paths resolve under the API root', () {
      final joined = Uri.parse(
        AppConfig.apiBaseUrl,
      ).resolveUri(Uri.parse('games'));
      expect(joined.path, '/api/games');
    });
  });

  group('AppConfig.hasBackend', () {
    test('is false when neither a proxy nor a dev key was supplied', () {
      // In tests no --dart-define is set, so the app must report the missing
      // backend instead of firing requests at api.rawg.io without a key.
      expect(AppConfig.proxyBaseUrl, isEmpty);
      expect(AppConfig.rawgApiKey, isEmpty);
      expect(AppConfig.hasBackend, isFalse);
    });

    test('the direct key is only used when no proxy is configured', () {
      expect(AppConfig.directApiKey, isNull);
    });
  });

  group('release safety', () {
    test('default test ad IDs are never treated as production IDs', () {
      expect(AppConfig.usingTestAds, isTrue);
      expect(AppConfig.hasProductionAds, isFalse);
      expect(AppConfig.releaseIssues, isNotEmpty);
    });

    test(
      'web configuration requires HTTPS without credentials or fragments',
      () {
        expect(AppConfig.isHttpsUrl('https://example.com/api'), isTrue);
        expect(AppConfig.isHttpsUrl('http://example.com/api'), isFalse);
        expect(
          AppConfig.isHttpsUrl('https://user:pass@example.com/api'),
          isFalse,
        );
        expect(
          AppConfig.isHttpsUrl('https://example.com/api?key=secret'),
          isFalse,
        );
      },
    );
  });
}
