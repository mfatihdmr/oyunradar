import 'package:flutter_test/flutter_test.dart';
import 'package:oyunradar/core/config/app_config.dart';
import 'package:oyunradar/data/models/game_models.dart';
import 'package:oyunradar/data/models/game_query.dart';
import 'package:oyunradar/data/models/references.dart';
import 'package:oyunradar/state/games.dart';
import 'package:oyunradar/state/library.dart';

GameSummary _game(
  int id, {
  List<int> genres = const [],
  List<int> parents = const [],
  List<int> platforms = const [],
}) => GameSummary(
  id: id,
  slug: 'game-$id',
  name: 'Game $id',
  genres: [
    for (final genre in genres)
      Genre(id: genre, name: 'Genre $genre', slug: 'genre-$genre'),
  ],
  parentPlatforms: [
    for (final parent in parents)
      ParentPlatform(
        id: parent,
        name: 'Parent $parent',
        slug: 'parent-$parent',
      ),
  ],
  platforms: [
    for (final platform in platforms)
      PlatformRef(
        id: platform,
        name: 'Platform $platform',
        slug: 'platform-$platform',
      ),
  ],
);

void main() {
  test('an empty library does not produce a generic recommendation query', () {
    expect(forYouQuery(const LibraryState()), isNull);
  });

  test('favourites carry more weight than played games', () {
    final library = LibraryState(
      favourites: {'game-1'},
      played: {'game-2'},
      games: {
        'game-1': _game(1, genres: [10], platforms: [4]),
        'game-2': _game(2, genres: [20], platforms: [187]),
      },
    );

    final query = forYouQuery(library)!;
    expect(query.genres, [10, 20]);
    expect(query.platforms, [4, 187]);
    expect(query.parentPlatforms, isEmpty);
    expect(query.ordering, GameOrdering.rating);
    expect(query.minVotes, 20);
    expect(query.pageSize, AppConfig.pageSize);
  });

  test('platform families are preferred and taste signals are capped', () {
    final library = LibraryState(
      favourites: {'game-1'},
      played: {'game-2'},
      games: {
        'game-1': _game(
          1,
          genres: [10, 11, 12, 13],
          parents: [1],
          platforms: [4],
        ),
        'game-2': _game(
          2,
          genres: [20, 21, 22],
          parents: [2],
          platforms: [187],
        ),
      },
    );

    final query = forYouQuery(library)!;
    expect(query.genres, [10, 11, 12]);
    expect(query.parentPlatforms, [1, 2]);
    expect(query.platforms, isEmpty);
  });

  test('specific platforms are used when old snapshots have no families', () {
    final library = LibraryState(
      favourites: {'game-1'},
      games: {
        'game-1': _game(1, genres: [10], platforms: [4, 187]),
      },
    );

    expect(forYouQuery(library)!.platforms, [4, 187]);
  });

  test(
    'missing snapshots and missing taste metadata do not create a query',
    () {
      expect(forYouQuery(const LibraryState(favourites: {'missing'})), isNull);
      expect(
        forYouQuery(
          LibraryState(favourites: {'game-1'}, games: {'game-1': _game(1)}),
        ),
        isNull,
      );
    },
  );
}
