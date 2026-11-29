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
  final client = await RawgClient.create(deviceId: store.installId);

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
