import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../utils/json_util.dart';
import 'api_exception.dart';
import 'response_cache.dart';

/// Single entry point for RAWG requests:
///  - request queueing (~20 requests/min quota)
///  - two-tier cache (memory + disk) with stale-while-revalidate
///  - exponential backoff on 429/5xx
///  - never logs the raw key
class RawgClient {
  RawgClient._(this._dio, this._cache, String deviceId)
    : _random = Random.secure() {
    _dio.options.headers.addAll({
      'Accept': 'application/json',
      // Lets the proxy apply the per-device limit instead of one shared bucket.
      'X-Device-Id': deviceId,
      if (AppConfig.proxyToken.isNotEmpty)
        'X-Proxy-Token': AppConfig.proxyToken,
    });
  }

  static Future<RawgClient> create({required String deviceId}) async {
    final cache = await ResponseCache.instance();
    return RawgClient._(_defaultDio(), cache, deviceId);
  }

  final Dio _dio;
  final ResponseCache _cache;
  final Random _random;

  final List<Future<void> Function()> _queue = [];
  bool _busy = false;
  DateTime _lastRequestAt = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime? _cooldownUntil;

  ResponseCache get cache => _cache;

  static Dio _defaultDio() => Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.requestTimeout,
      responseType: ResponseType.json,
      listFormat: ListFormat.multiCompatible,
    ),
  );

  /// Serve from cache when fresh; on network failure fall back to stale cache
  /// so screens are never empty while offline.
  Future<JsonMap> getJson(
    String path, {
    Map<String, dynamic>? query,
    Duration? ttl,
    bool forceRefresh = false,
    bool allowStale = true,
  }) async {
    final key = _cacheKey(path, query);
    final store = _cache;

    if (!forceRefresh) {
      final mem = store.memory(key);
      if (mem != null && mem.isFresh) return mem.data;
      if (mem != null && mem.age > AppConfig.maxStaleCacheAge) {
        await store.remove(key);
      } else if (mem == null) {
        final disk = await store.persisted(key);
        if (disk != null && disk.age <= AppConfig.maxStaleCacheAge) {
          store.restore(key, disk);
          if (disk.isFresh) return disk.data;
        } else if (disk != null) {
          await store.remove(key);
        }
      }
    }

    if (!AppConfig.hasBackend) {
      final cached = store.memory(key) ?? await store.persisted(key);
      if (cached != null && cached.age <= AppConfig.maxStaleCacheAge) {
        store.restore(key, cached);
        return cached.data;
      }
      if (cached != null) await store.remove(key);
      throw const BackendNotConfiguredException();
    }

    try {
      final data = await _fetch(path, query: query);
      store.put(key, data, ttl: ttl ?? AppConfig.cacheTtl);
      return data;
    } on ApiException catch (error) {
      final canUseStale =
          allowStale &&
          error is! AuthException &&
          (error is NetworkException ||
              error is ApiTimeoutException ||
              error is RateLimitedException ||
              (error.statusCode ?? 0) >= 500);
      if (canUseStale) {
        final stale = await store.persisted(key) ?? store.memory(key);
        if (stale != null && stale.age <= AppConfig.maxStaleCacheAge) {
          return stale.data;
        }
        if (stale != null) await store.remove(key);
      }
      rethrow;
    }
  }

  Future<JsonMap> _fetch(String path, {Map<String, dynamic>? query}) async {
    var attempt = 0;
    while (true) {
      attempt++;
      try {
        final response = await _schedule(
          () => _dio.get<dynamic>(
            path,
            queryParameters: _withKey(query ?? const {}),
          ),
        );
        final data = response.data;
        if (data is JsonMap) return _sanitize(data);
        if (data is String && data.isNotEmpty) {
          final decoded = jsonDecodeCompat(data);
          if (decoded is JsonMap) return _sanitize(decoded);
        }
        throw const ServerException('unexpected_payload', 502);
      } on DioException catch (error) {
        final mapped = _map(error);
        final shouldRetry =
            attempt <= AppConfig.maxRetries &&
            mapped.isRetryable &&
            !_cooldownActive;
        if (!shouldRetry) throw mapped;
        if (mapped is RateLimitedException) {
          _openCooldown(mapped.retryAfterSeconds ?? 60);
        }
        final backoff = Duration(
          milliseconds:
              400 * pow(2, attempt - 1).toInt() + _random.nextInt(250),
        );
        await Future<void>.delayed(backoff);
      }
    }
  }

  /// All requests pass one queue; a burst of parallel calls would instantly
  /// burn the key's per-minute quota.
  Future<T> _schedule<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _queue.add(() async {
      await _respectGap();
      try {
        completer.complete(await action());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    _drain();
    return completer.future;
  }

  Future<void> _drain() async {
    if (_busy) return;
    _busy = true;
    try {
      while (_queue.isNotEmpty) {
        final task = _queue.removeAt(0);
        await task();
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> _respectGap() async {
    if (_cooldownUntil != null) {
      final remaining = _cooldownUntil!.difference(DateTime.now());
      if (remaining > Duration.zero) await Future<void>.delayed(remaining);
      _cooldownUntil = null;
    }
    final sinceLast = DateTime.now().difference(_lastRequestAt);
    if (sinceLast < AppConfig.minRequestGap) {
      await Future<void>.delayed(AppConfig.minRequestGap - sinceLast);
    }
    _lastRequestAt = DateTime.now();
  }

  void _openCooldown(int seconds) {
    final ms = min(seconds, 120) * 1000;
    final until = DateTime.now().add(Duration(milliseconds: ms));
    if (_cooldownUntil == null || _cooldownUntil!.isBefore(until)) {
      _cooldownUntil = until;
    }
  }

  bool get _cooldownActive {
    final until = _cooldownUntil;
    return until != null && until.isAfter(DateTime.now());
  }

  Map<String, dynamic> _withKey(Map<String, dynamic> query) {
    final result = <String, dynamic>{};
    for (final entry in query.entries) {
      final value = entry.value;
      if (value == null) continue;
      if (value is Iterable) {
        if (value.isEmpty) continue;
        result[entry.key] = value.join(',');
      } else if (value is bool) {
        result[entry.key] = value ? 'true' : 'false';
      } else {
        result[entry.key] = value;
      }
    }
    final key = AppConfig.directApiKey;
    if (key != null) result['key'] = key;
    return result;
  }

  /// RAWG embeds the API key into the `next`/`previous` URLs of every paged
  /// response, and those payloads are persisted to disk. Only relevant in
  /// direct (no proxy) builds; proxy responses never contain a key.
  JsonMap _sanitize(JsonMap data) {
    final secret = AppConfig.directApiKey;
    if (secret == null || !jsonEncode(data).contains(secret)) return data;
    return _scrub(data, secret) as JsonMap;
  }

  Object? _scrub(Object? node, String secret) {
    if (node is JsonMap) {
      final copy = <String, dynamic>{};
      node.forEach((key, value) {
        if (key == 'key' && value == secret) return;
        copy[key] = _scrub(value, secret);
      });
      return copy;
    }
    if (node is List) {
      return node.map((item) => _scrub(item, secret)).toList();
    }
    if (node is String && node.contains(secret)) {
      return node
          .replaceAll('?key=$secret', '')
          .replaceAll('&key=$secret', '')
          .replaceAll(secret, '');
    }
    return node;
  }

  ApiException _map(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiTimeoutException();
      case DioExceptionType.badCertificate:
      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
        if (error.error is SocketException) return const NetworkException();
        return NetworkException(error.message ?? 'network');
      case DioExceptionType.cancel:
        return const NetworkException('cancelled');
      case DioExceptionType.badResponse:
        final status = error.response?.statusCode ?? 0;
        if (status == 401 || status == 403) return const AuthException();
        if (status == 404) return const NotFoundException();
        if (status == 429) {
          final retryAfter = int.tryParse(
            error.response?.headers.value('retry-after') ?? '',
          );
          return RateLimitedException(retryAfterSeconds: retryAfter);
        }
        return ServerException(
          error.response?.statusMessage ?? 'server',
          status,
        );
    }
  }

  static String _cacheKey(String path, Map<String, dynamic>? query) {
    if (query == null || query.isEmpty) return path;
    final parts =
        query.entries
            .where((e) => e.value != null)
            .map(
              (e) =>
                  '${e.key}=${e.value is Iterable ? e.value.join(',') : e.value}',
            )
            .toList()
          ..sort();
    return '$path?${parts.join('&')}';
  }
}

/// Dio sometimes returns a string body (proxy layers); decode defensively.
JsonMap? jsonDecodeCompat(String source) {
  try {
    final decoded = jsonDecode(source);
    return decoded is JsonMap ? decoded : null;
  } catch (_) {
    return null;
  }
}
