import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_config.dart';
import '../core/network/rawg_client.dart';
import '../core/storage/local_store.dart';
import '../data/rawg_repository.dart';

/// [localStoreProvider] and [rawgClientProvider] are overridden in `main()`
/// after their async init, so every read below is synchronous.
final localStoreProvider = Provider<LocalStore>(
  (ref) => throw StateError('localStoreProvider must be overridden in main()'),
);

final rawgClientProvider = Provider<RawgClient>(
  (ref) => throw StateError('rawgClientProvider must be overridden in main()'),
);

final rawgRepositoryProvider = Provider<RawgRepository>(
  (ref) => RawgRepository(ref.watch(rawgClientProvider)),
);

// ---------------------------------------------------------------- connectivity

bool _resultsOnline(List<ConnectivityResult> results) =>
    results.any((r) => r != ConnectivityResult.none);

final onlineStatusProvider = StreamProvider<bool>((ref) async* {
  final plugin = Connectivity();
  try {
    yield _resultsOnline(await plugin.checkConnectivity());
    yield* plugin.onConnectivityChanged.map(_resultsOnline);
  } catch (_) {
    // Desktop / unsupported platform: assume online and let the client retry.
    yield true;
  }
});

final isOnlineProvider = Provider<bool>(
  (ref) => ref.watch(onlineStatusProvider).value ?? true,
);

// -------------------------------------------------------------------- settings

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.locale,
    this.lowData = false,
    this.highResImages = false,
    this.adsEnabled = AppConfig.adsEnabledByDefault,
    this.premiumActive = false,
    this.remindWishlist = false,
  });

  final ThemeMode themeMode;
  final Locale? locale;
  final bool lowData;
  final bool highResImages;
  final bool adsEnabled;
  final bool premiumActive;
  final bool remindWishlist;

  bool get adsVisible => AppConfig.adsSupported && adsEnabled && !premiumActive;

  /// Grid art is 200 px, cards 640 px; "high" only matters on tablets.
  int get imageWidth => lowData ? 200 : (highResImages ? 1280 : 640);

  AppSettings copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    bool clearLocale = false,
    bool? lowData,
    bool? highResImages,
    bool? adsEnabled,
    bool? premiumActive,
    bool? remindWishlist,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    locale: clearLocale ? null : (locale ?? this.locale),
    lowData: lowData ?? this.lowData,
    highResImages: highResImages ?? this.highResImages,
    adsEnabled: adsEnabled ?? this.adsEnabled,
    premiumActive: premiumActive ?? this.premiumActive,
    remindWishlist: remindWishlist ?? this.remindWishlist,
  );
}

class SettingsController extends Notifier<AppSettings> {
  LocalStore get _store => ref.read(localStoreProvider);
  Timer? _premiumTimer;

  @override
  AppSettings build() {
    final store = ref.watch(localStoreProvider);
    ref.onDispose(() => _premiumTimer?.cancel());
    final settings = AppSettings(
      themeMode: _themeFromCode(store.themeMode),
      locale: store.localeCode == null ? null : Locale(store.localeCode!),
      lowData: store.lowDataMode,
      highResImages: store.highResImages,
      adsEnabled: store.adsEnabled,
      premiumActive: store.premiumActive,
      remindWishlist: store.remindWishlist,
    );
    _schedulePremiumExpiry(settings.premiumActive);
    return settings;
  }

  void _schedulePremiumExpiry(bool active) {
    _premiumTimer?.cancel();
    _premiumTimer = null;
    final until = _store.premiumUntil;
    if (!active || until == null) return;
    final remaining = until.difference(DateTime.now());
    if (remaining <= Duration.zero) {
      state = state.copyWith(premiumActive: false);
      return;
    }
    _premiumTimer = Timer(remaining, () {
      state = state.copyWith(premiumActive: false);
    });
  }

  static ThemeMode _themeFromCode(String code) => switch (code) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _store.setThemeMode(mode.name);
  }

  /// `null` follows the device language.
  Future<void> setLocale(Locale? locale) async {
    state =
        locale == null
            ? state.copyWith(clearLocale: true)
            : state.copyWith(locale: locale);
    await _store.setLocaleCode(locale?.toLanguageTag());
  }

  Future<void> setLowData(bool value) async {
    state = state.copyWith(lowData: value);
    await _store.setLowDataMode(value);
  }

  Future<void> setHighResImages(bool value) async {
    state = state.copyWith(highResImages: value);
    await _store.setHighResImages(value);
  }

  Future<void> setAdsEnabled(bool value) async {
    state = state.copyWith(adsEnabled: value);
    await _store.setAdsEnabled(value);
  }

  Future<void> setRemindWishlist(bool value) async {
    state = state.copyWith(remindWishlist: value);
    await _store.setRemindWishlist(value);
  }

  /// Rewarded ads buy an ad-free window; refresh both the flag and storage.
  Future<void> grantAdFree(Duration duration) async {
    await _store.grantPremium(duration);
    final active = _store.premiumActive;
    state = state.copyWith(premiumActive: active);
    _schedulePremiumExpiry(active);
  }
}

final settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

final adsVisibleProvider = Provider<bool>(
  (ref) => ref.watch(settingsControllerProvider.select((s) => s.adsVisible)),
);

final supportedLocales = <Locale>[const Locale('tr'), const Locale('en')];
