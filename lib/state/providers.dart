import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../core/config/app_config.dart';
import '../core/network/rawg_client.dart';
import '../core/storage/local_store.dart';
import '../data/rawg_repository.dart';
import '../review/review_prompt.dart';

/// [localStoreProvider] and [rawgClientProvider] are overridden in `main()`
/// after their async init, so every read below is synchronous.
final localStoreProvider = Provider<LocalStore>(
  (ref) => throw StateError('localStoreProvider must be overridden in main()'),
);

final rawgClientProvider = Provider<RawgClient>(
  (ref) => throw StateError('rawgClientProvider must be overridden in main()'),
);

final rawgRepositoryProvider = Provider<RawgRepository>(
  (ref) => RawgRepository(
    ref.watch(rawgClientProvider),
    hideMature: ref.watch(
      settingsControllerProvider.select((s) => s.hideMature),
    ),
  ),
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
    this.remindWishlist = false,
    this.hideMature = true,
  });

  final ThemeMode themeMode;
  final Locale? locale;
  final bool lowData;
  final bool highResImages;
  final bool remindWishlist;

  /// Catalogue-wide ESRB Mature/Adults-Only filter.
  final bool hideMature;

  bool get adsVisible => AppConfig.adsSupported;

  /// Grid art is 200 px, cards 640 px; "high" only matters on tablets.
  int get imageWidth => lowData ? 200 : (highResImages ? 1280 : 640);

  AppSettings copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    bool clearLocale = false,
    bool? lowData,
    bool? highResImages,
    bool? remindWishlist,
    bool? hideMature,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    locale: clearLocale ? null : (locale ?? this.locale),
    lowData: lowData ?? this.lowData,
    highResImages: highResImages ?? this.highResImages,
    remindWishlist: remindWishlist ?? this.remindWishlist,
    hideMature: hideMature ?? this.hideMature,
  );
}

class SettingsController extends Notifier<AppSettings> {
  LocalStore get _store => ref.read(localStoreProvider);

  @override
  AppSettings build() {
    final store = ref.watch(localStoreProvider);
    return AppSettings(
      themeMode: _themeFromCode(store.themeMode),
      locale: store.localeCode == null ? null : Locale(store.localeCode!),
      lowData: store.lowDataMode,
      highResImages: store.highResImages,
      remindWishlist: store.remindWishlist,
      hideMature: store.hideMature,
    );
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

  Future<void> setRemindWishlist(bool value) async {
    state = state.copyWith(remindWishlist: value);
    await _store.setRemindWishlist(value);
  }

  Future<void> setHideMature(bool value) async {
    state = state.copyWith(hideMature: value);
    await _store.setHideMature(value);
  }
}

final settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

final adsVisibleProvider = Provider<bool>(
  (ref) => ref.watch(settingsControllerProvider.select((s) => s.adsVisible)),
);

/// Real versionName/versionCode from the platform; falls back to the
/// compile-time constant when the plugin is unavailable (tests, web).
final packageInfoProvider = FutureProvider<PackageInfo>(
  (ref) => PackageInfo.fromPlatform(),
);

final reviewPromptProvider = Provider<ReviewPrompt>(
  (ref) => ReviewPrompt(store: ref.watch(localStoreProvider)),
);

final supportedLocales = <Locale>[const Locale('tr'), const Locale('en')];
