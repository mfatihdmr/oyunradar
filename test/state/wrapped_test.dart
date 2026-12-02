import 'package:flutter_test/flutter_test.dart';
import 'package:oyunradar/data/models/game_models.dart';
import 'package:oyunradar/data/models/references.dart';
import 'package:oyunradar/state/library.dart';
import 'package:oyunradar/state/wrapped.dart';

final year = DateTime.now().year;
int millisFor(int y) => DateTime(y, 6, 15).millisecondsSinceEpoch;

GameSummary game(
  int id, {
  String? slug,
  double rating = 0,
  int playtime = 0,
  List<Genre> genres = const [],
  List<ParentPlatform> platforms = const [],
}) => GameSummary(
  id: id,
  slug: slug ?? 'game-$id',
  name: 'Game $id',
  rating: rating,
  playtime: playtime,
  genres: genres,
  parentPlatforms: platforms,
);

void main() {
  test('counts only games added during the given year', () {
    final thisYear = game(1, slug: 'new', rating: 80, playtime: 20);
    final lastYear = game(2, slug: 'old', rating: 90, playtime: 50);
    final stats = buildWrappedStats(
      library: LibraryState(
        favourites: {'new', 'old'},
        wishlist: {'new'},
        played: {'new'},
        ratings: {'new': 4.5, 'old': 5.0},
        games: {'new': thisYear, 'old': lastYear},
      ),
      addedAts: {'new': millisFor(year), 'old': millisFor(year - 1)},
      year: year,
    );

    expect(stats.addedCount, 1);
    expect(stats.games.single.slug, 'new');
    expect(stats.favourites, 1);
    expect(stats.wishlist, 1);
    expect(stats.played, 1);
    expect(stats.rated, 1);
    expect(stats.averagePlaytimeHours, 20);
  });

  test('ranks genres and platforms by frequency', () {
    final rpg = Genre(id: 1, name: 'RPG', slug: 'rpg');
    final action = Genre(id: 2, name: 'Action', slug: 'action');
    final pc = ParentPlatform(id: 1, name: 'PC', slug: 'pc');
    final games = <String, GameSummary>{
      'a': game(
        1,
        slug: 'a',
        genres: [rpg, action],
        platforms: [pc],
      ),
      'b': game(2, slug: 'b', genres: [rpg], platforms: [pc]),
    };
    final stats = buildWrappedStats(
      library: LibraryState(games: games),
      addedAts: {'a': millisFor(year), 'b': millisFor(year)},
      year: year,
    );

    expect(stats.topGenres.first, ('RPG', 2));
    expect(stats.topGenres.last, ('Action', 1));
    expect(stats.topPlatforms.single, ('PC', 2));
  });

  test('picks stand-out games by user and RAWG rating', () {
    final games = <String, GameSummary>{
      'low': game(1, slug: 'low', rating: 60),
      'high': game(2, slug: 'high', rating: 95),
    };
    final stats = buildWrappedStats(
      library: LibraryState(
        games: games,
        ratings: const {'low': 3.0, 'high': 5.0},
      ),
      addedAts: {'low': millisFor(year), 'high': millisFor(year)},
      year: year,
    );

    expect(stats.topUserRated?.slug, 'high');
    expect(stats.topRawgRated?.slug, 'high');
  });

  test('is empty when nothing was added this year', () {
    final stats = buildWrappedStats(
      library: LibraryState(
        favourites: {'old'},
        games: {'old': game(1, slug: 'old')},
      ),
      addedAts: {'old': millisFor(year - 2)},
      year: year,
    );
    expect(stats.isEmpty, isTrue);
    expect(stats.addedCount, 0);
  });
}
