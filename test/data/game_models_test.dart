import 'package:flutter_test/flutter_test.dart';
import 'package:oyunradar/data/models/game_models.dart';
import 'package:oyunradar/data/models/media_models.dart';
import 'package:oyunradar/data/models/references.dart';

/// Trimmed real shape of a `/games` list item (the live payload has ~30 keys).
Map<String, dynamic> _summaryJson() => {
  'id': 3498,
  'slug': 'grand-theft-auto-v',
  'name': 'Grand Theft Auto V',
  'released': '2013-09-17',
  'tba': false,
  'background_image': 'https://media.rawg.io/media/games/456/456dea.jpg',
  'rating': 4.48,
  'rating_top': 5,
  'ratings_count': 16543,
  'added': 24523,
  'playtime': 24,
  'metacritic': 97,
  'suggestions_count': 424,
  'reviews_count': 1,
  'reviews_text_count': 2,
  'updated': '2026-10-01T10:00:00',
  'score': null,
  'platforms': [
    {
      'platform': {'id': 4, 'name': 'PC', 'slug': 'pc'},
      'released': '2015-04-14',
    },
  ],
  'parent_platforms': [
    {
      'platform': {'id': 1, 'name': 'PlayStation', 'slug': 'playstation'},
    },
  ],
  'stores': [
    {
      'store': {
        'id': 4,
        'name': 'PlayStation Store',
        'slug': 'playstation-store',
      },
    },
  ],
  'genres': [
    {'id': 40001, 'name': 'Shooter', 'slug': 'shooter', 'games_count': 49000},
  ],
  'tags': [
    {
      'id': 31,
      'name': 'Singleplayer',
      'slug': 'singleplayer',
      'language': 'eng',
    },
    {
      'id': 42938,
      'name': 'Tek oyunculu',
      'slug': 'singleplayer',
      'language': 'tur',
    },
  ],
  'ratings': [
    {'id': 5, 'title': 'exceptional', 'count': 12000, 'percent': 72.5},
    {'id': 4, 'title': 'recommended', 'count': 3000, 'percent': 18.1},
  ],
  'added_by_status': {'yet': 100, 'owned': 900, 'beaten': 500},
  'esrb_rating': {'id': 5, 'name': 'Mature', 'slug': 'mature'},
  'short_screenshots': [
    {'id': -1, 'image': 'https://media.rawg.io/media/screenshots/aaa/bbb.jpg'},
  ],
  'dominant_color': '302c30',
  'saturated_color': '302c30',
};

