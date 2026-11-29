import 'package:flutter_test/flutter_test.dart';
import 'package:oyunradar/core/utils/formatters.dart';
import 'package:oyunradar/core/utils/rawg_image.dart';

void main() {
  group('HtmlText', () {
    test('strips tags, decodes entities and collapses blank lines', () {
      const source =
          '<p>A <b>great</b> &amp; brutal&nbsp; RPG.</p>\n\n\n<p>Re-release &#39;99.</p>';
      expect(
        HtmlText.plain(source),
        'A great & brutal RPG.\n\nRe-release \'99.',
      );
    });

    test('drops script blocks instead of showing them as text', () {
      expect(HtmlText.plain('<p>hi</p><script>alert(1)</script>'), 'hi');
    });

    test('decodes numeric entities', () {
      expect(HtmlText.plain('C&#233;line'), 'Céline');
    });

    test('paragraphs() caps the list length', () {
      final html = List.generate(12, (i) => '<p>p$i</p>').join();
      final parts = HtmlText.paragraphs(html, maxParagraphs: 3);
      expect(parts, ['p0', 'p1', 'p2']);
    });

    test('handles null and empty input', () {
      expect(HtmlText.plain(null), '');
      expect(HtmlText.paragraphs(''), isEmpty);
    });
  });

  group('Fmt', () {
    test('year() reads a RAWG release date', () {
      expect(Fmt.year('1998-11-21'), '1998');
      expect(Fmt.year(null), '');
      expect(Fmt.year('not-a-date'), '');
    });

    test('compact() is locale aware', () {
      expect(Fmt.compact(1500000, 'en'), '1.5M');
      expect(Fmt.compact(1500000, 'tr'), contains('1,5'));
      expect(Fmt.compact(null, 'en'), '');
    });

    test('relative() covers the TR and EN buckets', () {
      final now = DateTime.now();
      expect(
        Fmt.relative(now.subtract(const Duration(seconds: 5)), 'tr'),
        'az önce',
      );
      expect(
        Fmt.relative(now.subtract(const Duration(minutes: 5)), 'en'),
        '5 min ago',
      );
      expect(
        Fmt.relative(now.subtract(const Duration(hours: 3)), 'tr'),
        '3 saat önce',
      );
      expect(
        Fmt.relative(now.subtract(const Duration(days: 4)), 'en'),
        '4 d ago',
      );
      expect(Fmt.relative(null, 'en'), '');
    });

    test('isUpcoming() only accepts future dates', () {
      expect(Fmt.isUpcoming('2099-01-01'), isTrue);
      expect(Fmt.isUpcoming('2000-01-01'), isFalse);
      expect(Fmt.isUpcoming(null), isFalse);
    });
  });

  group('RawgImage', () {
    const original = 'https://media.rawg.io/media/screenshots/abc/def.jpg';

    test('builds resize urls from the media marker', () {
      expect(
        RawgImage.small(original),
        'https://media.rawg.io/media/resize/200/-/screenshots/abc/def.jpg',
      );
      expect(
        RawgImage.large(original),
        'https://media.rawg.io/media/resize/1280/-/screenshots/abc/def.jpg',
      );
    });

    test('never emits widths the CDN 404s on', () {
      expect(
        RawgImage.sized(original, 300)!.contains('/resize/640/-/'),
        isTrue,
      );
      expect(
        RawgImage.sized(original, 100)!.contains('/resize/200/-/'),
        isTrue,
      );
      expect(
        RawgImage.sized(original, 900)!.contains('/resize/1280/-/'),
        isTrue,
      );
    });

    test('is idempotent on already resized urls', () {
      final once = RawgImage.medium(original)!;
      expect(RawgImage.medium(once), once);
    });

    test('upgrades http to https and rejects junk', () {
      expect(
        RawgImage.clean('http://media.rawg.io/media/x.jpg'),
        'https://media.rawg.io/media/x.jpg',
      );
      expect(RawgImage.clean('null'), isNull);
      expect(RawgImage.clean('ftp://example.com'), isNull);
      expect(RawgImage.fallbackChain(null), isEmpty);
    });

    test('fallback chain ends at the original file', () {
      final chain = RawgImage.fallbackChain(original);
      expect(chain.length, 3);
      expect(chain.last, original);
    });

    test('preferred width falls back through smaller sizes then original', () {
      final chain = RawgImage.fallbackChain(
        original,
        preferredWidth: RawgImage.galleryWidth,
      );
      expect(chain, [
        RawgImage.large(original),
        RawgImage.medium(original),
        RawgImage.small(original),
        original,
      ]);
    });

    test('fallback strips an existing resize segment', () {
      final resized = RawgImage.large(original)!;
      final chain = RawgImage.fallbackChain(
        resized,
        preferredWidth: RawgImage.gridWidth,
      );
      expect(chain.first, RawgImage.small(original));
      expect(chain.last, original);
    });
  });

  group('SpecText', () {
    // Straight from a live /games/{id} payload: tiers are glued together with
    // no separators at all.
    const blob =
        'Minimum:OS: Windows 10 64 Bit, Windows 8.1 64 BitProcessor: '
        'Intel Core 2 Quad CPU Q6600 @ 2.40GHzMemory: 4 GB RAMGraphics: '
        'NVIDIA 9800 GT 1GB (DX 10, 10.1, 11)Storage: 72 GB available space';

    test('splits the blob onto one line per spec label', () {
      expect(SpecText.lines(blob), [
        'OS: Windows 10 64 Bit, Windows 8.1 64 Bit',
        'Processor: Intel Core 2 Quad CPU Q6600 @ 2.40GHz',
        'Memory: 4 GB RAM',
        'Graphics: NVIDIA 9800 GT 1GB (DX 10, 10.1, 11)',
        'Storage: 72 GB available space',
      ]);
    });

    test('drops the tier word so the card can label the block', () {
      expect(SpecText.lines(blob).first, isNot(startsWith('Minimum')));
      expect(SpecText.lines('Recommended:OS: Windows 11'), ['OS: Windows 11']);
    });

    test('keeps prose that merely mentions a label in lower case', () {
      expect(
        SpecText.lines('Runs on older hardware, memory requirements are low.'),
        ['Runs on older hardware, memory requirements are low.'],
      );
    });

    test('empty blobs produce no lines', () {
      expect(SpecText.lines(''), isEmpty);
      expect(SpecText.lines('   '), isEmpty);
    });

    test('tier keys normalise to the labels the UI maps', () {
      expect(SpecText.tier('Recommended'), 'recommended');
      expect(SpecText.tier(' minimum '), 'minimum');
    });
  });
}
