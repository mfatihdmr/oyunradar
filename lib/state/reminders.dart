import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/generated/app_localizations.dart';
import '../notifications/release_reminders.dart';
import 'library.dart';
import 'providers.dart';

final releaseReminderServiceProvider = Provider<ReleaseReminderService>((ref) {
  final service = ReleaseReminderService(store: ref.watch(localStoreProvider));
  ref.onDispose(service.flushPending);
  unawaited(service.init());
  return service;
});

/// Keeps the OS notification schedule in step with the wishlist, release
/// dates and app language. Watched once by the app shell; every input change
/// rebuilds this provider and re-runs the (idempotent) sync.
final reminderSyncProvider = Provider<void>((ref) {
  final settings = ref.watch(settingsControllerProvider);
  final wishlist = ref.watch(
    libraryProvider.select((state) => state.wishlist),
  );
  final games = ref.watch(libraryProvider.select((state) => state.games));
  final service = ref.watch(releaseReminderServiceProvider);

  final code =
      settings.locale?.languageCode ??
      PlatformDispatcher.instance.locale.languageCode;
  final l10n = lookupAppLocalizations(Locale(code.startsWith('tr') ? 'tr' : 'en'));

  unawaited(
    service.sync(
      enabled: settings.remindWishlist,
      body: l10n.reminderNotificationBody,
      wishlistSlugs: wishlist,
      games: games,
    ),
  );
});
