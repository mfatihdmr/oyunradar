import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Device-local persistence: user settings, favourites, wishlist and history.
///
/// RAWG's own "personal data" endpoints require an OAuth login with a RAWG
/// account, so the library lives entirely on the device. Nothing is uploaded.
class LocalStore {
  LocalStore(this._prefs);

  static Future<LocalStore> open() async =>
      LocalStore(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  static const _kThemeMode = 'settings.themeMode';
  static const _kLocale = 'settings.locale';
  static const _kLowData = 'settings.lowData';
  static const _kHighRes = 'settings.highResImages';
  static const _kRemindWishlist = 'settings.remindWishlist';
  static const _kHideMature = 'settings.hideMature';
  static const _kFavourites = 'library.favourites';
  static const _kWishlist = 'library.wishlist';
  static const _kPlayed = 'library.played';
  static const _kRatings = 'library.myRatings';
  static const _kNotes = 'library.notes';
  static const _kHistory = 'library.history';
  static const _kSnapshots = 'library.snapshots';
  static const _kAddedAts = 'library.addedAts';
  static const _kSearchHistory = 'search.history';
  static const _kFirstLaunch = 'meta.firstLaunch';
  static const _kScheduledReminders = 'notifications.scheduledReminders';
  static const _kLastReviewPrompt = 'meta.lastReviewPromptAt';

  // ---- settings ----

  String get themeMode => _prefs.getString(_kThemeMode) ?? 'system';
  Future<void> setThemeMode(String value) =>
      _prefs.setString(_kThemeMode, value);

  String? get localeCode => _prefs.getString(_kLocale);
  Future<void> setLocaleCode(String? value) async {
    if (value == null) {
      await _prefs.remove(_kLocale);
    } else {
      await _prefs.setString(_kLocale, value);
    }
  }

  bool get lowDataMode => _prefs.getBool(_kLowData) ?? false;
  Future<void> setLowDataMode(bool value) => _prefs.setBool(_kLowData, value);

  bool get highResImages => _prefs.getBool(_kHighRes) ?? false;
  Future<void> setHighResImages(bool value) => _prefs.setBool(_kHighRes, value);

  bool get remindWishlist => _prefs.getBool(_kRemindWishlist) ?? false;
  Future<void> setRemindWishlist(bool value) =>
      _prefs.setBool(_kRemindWishlist, value);

  /// Catalogue-wide mature-content filter; defaults on for a general audience.
  bool get hideMature => _prefs.getBool(_kHideMature) ?? true;
  Future<void> setHideMature(bool value) => _prefs.setBool(_kHideMature, value);

  DateTime? get firstLaunch {
    final raw = _prefs.getInt(_kFirstLaunch);
    return raw == null ? null : DateTime.fromMillisecondsSinceEpoch(raw);
  }

  Future<void> ensureFirstLaunch() async {
    if (_prefs.containsKey(_kFirstLaunch)) return;
    await _prefs.setInt(_kFirstLaunch, DateTime.now().millisecondsSinceEpoch);
  }

  /// Throttle for the Play in-app review prompt; `null` means never asked.
  DateTime? get lastReviewPromptAt {
    final raw = _prefs.getInt(_kLastReviewPrompt);
    return raw == null ? null : DateTime.fromMillisecondsSinceEpoch(raw);
  }

  Future<void> setLastReviewPromptAt(DateTime value) =>
      _prefs.setInt(_kLastReviewPrompt, value.millisecondsSinceEpoch);

  // ---- library sets ----

  Set<String> _readSet(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return <String>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<String>().toSet();
      }
    } catch (_) {}
    return <String>{};
  }

  Future<void> _writeSet(String key, Set<String> value) =>
      _prefs.setString(key, jsonEncode(value.toList()));

  Set<String> get favourites => _readSet(_kFavourites);
  Set<String> get wishlist => _readSet(_kWishlist);
  Set<String> get played => _readSet(_kPlayed);

  Future<void> toggleFavourite(String slug) => _toggle(_kFavourites, slug);
  Future<void> toggleWishlist(String slug) => _toggle(_kWishlist, slug);
  Future<void> togglePlayed(String slug) => _toggle(_kPlayed, slug);

  Future<void> _toggle(String key, String slug) async {
    final set = _readSet(key);
    if (!set.add(slug)) set.remove(slug);
    await _writeSet(key, set);
  }

  Future<void> setFavourite(String slug, bool value) =>
      _setMember(_kFavourites, slug, value);
  Future<void> setWishlist(String slug, bool value) =>
      _setMember(_kWishlist, slug, value);
  Future<void> setPlayed(String slug, bool value) =>
      _setMember(_kPlayed, slug, value);

  Future<void> _setMember(String key, String slug, bool value) async {
    final set = _readSet(key);
    if (value) {
      set.add(slug);
    } else {
      set.remove(slug);
    }
    await _writeSet(key, set);
  }

  // ---- personal ratings & notes ----

  Map<String, double> get myRatings {
    final raw = _prefs.getString(_kRatings);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry('$k', (v as num).toDouble()));
      }
    } catch (_) {}
    return {};
  }

  Future<void> setMyRating(String slug, double? value) async {
    final map = Map<String, double>.from(myRatings);
    if (value == null) {
      map.remove(slug);
    } else {
      map[slug] = value;
    }
    await _prefs.setString(_kRatings, jsonEncode(map));
  }

  Map<String, String> get myNotes {
    final raw = _prefs.getString(_kNotes);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry('$k', '$v'));
      }
    } catch (_) {}
    return {};
  }

  Future<void> setMyNote(String slug, String? value) async {
    final map = Map<String, String>.from(myNotes);
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      map.remove(slug);
    } else {
      map[slug] = text.length > 500 ? text.substring(0, 500) : text;
    }
    await _prefs.setString(_kNotes, jsonEncode(map));
  }

  // ---- history (slug -> stored json snapshot) ----

  List<String> get history {
    final raw = _prefs.getString(_kHistory);
    if (raw == null) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return decoded.whereType<String>().toList();
    } catch (_) {}
    return const [];
  }

  /// Compact game payloads kept locally so the library and the history list
  /// still render when the request quota is exhausted or the device is offline.
  Map<String, dynamic> get snapshots {
    final raw = _prefs.getString(_kSnapshots);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) return decoded.cast<String, dynamic>();
    } catch (_) {}
    return {};
  }

  Map<String, dynamic>? snapshotFor(String slug) => snapshots[slug];

  Future<void> putSnapshot(Map<String, dynamic> snapshot) async {
    final slug = snapshot['slug'] as String?;
    if (slug == null || slug.isEmpty) return;
    final map = Map<String, dynamic>.from(snapshots);
    map
      ..remove(slug)
      ..[slug] = snapshot;
    if (map.length > 250) {
      final referenced = <String>{
        ...favourites,
        ...wishlist,
        ...played,
        ...myRatings.keys,
        ...myNotes.keys,
        ...history,
      };
      final overflow = map.length - 250;
      final removable = map.keys.where((key) => !referenced.contains(key));
      for (final key in removable.take(overflow)) {
        map.remove(key);
      }
    }
    await _prefs.setString(_kSnapshots, jsonEncode(map));
  }

  Future<void> pushHistory(Map<String, dynamic> snapshot) async {
    final slug = snapshot['slug'] as String?;
    if (slug == null) return;
    await putSnapshot(snapshot);
    final list = history.where((s) => s != slug).toList()..insert(0, slug);
    await _prefs.setString(_kHistory, jsonEncode(list.take(30).toList()));
  }

  Future<void> clearHistory() => _prefs.remove(_kHistory);

  // ---- library add dates (slug -> epoch millis of first save) ----

  /// Powers the yearly recap. Kept separately from snapshots so the date
  /// survives snapshot eviction and is not rewritten on every interaction.
  Map<String, int> get addedAts {
    final raw = _prefs.getString(_kAddedAts);
    if (raw == null) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.map(
          (key, value) => MapEntry('$key', (value as num).toInt()),
        );
      }
    } catch (_) {}
    return const {};
  }

  Future<void> markLibraryAdded(String slug) async {
    final map = Map<String, int>.from(addedAts);
    map.putIfAbsent(slug, () => DateTime.now().millisecondsSinceEpoch);
    await _prefs.setString(_kAddedAts, jsonEncode(map));
  }

  // ---- search history ----

  List<String> get searchHistory =>
      _prefs.getStringList(_kSearchHistory) ?? const [];

  Future<void> pushSearchTerm(String term) async {
    final clean = term.trim();
    if (clean.length < 2) return;
    final list =
        searchHistory
            .where((t) => t.toLowerCase() != clean.toLowerCase())
            .toList()
          ..insert(0, clean);
    await _prefs.setStringList(_kSearchHistory, list.take(12).toList());
  }

  Future<void> removeSearchTerm(String term) async {
    final clean = term.trim().toLowerCase();
    final list =
        searchHistory
            .where((item) => item.trim().toLowerCase() != clean)
            .toList();
    await _prefs.setStringList(_kSearchHistory, list);
  }

  Future<void> clearSearchHistory() => _prefs.remove(_kSearchHistory);

  // ---- scheduled release reminders (slug -> fire time millis) ----

  /// Mirrors what [ReleaseReminderService] has actually scheduled so a later
  /// sync can cancel stale entries without tracking plugin state.
  Map<String, int> get scheduledReminders {
    final raw = _prefs.getString(_kScheduledReminders);
    if (raw == null) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.map(
          (key, value) => MapEntry('$key', (value as num).toInt()),
        );
      }
    } catch (_) {}
    return const {};
  }

  Future<void> setScheduledReminders(Map<String, int> value) =>
      _prefs.setString(_kScheduledReminders, jsonEncode(value));


  // ---- library export / import ----

  /// Everything needed to rebuild the on-device library on another install.
  /// Settings are intentionally excluded: they are device preferences, not
  /// user data, and the file stays meaningful even if prefs change.
  Map<String, dynamic> exportLibrary() => {
    'app': 'oyunradar',
    'format': 'library-export',
    'version': 1,
    'exportedAt': DateTime.now().toIso8601String(),
    'favourites': favourites.toList(),
    'wishlist': wishlist.toList(),
    'played': played.toList(),
    'history': history,
    'ratings': myRatings,
    'notes': myNotes,
    'snapshots': snapshots,
    'addedAts': addedAts,
  };

  /// Merges a payload produced by [exportLibrary] into the current library.
  /// Sets are unioned; per-game values (ratings, notes, snapshots) from the
  /// file win on conflict; add dates keep the earliest stamp. Returns false
  /// when [data] is not a recognizable OyunRadar export.
  Future<bool> importLibrary(Map<String, dynamic> data) async {
    if (data['app'] != 'oyunradar' || data['format'] != 'library-export') {
      return false;
    }

    Future<void> mergeSet(String key, Object? raw) async {
      final incoming = _stringSet(raw);
      if (incoming.isEmpty) return;
      await _writeSet(key, {..._readSet(key), ...incoming});
    }

    await mergeSet(_kFavourites, data['favourites']);
    await mergeSet(_kWishlist, data['wishlist']);
    await mergeSet(_kPlayed, data['played']);

    final historyIn = _stringList(data['history']);
    if (historyIn.isNotEmpty) {
      final merged = <String>{...historyIn, ...history}.toList();
      await _prefs.setString(_kHistory, jsonEncode(merged.take(30).toList()));
    }

    final ratingsIn = _numMap(data['ratings']);
    if (ratingsIn.isNotEmpty) {
      await _prefs.setString(
        _kRatings,
        jsonEncode({...myRatings, ...ratingsIn}),
      );
    }

    final notesIn = _stringMap(data['notes']);
    if (notesIn.isNotEmpty) {
      await _prefs.setString(
        _kNotes,
        jsonEncode({...myNotes, ...notesIn}),
      );
    }

    final snapshotsIn = data['snapshots'];
    if (snapshotsIn is Map) {
      final merged = Map<String, dynamic>.from(snapshots);
      snapshotsIn.forEach((key, value) {
        if (key is String && value is Map) {
          merged[key] = Map<String, dynamic>.from(value);
        }
      });
      await _prefs.setString(_kSnapshots, jsonEncode(merged));
    }

    final addedIn = _numMap(data['addedAts']).map(
      (key, value) => MapEntry(key, value.toInt()),
    );
    if (addedIn.isNotEmpty) {
      final merged = Map<String, int>.from(addedAts);
      addedIn.forEach((slug, millis) {
        final existing = merged[slug];
        if (existing == null || millis < existing) merged[slug] = millis;
      });
      await _prefs.setString(_kAddedAts, jsonEncode(merged));
    }

    return true;
  }

  static Set<String> _stringSet(Object? raw) {
    if (raw is! List) return const {};
    return raw.whereType<String>().where((s) => s.isNotEmpty).toSet();
  }

  static List<String> _stringList(Object? raw) {
    if (raw is! List) return const [];
    return raw.whereType<String>().where((s) => s.isNotEmpty).toList();
  }

  static Map<String, double> _numMap(Object? raw) {
    if (raw is! Map) return const {};
    final result = <String, double>{};
    raw.forEach((key, value) {
      if (key is String && value is num) result[key] = value.toDouble();
    });
    return result;
  }

  static Map<String, String> _stringMap(Object? raw) {
    if (raw is! Map) return const {};
    final result = <String, String>{};
    raw.forEach((key, value) {
      if (key is String && value is String && value.trim().isNotEmpty) {
        result[key] = value;
      }
    });
    return result;
  }


  Future<void> resetLibrary() async {
    for (final key in [
      _kFavourites,
      _kWishlist,
      _kPlayed,
      _kRatings,
      _kNotes,
      _kSnapshots,
      _kAddedAts,
    ]) {
      await _prefs.remove(key);
    }
    await clearHistory();
    await clearSearchHistory();
  }
}
