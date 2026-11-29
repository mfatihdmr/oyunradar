import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';

class CacheEntry {
  const CacheEntry({
    required this.data,
    required this.storedAt,
    required this.ttl,
  });

  final Map<String, dynamic> data;
  final DateTime storedAt;
  final Duration ttl;

  bool get isFresh => DateTime.now().difference(storedAt) < ttl;
  Duration get age => DateTime.now().difference(storedAt);
}

/// A RAWG key allows ~20 requests/min and 1000/day, so we cache in two tiers:
/// memory for the current session and disk for cold starts; the disk tier
/// also serves stale data when the device is offline.
class ResponseCache {
  ResponseCache._(this._prefs);

  static ResponseCache? _instance;

  static Future<ResponseCache> instance() async {
    final existing = _instance;
    if (existing != null) return existing;
    final prefs = await SharedPreferences.getInstance();
    return _instance = ResponseCache._(prefs);
  }

  static const String _indexKey = 'cache.index.v1';

  final SharedPreferences _prefs;
  final Map<String, CacheEntry> _memory = {};
  final Map<String, DateTime> _inflight = {};
  Future<void> _pendingWrites = Future<void>.value();
  int? _diskBytes;

  CacheEntry? memory(String key) => _memory[key];

  void restore(String key, CacheEntry entry) {
    _memory
      ..remove(key)
      ..[key] = entry;
    if (_memory.length > AppConfig.maxCacheEntries) {
      _memory.remove(_memory.keys.first);
    }
  }

  Future<CacheEntry?> persisted(String key) async {
    final raw = _prefs.getString(_diskKey(key));
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final storedAt = DateTime.fromMillisecondsSinceEpoch(
        (decoded['_t'] as num?)?.toInt() ?? 0,
      );
      final ttlSeconds =
          (decoded['_ttl'] as num?)?.toInt() ??
          AppConfig.persistentCacheTtl.inSeconds;
      final data = decoded['d'];
      if (data is! Map<String, dynamic>) return null;
      return CacheEntry(
        data: data,
        storedAt: storedAt,
        ttl: Duration(seconds: ttlSeconds),
      );
    } catch (_) {
      return null;
    }
  }

  void put(String key, Map<String, dynamic> data, {Duration? ttl}) {
    final effectiveTtl = ttl ?? AppConfig.cacheTtl;
    _memory
      ..remove(key)
      ..[key] = CacheEntry(
        data: data,
        storedAt: DateTime.now(),
        ttl: effectiveTtl,
      );
    if (_memory.length > AppConfig.maxCacheEntries) {
      _memory.remove(_memory.keys.first);
    }
    unawaited(_queueWrite(() => _persist(key, data, effectiveTtl)));
  }

  Future<void> _queueWrite(Future<void> Function() action) {
    final pending = _pendingWrites.then((_) async {
      try {
        await action();
      } catch (_) {
        // Cache persistence must never surface as a user error.
      }
    });
    _pendingWrites = pending;
    return pending;
  }

  Future<void> _persist(
    String key,
    Map<String, dynamic> data,
    Duration ttl,
  ) async {
    try {
      final envelope = <String, dynamic>{
        '_t': DateTime.now().millisecondsSinceEpoch,
        '_ttl': ttl.inSeconds,
        'd': data,
      };
      final encoded = jsonEncode(envelope);
      final bytes = utf8.encode(encoded);
      if (bytes.length > 900 * 1024) return;

      final diskKey = _diskKey(key);
      final previous = _prefs.getString(diskKey);
      final previousBytes = previous == null ? 0 : utf8.encode(previous).length;
      _diskBytes ??= diskBytes;
      if (!await _prefs.setString(diskKey, encoded)) return;
      _diskBytes = _diskBytes! - previousBytes + bytes.length;

      final index = _prefs.getStringList(_indexKey) ?? <String>[];
      index
        ..remove(key)
        ..add(key);
      while (index.isNotEmpty &&
          (index.length > AppConfig.maxDiskCacheEntries ||
              _diskBytes! > AppConfig.maxDiskCacheBytes)) {
        final oldest = index.removeAt(0);
        final raw = _prefs.getString(_diskKey(oldest));
        if (raw == null) continue;
        await _prefs.remove(_diskKey(oldest));
        _diskBytes = _diskBytes! - utf8.encode(raw).length;
      }
      await _prefs.setStringList(_indexKey, index);
    } catch (_) {
      // Failing to persist a cache entry must never surface as a user error.
    }
  }

  Future<void> remove(String key) {
    _memory.remove(key);
    return _queueWrite(() => _remove(key));
  }

  Future<void> _remove(String key) async {
    final raw = _prefs.getString(_diskKey(key));
    final currentBytes = _diskBytes ?? diskBytes;
    await _prefs.remove(_diskKey(key));
    if (raw != null) {
      _diskBytes = currentBytes - utf8.encode(raw).length;
    }
    final index = _prefs.getStringList(_indexKey) ?? <String>[];
    if (index.remove(key)) {
      await _prefs.setStringList(_indexKey, index);
    }
  }

  bool hasInflight(String key, {Duration within = const Duration(seconds: 8)}) {
    final started = _inflight[key];
    if (started == null) return false;
    if (DateTime.now().difference(started) > within) return false;
    return true;
  }

  void markInflight(String key) => _inflight[key] = DateTime.now();

  void clearInflight(String key) => _inflight.remove(key);

  /// Shown in Settings so the user can see what "clear cache" will remove.
  int get diskEntries =>
      _prefs.getKeys().where((key) => key.startsWith('cache.v1.')).length;

  int get diskBytes => _prefs
      .getKeys()
      .where((key) => key.startsWith('cache.v1.'))
      .fold(
        0,
        (total, key) => total + utf8.encode(_prefs.getString(key) ?? '').length,
      );

  Future<void> clear() async {
    await _pendingWrites;
    _memory.clear();
    final keys =
        _prefs.getKeys().where((k) => k.startsWith('cache.v1.')).toList();
    for (final key in keys) {
      await _prefs.remove(key);
    }
    await _prefs.remove(_indexKey);
    _diskBytes = 0;
  }

  static String _diskKey(String key) =>
      'cache.v1.${_fnv1a(key).toRadixString(16)}';

  /// Cheap hash to keep on-disk keys short and stable.
  static int _fnv1a(String input) {
    var hash = 0x811c9dc5;
    for (final unit in utf8.encode(input)) {
      hash = ((hash ^ unit) * 0x01000193) & 0xFFFFFFFF;
    }
    return hash;
  }
}
