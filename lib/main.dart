import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/network/rawg_client.dart';
import 'core/storage/local_store.dart';
import 'state/providers.dart';

/// OyunRadar entry point.
///
/// Storage and the HTTP client are async to build, so both are created first
/// and injected as provider overrides. Everything downstream can then read them
/// synchronously, which keeps the widget tree free of `FutureBuilder` boilerplate.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Crashlytics only supports Android/iOS; collecting in debug builds would
  // flood the dashboard with tester noise, so it stays release-only.
  final supportsCrashlytics =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  if (supportsCrashlytics) {
    await Firebase.initializeApp();
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
      kReleaseMode,
    );
    FlutterError.onError =
        FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  if (kReleaseMode) {
    final issues = AppConfig.releaseIssues;
    if (issues.isNotEmpty) {
      throw StateError(
        'OyunRadar release configuration is incomplete:\n${issues.join('\n')}',
      );
    }
  }

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  final store = await LocalStore.open();
  await store.ensureFirstLaunch();
  final client = await RawgClient.create();

  runApp(
    ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(store),
        rawgClientProvider.overrideWithValue(client),
      ],
      child: const OyunRadarApp(),
    ),
  );
}
