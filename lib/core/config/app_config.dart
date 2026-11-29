/// App configuration.
///
/// The raw RAWG key is never baked into the shipped APK: release builds always
/// talk to the proxy (RAWG_BASE_URL). Passing the key directly is for local
/// development only.
///
/// Example build:
///   flutter build appbundle --release \
///     --dart-define=RAWG_BASE_URL=`https://<worker>.<account>.workers.dev/api` \
///     --dart-define=RAWG_PROXY_TOKEN=... \
///     --dart-define=ADMOB_APP_ID=ca-app-pub-... \
///     --dart-define=ADMOB_BANNER=ca-app-pub-.../... \
///     --dart-define=ADMOB_INLINE=ca-app-pub-.../...
library;

import 'package:flutter/foundation.dart';

class AppConfig {
  const AppConfig._();

  static const String appName = 'OyunRadar';
  static const String appVersion = '1.0.0';

  /// Release builds use the HTTPS proxy; a direct key is for development only.
  static const String proxyBaseUrl = String.fromEnvironment('RAWG_BASE_URL');
  static const String proxyToken = String.fromEnvironment('RAWG_PROXY_TOKEN');
  static const String rawgApiKey = String.fromEnvironment('RAWG_API_KEY');

  static const String rawgHost = 'https://api.rawg.io/api';
  static const String mediaHost = 'https://media.rawg.io';

  /// Requests can only be made when a proxy URL or a dev key is present.
  static bool get hasBackend =>
      proxyBaseUrl.isNotEmpty || rawgApiKey.isNotEmpty;

  static bool get usesProxy => proxyBaseUrl.isNotEmpty;

  static String get apiBaseUrl {
    final base = proxyBaseUrl.isNotEmpty ? proxyBaseUrl : rawgHost;
    // Every request path is relative ('games', 'games/4545/reviews'), and Dio
    // joins those with Uri.resolve: a base without a trailing slash loses its
    // last segment, turning /api/games into /games and failing with 404.
    return base.endsWith('/') ? base : '$base/';
  }

  /// The key is a Worker secret; the client never sends it upstream.
  static String? get directApiKey =>
      proxyBaseUrl.isEmpty && rawgApiKey.isNotEmpty ? rawgApiKey : null;

  /// Quota-friendly policy: a RAWG key allows ~20 requests/min and 1000/day.
  static const Duration minRequestGap = Duration(milliseconds: 320);
  static const Duration cacheTtl = Duration(hours: 12);
  static const Duration shortCacheTtl = Duration(minutes: 20);
  static const Duration persistentCacheTtl = Duration(days: 7);
  static const Duration maxStaleCacheAge = Duration(days: 30);
  static const int maxCacheEntries = 220;
  static const int maxDiskCacheEntries = 400;
  static const int maxDiskCacheBytes = 16 * 1024 * 1024;

  static const Duration requestTimeout = Duration(seconds: 15);
  static const Duration connectTimeout = Duration(seconds: 10);
  static const int maxRetries = 2;

  static const int pageSize = 20;
  static const int maxPages = 50;

  static const bool adsEnabledByDefault = true;
  static bool get adsSupported => !kIsWeb;

  /// AdMob ids. Real ids must be supplied via --dart-define for release builds,
  /// otherwise Google's test ids are used (they earn no money in production).
  static const String admobAppId = String.fromEnvironment(
    'ADMOB_APP_ID',
    defaultValue: 'ca-app-pub-3940256099942544~3347511713',
  );
  static const String admobBanner = String.fromEnvironment(
    'ADMOB_BANNER',
    defaultValue: 'ca-app-pub-3940256099942544/6300978111',
  );
  static const String admobInline = String.fromEnvironment(
    'ADMOB_INLINE',
    defaultValue: 'ca-app-pub-3940256099942544/2435281174',
  );
  static const String admobInterstitial = String.fromEnvironment(
    'ADMOB_INTERSTITIAL',
    defaultValue: 'ca-app-pub-3940256099942544/1033173812',
  );
  static const String admobRewarded = String.fromEnvironment(
    'ADMOB_REWARDED',
    defaultValue: 'ca-app-pub-3940256099942544/5224354914',
  );

  static const _testAdmobPrefix = 'ca-app-pub-3940256099942544';
  static const _admobAppIdPattern = r'^ca-app-pub-\d{16}~\d{10}$';
  static const _admobUnitIdPattern = r'^ca-app-pub-\d{16}/\d{10}$';
  static const _emailPattern = r'^[^\s@]+@[^\s@]+\.[^\s@]+$';
  static const _storeIdPattern = r'^[A-Za-z0-9_]+(?:\.[A-Za-z0-9_]+)+$';

  static bool get usingTestAds =>
      _adMobIds.any((id) => id.startsWith(_testAdmobPrefix));

  static List<String> get _adMobIds => [
    admobAppId,
    admobBanner,
    admobInline,
    admobInterstitial,
    admobRewarded,
  ];

  static bool get hasProductionAds =>
      RegExp(_admobAppIdPattern).hasMatch(admobAppId) &&
      !admobAppId.startsWith(_testAdmobPrefix) &&
      _adMobIds
          .skip(1)
          .every(
            (id) =>
                RegExp(_admobUnitIdPattern).hasMatch(id) &&
                !id.startsWith(_testAdmobPrefix),
          );

  static bool isHttpsUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty &&
        !value.contains('?') &&
        !value.contains('#');
  }

  /// Checked before a release starts; messages deliberately contain no secrets.
  static List<String> get releaseIssues {
    final issues = <String>[];
    if (!isHttpsUrl(proxyBaseUrl)) {
      issues.add(
        'RAWG_BASE_URL must be an HTTPS proxy URL without credentials, query or fragment.',
      );
    }
    if (proxyToken.length < 16) {
      issues.add('RAWG_PROXY_TOKEN must contain at least 16 characters.');
    }
    if (rawgApiKey.isNotEmpty) {
      issues.add('RAWG_API_KEY must not be included in release builds.');
    }
    if (!hasProductionAds) {
      issues.add('All ADMOB app and unit IDs must be production IDs.');
    }
    if (!RegExp(_emailPattern).hasMatch(supportEmail)) {
      issues.add('SUPPORT_EMAIL must be a valid support address.');
    }
    if (!isHttpsUrl(privacyPolicyUrl)) {
      issues.add('PRIVACY_POLICY_URL must be a public HTTPS URL.');
    }
    if (!isHttpsUrl(termsUrl)) {
      issues.add('TERMS_URL must be a public HTTPS URL.');
    }
    if (!RegExp(_storeIdPattern).hasMatch(playStoreId)) {
      issues.add('PLAY_STORE_ID must be a valid application ID.');
    }
    return issues;
  }

  static const String supportEmail = String.fromEnvironment(
    'SUPPORT_EMAIL',
    defaultValue: '',
  );
  static const String privacyPolicyUrl = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
  );
  static const String termsUrl = String.fromEnvironment('TERMS_URL');

  /// Application id once it is on the store; used by "Rate" and "Share".
  static const String playStoreId = String.fromEnvironment(
    'PLAY_STORE_ID',
    defaultValue: 'com.fademstudio.oyunradar',
  );

  static String get playStoreUrl =>
      playStoreId.isEmpty
          ? 'https://play.google.com/store'
          : 'https://play.google.com/store/apps/details?id=$playStoreId';

  /// Show error details in debug builds.
  static bool get verboseErrors => kDebugMode;
}
