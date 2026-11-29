import 'package:flutter/material.dart';

/// RAWG CDN resizing (`media.rawg.io/media/resize/{w}/-/...`).
///
/// The API only returns original URLs; we build the scaled variant ourselves.
/// Verified widths are 200, 640 and 1280 px (intermediate values such as 500
/// or 720 return 404). An original screenshot is ~700 KB, resized ~5 KB,
/// which matters a lot for mobile data.
class RawgImage {
  const RawgImage._();

  static const int gridWidth = 200;
  static const int cardWidth = 640;
  static const int galleryWidth = 1280;

  static const String _mediaMarker = 'media.rawg.io/media/';

  /// Grid card image (~5-8 KB).
  static String? small(String? url) => _resize(url, gridWidth);

  /// Detail screen key art (~40 KB).
  static String? medium(String? url) => _resize(url, cardWidth);

  /// Full-screen gallery (~150 KB).
  static String? large(String? url) => _resize(url, galleryWidth);

  /// Width-aware variant used by the image widget (200 / 640 / 1280 only).
  static String? sized(String? url, int width) {
    return _resize(url, _snapWidth(width));
  }

  static int _snapWidth(int width) => switch (width) {
    <= gridWidth => gridWidth,
    <= cardWidth => cardWidth,
    _ => galleryWidth,
  };

  /// Original file (sharing / saving).
  static String? original(String? url) => clean(url);

  static String? _resize(String? url, int width) {
    final value = clean(url);
    if (value == null) return null;
    final markerIndex = value.indexOf(_mediaMarker);
    if (markerIndex < 0) return value;
    final rest = value.substring(markerIndex + _mediaMarker.length);
    if (rest.startsWith('resize/')) return value;
    return '${value.substring(0, markerIndex + _mediaMarker.length)}resize/$width/-/$rest';
  }

  static String? clean(String? url) {
    if (url == null) return null;
    final trimmed = url.trim();
    if (trimmed.isEmpty || trimmed == 'null') return null;
    if (!trimmed.startsWith('http')) return null;
    return trimmed.replaceAll('http://', 'https://');
  }

  /// Try smaller CDN variants before the original file.
  static List<String> fallbackChain(String? url, {int? preferredWidth}) {
    final value = clean(url);
    if (value == null) return const [];
    final original = _originalUrl(value);
    final widths =
        preferredWidth == null
            ? [gridWidth, cardWidth]
            : switch (_snapWidth(preferredWidth)) {
              gridWidth => [gridWidth],
              cardWidth => [cardWidth, gridWidth],
              _ => [galleryWidth, cardWidth, gridWidth],
            };
    final chain = <String?>[
      for (final width in widths) _resize(original, width),
      original,
    ];
    return chain.whereType<String>().toSet().toList(growable: false);
  }

  static String _originalUrl(String value) {
    final markerIndex = value.indexOf(_mediaMarker);
    if (markerIndex < 0) return value;
    final prefix = value.substring(0, markerIndex + _mediaMarker.length);
    final rest = value.substring(prefix.length);
    final resize = RegExp(r'^resize/\d+/-/').firstMatch(rest);
    if (resize == null) return value;
    return '$prefix${rest.substring(resize.end)}';
  }

  static Widget errorPlaceholder(
    BuildContext context, {
    double? width,
    double? height,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.sports_esports_outlined,
        size: height != null && height < 80 ? 18 : 30,
        color: Theme.of(context).colorScheme.outline,
      ),
    );
  }
}
