typedef JsonMap = Map<String, dynamic>;
typedef JsonList = List<dynamic>;

/// RAWG payloads are inconsistently typed across more than 800k games (numbers
/// arrive as strings, lists as null, dates as empty strings), so every read is
/// defensive and never throws on a single bad field.
class Json {
  const Json._();

  static String? str(Object? value) {
    if (value == null) return null;
    if (value is String) {
      final trimmed = value.trim();
      return trimmed.isEmpty || trimmed == 'null' ? null : trimmed;
    }
    if (value is num || value is bool) return '$value';
    return null;
  }

  static String strOrEmpty(Object? value) => str(value) ?? '';

  static int? intOrNull(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim()) ?? double.tryParse(value.trim())?.round();
    return null;
  }

  static int intValue(Object? value, [int fallback = 0]) => intOrNull(value) ?? fallback;

  static double? doubleOrNull(Object? value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim().replaceAll(',', '.'));
    return null;
  }

  static double doubleValue(Object? value, [double fallback = 0]) =>
      doubleOrNull(value) ?? fallback;

  static bool boolValue(Object? value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final lowered = value.toLowerCase();
      return lowered == 'true' || lowered == '1';
    }
    return false;
  }

  static JsonMap? map(Object? value) => value is JsonMap ? value : null;

  static JsonMap mapOrEmpty(Object? value) => value is JsonMap ? value : <String, dynamic>{};

  static JsonList list(Object? value) => value is JsonList ? value : const <dynamic>[];

  static List<JsonMap> maps(Object? value) =>
      list(value).whereType<JsonMap>().toList(growable: false);

  /// `2011-04-19` or `2011-04-19T09:00:00Z`; empty/`null` becomes null.
  static DateTime? date(Object? value) {
    final text = str(value);
    if (text == null) return null;
    return DateTime.tryParse(text);
  }

  static List<T> listOf<T>(Object? value, T Function(JsonMap json) build) =>
      maps(value).map(build).toList(growable: false);

  static List<T>? nullableList<T>(Object? value, T Function(JsonMap json) build) {
    if (value is! JsonList) return null;
    return listOf(value, build);
  }
}