void main() {
  group('GameSummary.from', () {
    final game = GameSummary.from(_summaryJson());

    test('reads the identity fields', () {
      expect(game.id, 3498);
      expect(game.slug, 'grand-theft-auto-v');
      expect(game.idOrSlug, 'grand-theft-auto-v');
      expect(game.yearLabel, '2013');
      expect(game.releaseYear, 2013);
      expect(game.metacritic, 97);
      expect(game.playtime, 24);
    });

    test('deduplicates translated tags by slug, preferring English', () {
      expect(game.tags.map((t) => t.slug), ['singleplayer']);
      expect(game.tags.single.name, 'Singleplayer');
    });

    test('normalises colours to the #rrggbb Flutter expects', () {
      expect(game.dominantColor, '#302c30');
    });

    test('flattens nested platform and store refs', () {
      expect(game.platformNames, ['PC']);
      expect(game.storeNames, ['PlayStation Store']);
      expect(game.parentPlatforms.single.name, 'PlayStation');
    });

    test('picks the dominant rating bucket as the label', () {
      expect(game.ratingLabel, 'exceptional');
    });

    test('maps ESRB Mature onto the kid-safe switch', () {
      expect(game.isMature, isTrue);
      expect(
        GameSummary.from({..._summaryJson(), 'esrb_rating': null}).isMature,
        isFalse,
      );
    });

    test('treats TBA dates as upcoming even when released is empty', () {
      final tba = GameSummary.from({
        ..._summaryJson(),
        'released': null,
        'tba': true,
      });
      expect(tba.isUpcoming, isTrue);
      expect(tba.releaseYear, isNull);
      expect(tba.yearLabel, 'TBA');
    });

    test('tolerates the missing keys RAWG returns on old records', () {
      final sparse = GameSummary.from({'id': 1, 'name': 'Unknown'});
      expect(sparse.slug, '');
      expect(sparse.idOrSlug, '1');
      expect(sparse.rating, 0);
      expect(sparse.backgroundImage, isNull);
      expect(sparse.hasArt, isFalse);
      expect(sparse.genres, isEmpty);
      expect(sparse.ratingLabel, '');
    });
  });

  group('offline snapshot', () {
    test('survives a JSON round trip', () {
      final original = GameSummary.from(_summaryJson());
      final restored = GameSummary.fromSnapshot(original.toSnapshot());
      expect(restored, isNotNull);
      expect(restored!.id, original.id);
      expect(restored.name, original.name);
      expect(restored.rating, original.rating);
      expect(restored.platformNames, original.platformNames);
      expect(restored.parentPlatforms.single.id, 1);
      expect(restored.genres.map((g) => g.slug), ['shooter']);
      expect(restored.backgroundImage, original.backgroundImage);
    });

    test('returns null for a payload that is not a map', () {
      expect(GameSummary.fromSnapshot(null), isNull);
      expect(GameSummary.fromSnapshot('oops'), isNull);
    });
  });

  group('GameDetail.from', () {
    test('parses the fields the detail endpoint actually embeds', () {
      final detail = GameDetail.from({
        ..._summaryJson(),
        'description_raw': 'An open-world heist game.',
        'developers': [
          {'id': 1, 'name': 'Rockstar North', 'slug': 'rockstar-north'},
        ],
        'publishers': [
          {'id': 2, 'name': 'Rockstar Games', 'slug': 'rockstar-games'},
        ],
        'reactions': {'3': 100, '4': 5},
        'alternative_names': ['GTA V', 'GTA5'],
        'movies_count': 3,
        'screenshots_count': 12,
        'achievements_count': 72,
      });

      expect(detail.summary.name, 'Grand Theft Auto V');
      expect(detail.bestDescription, 'An open-world heist game.');
      expect(detail.developers.single.name, 'Rockstar North');
      expect(detail.publishers.single.slug, 'rockstar-games');
      expect(detail.reactions, {'3': 100, '4': 5});
      expect(detail.alternativeNames, ['GTA V', 'GTA5']);
      expect(detail.hasTrailer, isTrue);
      expect(detail.galleryCount, 12);
    });

    test('falls back to the embedded short screenshots for the gallery', () {
      final detail = GameDetail.from(_summaryJson());
      expect(detail.galleryUrls, [
        'https://media.rawg.io/media/screenshots/aaa/bbb.jpg',
      ]);
    });

    test('converts description HTML when no raw text is available', () {
      final detail = GameDetail.from({
        ..._summaryJson(),
        'description_raw': null,
        'description': '<p>Heist &amp; drive.</p>',
      });
      expect(detail.bestDescription, 'Heist & drive.');
    });

    test('copyWith merges sub-endpoint results without losing the summary', () {
      final detail = GameDetail.from(_summaryJson());
      final merged = detail.copyWith(
        movies: [
          const RawgMovie(
            id: 1,
            name: 'Trailer',
            previewUrl: 'https://example.com/preview.mp4',
            qualities: {'max': 'https://example.com/a.mp4'},
          ),
        ],
      );
      expect(merged.hasTrailer, isTrue);
      expect(merged.summary.id, detail.summary.id);
      expect(detail.movies, isEmpty, reason: 'the original stays untouched');
    });
  });

  group('RawgReview.from', () {
    test('parses the platform attached to a review', () {
      final review = RawgReview.from(const {
        'id': 42,
        'text': 'A great game.',
        'rating': 5,
        'created': '2026-11-01T12:00:00',
        'platform': {'id': 4, 'name': 'PC', 'slug': 'pc'},
      });

      expect(review.platform?.id, 4);
      expect(review.platform?.name, 'PC');
      expect(review.platform?.slug, 'pc');
    });

    test('allows reviews without a platform', () {
      expect(RawgReview.from(const {'id': 1}).platform, isNull);
    });
  });

  group('ParentPlatform', () {
    test('a family from /platforms/lists/parents carries its members', () {
      final family = ParentPlatform.from(const {
        'id': 2,
        'name': 'PlayStation',
        'slug': 'playstation',
        'platforms': [
          {
            'id': 187,
            'name': 'PlayStation 5',
            'slug': 'playstation5',
            'games_count': 1571,
            'image_background': 'https://media.rawg.io/ps5.jpg',
          },
          {
            'id': 18,
            'name': 'PlayStation 4',
            'slug': 'playstation4',
            'games_count': 8000,
            'image_background': 'https://media.rawg.io/ps4.jpg',
          },
        ],
      });

      expect(family.id, 2);
      expect(family.platforms.map((p) => p.id), [187, 18]);
      expect(family.gamesCount, 9571);
      expect(family.imageBackground, 'https://media.rawg.io/ps4.jpg');
    });

    test('the slim parent_platforms[] entry inside a game still parses', () {
      final entry = ParentPlatform.from(const {
        'platform': {'id': 5, 'name': 'Microsoft', 'slug': 'microsoft'},
      });

      expect(entry.name, 'Microsoft');
      expect(entry.platforms, isEmpty);
      expect(entry.gamesCount, 0);
      expect(entry.imageBackground, isNull);
    });
  });

  group('GamePlatformDetail requirements', () {
    test('keeps each tier blob keyed as RAWG ships it', () {
      final entry = GamePlatformDetail.from(const {
        'platform': {'id': 4, 'name': 'PC', 'slug': 'pc'},
        'released_at': '2013-09-17',
        'requirements': {
          'minimum': 'Minimum:OS: Windows 10 64 Bit',
          'recommended': 'Recommended:OS: Windows 11 64 Bit',
        },
      });

      expect(entry.requirements.length, 2);
      expect(entry.requirements.map((r) => r.key), ['minimum', 'recommended']);
      expect(entry.releaseYear, '2013');
    });

    test('an empty requirements object is not a requirement', () {
      final entry = GamePlatformDetail.from(const {
        'platform': {
          'id': 187,
          'name': 'PlayStation 5',
          'slug': 'playstation5',
        },
        'requirements': {},
      });

      expect(entry.requirements, isEmpty);
    });
  });
}
