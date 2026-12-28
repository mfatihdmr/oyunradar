import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../core/storage/local_store.dart';
import '../data/models/game_models.dart';

/// Schedules one local notification per wishlisted game, fired on its release
/// day. Everything stays on-device: the schedule mirrors `LocalStore.wishlist`
/// and is rebuilt whenever that set, the release dates or the app language
/// change, so stale reminders cancel themselves.
class ReleaseReminderService {
  ReleaseReminderService({required LocalStore store, FlutterLocalNotificationsPlugin? plugin})
    : _store = store,
      _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final LocalStore _store;
  final FlutterLocalNotificationsPlugin _plugin;

  static const _channelId = 'wishlist_releases';
  static const _channelName = 'Wishlist releases';
  static const _channelDescription =
      'Local reminders for games on your wishlist.';
  static const _fireHour = 10;

  bool _initialized = false;
  bool _failed = false;
  final List<String> _pendingSlugs = [];

  /// Wired to the router by the app shell; receives the game slug on tap.
  void Function(String slug)? onOpenGame;

  bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> init() async {
    if (_initialized || _failed || !_supported) return;
    _initialized = true;
    try {
      tz_data.initializeTimeZones();
      try {
        final info = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(info.identifier));
      } catch (_) {
        // Fall back to the default location; release dates are day-granular.
      }
      await _plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@drawable/ic_notification'),
        ),
        onDidReceiveNotificationResponse: _onResponse,
      );
      await _android?.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDescription,
          importance: Importance.defaultImportance,
        ),
      );
      final launch = await _plugin.getNotificationAppLaunchDetails();
      final response = launch?.notificationResponse;
      if ((launch?.didNotificationLaunchApp ?? false) && response != null) {
        _deliver(response.payload);
      }
    } catch (error) {
      _failed = true;
      if (kDebugMode) debugPrint('release reminders unavailable: $error');
    }
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  void _onResponse(NotificationResponse response) =>
      _deliver(response.payload);

  void _deliver(String? payload) {
    final slug = payload?.trim() ?? '';
    if (slug.isEmpty) return;
    final callback = onOpenGame;
    if (callback == null) {
      _pendingSlugs.add(slug);
    } else {
      callback(slug);
    }
  }

  /// Delivers taps that arrived before the router callback was attached
  /// (cold start from a notification).
  void flushPending() {
    final callback = onOpenGame;
    if (callback == null) return;
    for (final slug in _pendingSlugs) {
      callback(slug);
    }
    _pendingSlugs.clear();
  }

  /// Android 13+ requires a runtime grant; returns whether reminders may post.
  Future<bool> requestPermission() async {
    await init();
    if (_failed || !_supported) return false;
    if (defaultTargetPlatform != TargetPlatform.android) return true;
    try {
      return await _android?.requestNotificationsPermission() ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Reconciles the OS schedule with the wishlist: cancels reminders for
  /// removed/past games and schedules ones whose release date is still future.
  /// [body] is already localized by the caller.
  Future<void> sync({
    required bool enabled,
    required String body,
    required Set<String> wishlistSlugs,
    required Map<String, GameSummary> games,
  }) async {
    if (_failed || !_supported) return;
    await init();
    if (_failed) return;
    try {
      if (enabled && !(await _canPost())) return;

      final desired = <String, _Planned>{};
      if (enabled) {
        final now = DateTime.now();
        for (final slug in wishlistSlugs) {
          final game = games[slug];
          if (game == null) continue;
          final fire = reminderFireTime(game.release, now);
          if (fire != null) {
            desired[slug] = _Planned(
              slug: slug,
              name: game.name,
              fireAtMillis: fire.millisecondsSinceEpoch,
            );
          }
        }
      }

      final stored = _store.scheduledReminders;
      for (final slug in stored.keys) {
        if (desired[slug]?.fireAtMillis != stored[slug]) {
          await _plugin.cancel(reminderId(slug));
        }
      }
      for (final planned in desired.values) {
        if (stored[planned.slug] == planned.fireAtMillis) continue;
        await _plugin.zonedSchedule(
          reminderId(planned.slug),
          planned.name,
          body,
          tz.TZDateTime.fromMillisecondsSinceEpoch(
            tz.local,
            planned.fireAtMillis,
          ),
          const NotificationDetails(
            android: AndroidNotificationDetails(
              _channelId,
              _channelName,
              channelDescription: _channelDescription,
              importance: Importance.defaultImportance,
              priority: Priority.defaultPriority,
              icon: '@drawable/ic_notification',
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: planned.slug,
        );
      }
      await _store.setScheduledReminders({
        for (final planned in desired.values)
          planned.slug: planned.fireAtMillis,
      });
    } catch (error) {
      if (kDebugMode) debugPrint('release reminder sync failed: $error');
    }
  }

  Future<bool> _canPost() async {
    if (defaultTargetPlatform != TargetPlatform.android) return true;
    try {
      return await _android?.areNotificationsEnabled() ?? false;
    } catch (_) {
      return false;
    }
  }
}

class _Planned {
  const _Planned({
    required this.slug,
    required this.name,
    required this.fireAtMillis,
  });

  final String slug;
  final String name;
  final int fireAtMillis;
}

/// Stable 30-bit id derived from the slug; `String.hashCode` is not guaranteed
/// to survive across app launches.
int reminderId(String slug) {
  var hash = 0x811c9dc5;
  for (final unit in slug.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash & 0x3fffffff;
}

/// 10:00 local on the release day. When that moment has already passed today
/// the reminder moves to tomorrow so a same-day wishlist still gets notified.
/// Returns null for missing or past release dates.
DateTime? reminderFireTime(String? released, DateTime now) {
  final parsed = DateTime.tryParse(released ?? '');
  if (parsed == null) return null;
  final day = DateTime(parsed.year, parsed.month, parsed.day);
  final today = DateTime(now.year, now.month, now.day);
  if (day.isBefore(today)) return null;
  var fire = DateTime(day.year, day.month, day.day, ReleaseReminderService._fireHour);
  if (!fire.isAfter(now)) {
    fire = fire.add(const Duration(days: 1));
  }
  return fire;
}
