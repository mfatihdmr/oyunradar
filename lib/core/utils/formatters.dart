import 'package:intl/intl.dart';

/// RAWG returns HTML-flavoured text (`<p>`, `&amp;`, `&#39;` …).
class HtmlText {
  const HtmlText._();

  static final RegExp _tags = RegExp(r'<[^>]*>');
  static final RegExp _breaks = RegExp(
    r'</?p[^>]*>|<br\s*/?>',
    caseSensitive: false,
  );
  static final RegExp _multiNewline = RegExp(r'\n{3,}');

  static const Map<String, String> _entities = {
    '&amp;': '&',
    '&#39;': "'",
    '&apos;': "'",
    '&quot;': '"',
    '&lt;': '<',
    '&gt;': '>',
    '&nbsp;': ' ',
    '&bdquo;': '"',
    '&ldquo;': '"',
    '&rdquo;': '"',
    '&mdash;': '—',
    '&ndash;': '–',
    '&hellip;': '…',
    '&eacute;': 'é',
    '&egrave;': 'è',
    '&agrave;': 'à',
    '&ccedil;': 'ç',
    '&ouml;': 'ö',
    '&uuml;': 'ü',
  };

  static String plain(String? source) {
    if (source == null) return '';
    var text = source
        .replaceAll(
          RegExp(
            r'<script[^>]*>.*?</script>',
            dotAll: true,
            caseSensitive: false,
          ),
          ' ',
        )
        .replaceAll(
          RegExp(
            r'<style[^>]*>.*?</style>',
            dotAll: true,
            caseSensitive: false,
          ),
          ' ',
        );
    text = text.replaceAll(_breaks, '\n\n').replaceAll(_tags, ' ');
    _entities.forEach((from, to) => text = text.replaceAll(from, to));
    // Decode the most common numeric entities rather than a full table.
    text = text.replaceAllMapped(RegExp(r'&#(\d{2,3});'), (match) {
      final code = int.tryParse(match.group(1) ?? '');
      if (code == null || code < 32 || code > 0x2FFF) {
        return match.group(0) ?? '';
      }
      return String.fromCharCode(code);
    });
    text = text
        .split('\n')
        .map((line) => line.replaceAll(RegExp(r'[ \t]+'), ' ').trim())
        .join('\n');
    return text.replaceAll(_multiNewline, '\n\n').trim();
  }

  static List<String> paragraphs(String? source, {int maxParagraphs = 8}) {
    final text = plain(source);
    if (text.isEmpty) return const [];
    return text
        .split(RegExp(r'\n{2,}'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .take(maxParagraphs)
        .toList();
  }
}

/// RAWG keeps system requirements as one unparsed blob per tier, e.g.
/// `"Minimum:OS: Windows 10 64 Bit …Processor: Intel Core 2 Quad …Memory: 4 GB RAM"`.
/// Known spec labels are promoted onto their own lines so the card reads as a
/// spec list instead of a wall of text.
class SpecText {
  const SpecText._();

  static final RegExp _tierPrefix = RegExp(
    r'^\s*(minimum|recommended|notes|required)\s*:?\s*',
    caseSensitive: false,
  );

  // Longer labels first: the engine takes the first alternative that matches.
  // Matching is case-sensitive on purpose — RAWG glues tiers together without
  // spaces ("…@ 2.5GHzMemory: 4 GB RAMGraphics: …"), so the capitalised label
  // is the only reliable boundary, and a lower-case "memory:" in prose must
  // not become a line break.
  static final RegExp _labels = RegExp(
    r'(Additional Notes|Sound Card|Video Card|Hard Drive|Available Space|'
    r'DirectX|Internet|Network|Storage|Graphics|Memory|Processor|Recommended|'
    r'Minimum|BIOS|Notes|OS|CPU|GPU|RAM)\s*:',
  );

  /// `minimum` / `recommended` / `notes` — the key the UI maps to a label.
  static String tier(String key) => key.trim().toLowerCase();

  static List<String> lines(String blob) {
    final text = HtmlText.plain(blob).replaceFirst(_tierPrefix, '');
    if (text.isEmpty) return const [];
    return text
        .replaceAllMapped(_labels, (match) => '\n${match[0]}')
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.length > 2)
        .toList(growable: false);
  }
}

class Fmt {
  const Fmt._();

  static DateTime? date(String? raw) {
    if (raw == null || raw.isEmpty || raw == 'null') return null;
    return DateTime.tryParse(raw);
  }

  static String releaseDate(String? raw, String locale) {
    final parsed = date(raw);
    if (parsed == null) return '';
    return DateFormat.yMMMMd(locale).format(parsed.toLocal());
  }

  static String year(String? raw) {
    final parsed = date(raw);
    return parsed == null ? '' : parsed.toLocal().year.toString();
  }

  static String monthYear(String? raw, String locale) {
    final parsed = date(raw);
    if (parsed == null) return '';
    return DateFormat.yMMMM(locale).format(parsed.toLocal());
  }

  /// Compact numbers, locale-aware (1.2B / 34.5M in tr, 1.2B / 34.5M in en).
  static String compact(num? value, String locale) {
    if (value == null) return '';
    final format = NumberFormat.compact(locale: locale);
    return format.format(value);
  }

  static String decimal(num? value, String locale, {int digits = 1}) {
    if (value == null) return '';
    final builder = NumberFormat.decimalPattern(locale);
    builder.maximumFractionDigits = digits;
    return builder.format(value);
  }

  static String integer(num? value, String locale) {
    if (value == null) return '';
    return NumberFormat.decimalPattern(locale).format(value);
  }

  static String bytes(int value) {
    if (value < 1024) return '$value B';
    if (value < 1024 * 1024) return '${(value / 1024).toStringAsFixed(1)} KB';
    return '${(value / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  static String relative(DateTime? moment, String locale) {
    if (moment == null) return '';
    final diff = DateTime.now().difference(moment);
    final localeName = locale.startsWith('tr') ? 'tr' : 'en';
    if (diff.inMinutes < 1) return localeName == 'tr' ? 'az önce' : 'just now';
    if (diff.inHours < 1) {
      final m = diff.inMinutes;
      return localeName == 'tr' ? '$m dk önce' : '$m min ago';
    }
    if (diff.inDays < 1) {
      final h = diff.inHours;
      return localeName == 'tr' ? '$h saat önce' : '$h h ago';
    }
    if (diff.inDays < 31) {
      final d = diff.inDays;
      return localeName == 'tr' ? '$d gün önce' : '$d d ago';
    }
    return DateFormat.yMMMd(localeName).format(moment);
  }

  /// True when RAWG's `released` date is still in the future.
  static bool isUpcoming(String? released) {
    final parsed = date(released);
    if (parsed == null) return false;
    return parsed.toUtc().isAfter(DateTime.now().toUtc());
  }
}
