import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/game_models.dart';
import 'library.dart';
import 'providers.dart';

/// Device-local "year in review" for the library. Everything is derived from
/// snapshots and the add-date map, so it works fully offline.
class WrappedStats {
  const WrappedStats({
    required this.year,
    required this.games,
    required this.favourites,
    required this.wishlist,
    required this.played,
    required this.rated,
    required this.averagePlaytimeHours,
    required this.topGenres,
    required this.topPlatforms,
    required this.topUserRated,
    required this.topRawgRated,
  });

  final int year;

  /// Library games first saved during [year].
  final List<GameSummary> games;
  final int favourites;
  final int wishlist;
  final int played;
  final int rated;

  /// Mean of RAWG's community playtime across [games]; 0 when unknown.
  final double averagePlaytimeHours;

  /// (label, count) pairs, most frequent first, capped at 3.
  final List<(String, int)> topGenres;
  final List<(String, int)> topPlatforms;

  /// Highest personal rating and highest RAWG rating inside [games].
  final GameSummary? topUserRated;
  final GameSummary? topRawgRated;

  int get addedCount => games.length;

  bool get isEmpty => games.isEmpty;
}

WrappedStats buildWrappedStats({
  required LibraryState library,
  required Map<String, int> addedAts,
  required int year,
}) {
  final yearSlugs = <String>{
    for (final entry in addedAts.entries)
      if (DateTime.fromMillisecondsSinceEpoch(entry.value).year == year)
        entry.key,
  };

  final games = <GameSummary>[
    for (final slug in yearSlugs)
      if (library.games[slug] case final game?) game,
  ];

  int countOf(Set<String> slugs) =>
      slugs.where(yearSlugs.contains).length;

  final genreCounts = <String, int>{};
  final platformCounts = <String, int>{};
  for (final game in games) {
    for (final genre in game.genres) {
      if (genre.name.isNotEmpty) {
        genreCounts[genre.name] = (genreCounts[genre.name] ?? 0) + 1;
      }
    }
    final families = game.parentPlatforms.isNotEmpty
        ? game.parentPlatforms.map((p) => p.name)
        : game.platforms.map((p) => p.name);
    for (final name in families.where((n) => n.isNotEmpty)) {
      platformCounts[name] = (platformCounts[name] ?? 0) + 1;
    }
  }

  List<(String, int)> topOf(Map<String, int> counts) =>
      counts.entries.map((e) => (e.key, e.value)).toList()
        ..sort(
          (a, b) =>
              b.$2 != a.$2
                  ? b.$2.compareTo(a.$2)
                  : a.$1.compareTo(b.$1),
        )
        ..length = counts.length > 3 ? 3 : counts.length;

  final playtimes = [
    for (final game in games)
      if (game.playtime > 0) game.playtime,
  ];
  final average =
      playtimes.isEmpty
          ? 0.0
          : playtimes.reduce((a, b) => a + b) / playtimes.length;

  GameSummary? topUserRated;
  var bestUser = -1.0;
  for (final entry in library.ratings.entries) {
    if (!yearSlugs.contains(entry.key)) continue;
    final game = library.games[entry.key];
    if (game == null || entry.value <= bestUser) continue;
    bestUser = entry.value;
    topUserRated = game;
  }

  GameSummary? topRawgRated;
  var bestRawg = -1.0;
  for (final game in games) {
    if (game.rating > bestRawg) {
      bestRawg = game.rating;
      topRawgRated = game;
    }
  }

  return WrappedStats(
    year: year,
    games: games,
    favourites: countOf(library.favourites),
    wishlist: countOf(library.wishlist),
    played: countOf(library.played),
    rated: countOf(library.ratings.keys.toSet()),
    averagePlaytimeHours: average,
    topGenres: topOf(genreCounts),
    topPlatforms: topOf(platformCounts),
    topUserRated: topUserRated,
    topRawgRated: topRawgRated,
  );
}

final wrappedStatsProvider = Provider<WrappedStats>((ref) {
  final library = ref.watch(libraryProvider);
  final addedAts = ref.watch(localStoreProvider).addedAts;
  return buildWrappedStats(
    library: library,
    addedAts: addedAts,
    year: DateTime.now().year,
  );
});
