import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_config.dart';
import '../data/models/game_models.dart';
import '../data/models/game_query.dart';
import '../data/models/media_models.dart';
import '../data/models/rawg_page.dart';
import '../data/models/references.dart';
import '../data/rawg_repository.dart';
import 'library.dart';
import 'providers.dart';

class GameListState {
  const GameListState({
    required this.items,
    this.count = 0,
    this.page = 1,
    this.pageSize = AppConfig.pageSize,
    this.hasMore = false,
    this.loadingMore = false,
    this.loadMoreError,
    this.loadMoreStackTrace,
  });

  final List<GameSummary> items;
  final int count;
  final int page;
  final int pageSize;
  final bool hasMore;
  final bool loadingMore;
  final Object? loadMoreError;
  final StackTrace? loadMoreStackTrace;

  bool get isEmpty => items.isEmpty;

  GameListState copyWith({
    List<GameSummary>? items,
    int? count,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    Object? loadMoreError,
    StackTrace? loadMoreStackTrace,
    bool clearLoadMoreError = false,
  }) => GameListState(
    items: items ?? this.items,
    count: count ?? this.count,
    page: page ?? this.page,
    pageSize: pageSize,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    loadMoreError:
        clearLoadMoreError ? null : (loadMoreError ?? this.loadMoreError),
    loadMoreStackTrace:
        clearLoadMoreError
            ? null
            : (loadMoreStackTrace ?? this.loadMoreStackTrace),
  );
}

class GameListNotifier
    extends AutoDisposeFamilyAsyncNotifier<GameListState, GameQuery> {
  @override
  Future<GameListState> build(GameQuery arg) async {
    final repo = ref.watch(rawgRepositoryProvider);
    var page = await repo.games(arg);
    var emptyPages = 0;
    while (page.results.isEmpty && page.hasMore && emptyPages < 2) {
      page = await repo.games(arg.copyWith(page: page.page + 1));
      emptyPages++;
    }
    return _stateFromPage(page);
  }

  GameListState _stateFromPage(RawgPage<GameSummary> page) => GameListState(
    items: page.results,
    count: page.count,
    page: page.page,
    pageSize: page.pageSize,
    hasMore: page.hasMore,
  );

  /// Appends the next page; duplicates across pages are dropped by id.
  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || current.loadingMore || !current.hasMore) return;
    state = AsyncData(
      current.copyWith(loadingMore: true, clearLoadMoreError: true),
    );
    try {
      final next = await ref
          .read(rawgRepositoryProvider)
          .games(arg.copyWith(page: current.page + 1));
      final seen = current.items.map((g) => g.id).toSet();
      state = AsyncData(
        GameListState(
          items: [
            ...current.items,
            ...next.results.where((g) => seen.add(g.id)),
          ],
          count: next.count,
          page: next.page,
          pageSize: next.pageSize,
          hasMore: next.hasMore,
        ),
      );
    } catch (error, stackTrace) {
      state = AsyncData(
        current.copyWith(
          loadingMore: false,
          loadMoreError: error,
          loadMoreStackTrace: stackTrace,
        ),
      );
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading<GameListState>().copyWithPrevious(state);
    try {
      final page = await ref
          .read(rawgRepositoryProvider)
          .games(arg, forceRefresh: true);
      state = AsyncData(_stateFromPage(page));
    } catch (error, stackTrace) {
      state = AsyncError<GameListState>(
        error,
        stackTrace,
      ).copyWithPrevious(state);
    }
  }
}

final gameListProvider = AsyncNotifierProvider.autoDispose
    .family<GameListNotifier, GameListState, GameQuery>(GameListNotifier.new);

/// Horizontal shelf on the explore screen: one page, no pagination.
final shelfProvider = FutureProvider.autoDispose
    .family<List<GameSummary>, ExploreSection>(
      (ref, section) => ref
          .watch(rawgRepositoryProvider)
          .sectionGames(section, pageSize: AppConfig.pageSize),
    );

/// A single page_size=1 call, cached for days; powers the "N games" figure on
/// the explore header without touching the shelf quota.
final databaseSizeProvider = FutureProvider<int>((ref) async {
  final page = await ref
      .watch(rawgRepositoryProvider)
      .games(const GameQuery(pageSize: 1, ordering: GameOrdering.added));
  return page.count;
});

final gameDetailProvider = FutureProvider.autoDispose
    .family<GameDetail, String>(
      (ref, idOrSlug) =>
          ref.watch(rawgRepositoryProvider).gameWithExtras(idOrSlug),
    );

final localGameDetailProvider = Provider.autoDispose
    .family<GameDetail?, String>((ref, idOrSlug) {
      final games = ref.watch(libraryProvider).games;
      final direct = games[idOrSlug];
      if (direct != null) return direct.asDetail;
      for (final game in games.values) {
        if (game.idOrSlug == idOrSlug || '${game.id}' == idOrSlug) {
          return game.asDetail;
        }
      }
      return null;
    });

/// RAWG has no `/related` endpoint, so "similar" is a genre + platform match.
final similarGamesProvider = FutureProvider.autoDispose
    .family<List<GameSummary>, GameSummary>(
      (ref, game) =>
          ref.watch(rawgRepositoryProvider).similarGames(game, pageSize: 12),
    );

GameQuery? forYouQuery(
  LibraryState library, {
  int pageSize = AppConfig.pageSize,
}) {
  final seedWeights = <String, int>{};
  for (final slug in library.favourites) {
    seedWeights.update(slug, (weight) => weight + 3, ifAbsent: () => 3);
  }
  for (final slug in library.played) {
    seedWeights.update(slug, (weight) => weight + 1, ifAbsent: () => 1);
  }
  if (seedWeights.isEmpty) return null;

  final genreWeights = <int, int>{};
  final parentPlatformWeights = <int, int>{};
  final platformWeights = <int, int>{};
  for (final seed in seedWeights.entries) {
    final game = library.games[seed.key];
    if (game == null) continue;
    for (final genre in game.genres) {
      _addWeight(genreWeights, genre.id, seed.value);
    }
    for (final platform in game.parentPlatforms) {
      _addWeight(parentPlatformWeights, platform.id, seed.value);
    }
    for (final platform in game.platforms) {
      _addWeight(platformWeights, platform.id, seed.value);
    }
  }

  final genres = _topWeightedIds(genreWeights, 3);
  final parentPlatforms = _topWeightedIds(parentPlatformWeights, 2);
  final platforms =
      parentPlatforms.isEmpty
          ? _topWeightedIds(platformWeights, 2)
          : const <int>[];
  if (genres.isEmpty && parentPlatforms.isEmpty && platforms.isEmpty) {
    return null;
  }

  return GameQuery(
    ordering: GameOrdering.rating,
    genres: genres,
    parentPlatforms: parentPlatforms,
    platforms: platforms,
    minVotes: 20,
    pageSize: pageSize,
  );
}

void _addWeight(Map<int, int> weights, int id, int weight) {
  if (id <= 0) return;
  weights.update(id, (value) => value + weight, ifAbsent: () => weight);
}

List<int> _topWeightedIds(Map<int, int> weights, int limit) {
  final ranked =
      weights.entries.toList()..sort((a, b) {
        final byWeight = b.value.compareTo(a.value);
        return byWeight != 0 ? byWeight : a.key.compareTo(b.key);
      });
  return ranked.take(limit).map((entry) => entry.key).toList(growable: false);
}

final forYouQueryProvider = Provider<GameQuery?>(
  (ref) => forYouQuery(ref.watch(libraryProvider)),
);

final forYouGamesProvider = FutureProvider.autoDispose<List<GameSummary>>((
  ref,
) async {
  final library = ref.watch(libraryProvider);
  final query = ref.watch(forYouQueryProvider);
  if (query == null) return const [];
  final page = await ref.watch(rawgRepositoryProvider).games(query);
  final excluded = <String>{
    ...library.favourites,
    ...library.wishlist,
    ...library.played,
  };
  final seen = <int>{};
  return page.results
      .where((game) => !excluded.contains(game.slug) && seen.add(game.id))
      .take(20)
      .toList(growable: false);
});

final autocompleteProvider = FutureProvider.autoDispose
    .family<List<GameSummary>, String>((ref, term) async {
      final clean = term.trim();
      if (clean.length < 2) return const [];
      return ref.watch(rawgRepositoryProvider).autocomplete(clean);
    });

final reviewsPageProvider = FutureProvider.autoDispose
    .family<RawgPage<RawgReview>, ReviewQuery>(
      (ref, query) => ref
          .watch(rawgRepositoryProvider)
          .reviews(
            game: query.game,
            platform: query.platform,
            developer: query.developer,
            publisher: query.publisher,
            page: query.page,
          ),
    );

// ------------------------------------------------------------- catalogues

final genresProvider = FutureProvider<List<Genre>>(
  (ref) => ref.watch(rawgRepositoryProvider).genres(),
);

final popularTagsProvider = FutureProvider<List<Tag>>((ref) async {
  final repo = ref.watch(rawgRepositoryProvider);
  final tags = await repo.popularTags(pageSize: 40);
  return RawgRepository.dedupeTags(tags);
});

final storesProvider = FutureProvider<List<Store>>(
  (ref) => ref.watch(rawgRepositoryProvider).stores(),
);

final platformsProvider = FutureProvider<List<Platform>>(
  (ref) => ref.watch(rawgRepositoryProvider).platforms(),
);

/// Console families (PC, PlayStation, …) behind `?parent_platforms=`.
final platformFamiliesProvider = FutureProvider<List<ParentPlatform>>(
  (ref) => ref.watch(rawgRepositoryProvider).platformFamilies(),
);

/// Header data for a catalogue list screen: `/platforms/{id}`, `/genres/{id}`,
/// `/stores/{id}`, `/tags/{slug}`, `/developers/{id}`, `/publishers/{id}`.
/// Unknown or composite targets simply get no header.
final listHeaderProvider = FutureProvider.autoDispose
    .family<NamedEntity?, ({String kind, String idOrSlug})>((ref, key) async {
      final kind = switch (key.kind) {
        'platform' => CatalogueEntity.platform,
        'genre' => CatalogueEntity.genre,
        'store' => CatalogueEntity.store,
        'tag' => CatalogueEntity.tag,
        'developer' => CatalogueEntity.developer,
        'publisher' => CatalogueEntity.publisher,
        _ => null,
      };
      if (kind == null || key.idOrSlug.isEmpty) return null;
      return ref
          .watch(rawgRepositoryProvider)
          .catalogueEntity(
            kind,
            id: int.tryParse(key.idOrSlug),
            slug: kind == CatalogueEntity.tag ? key.idOrSlug : null,
          );
    });

/// Small, rarely changing id sets used by filters and the browse screens.
final featuredPlatformIdsProvider = Provider<List<int>>(
  (ref) => RawgPlatformIds.featured,
);

enum PersonKind { developer, publisher, creator }

/// Page 1 of `/developers` is already ordered by game count upstream, which is
/// the "featured" list the browse tab shows; a term switches it to search.
final peoplePageProvider = FutureProvider.autoDispose.family<
  RawgPage<NamedEntity>,
  ({PersonKind kind, int page, String search})
>((ref, key) {
  final repo = ref.watch(rawgRepositoryProvider);
  return switch (key.kind) {
    PersonKind.developer => repo.developers(
      page: key.page,
      search: key.search.isEmpty ? null : key.search,
    ),
    PersonKind.publisher => repo.publishers(
      page: key.page,
      search: key.search.isEmpty ? null : key.search,
    ),
    PersonKind.creator => repo.creators(
      page: key.page,
      search: key.search.isEmpty ? null : key.search,
    ),
  };
});

// ------------------------------------------------------------- search state

class SearchController extends Notifier<GameQuery> {
  @override
  GameQuery build() => const GameQuery(pageSize: AppConfig.pageSize);

  void setTerm(String term) {
    final clean = term.trim();
    state =
        clean.isEmpty
            ? state.copyWith(clearSearch: true, page: 1)
            : state.copyWith(search: clean, page: 1);
  }

  void setOrdering(GameOrdering ordering) =>
      state = state.copyWith(ordering: ordering, page: 1);

  /// Applied from the filter sheet; everything except the term is replaced.
  void applyFilters({
    List<int> platforms = const [],
    List<int> parentPlatforms = const [],
    List<int> genres = const [],
    List<String> tags = const [],
    List<int> stores = const [],
    List<int> developers = const [],
    List<int> publishers = const [],
    List<int> creators = const [],
    GameOrdering? ordering,
    double? minRating,
    int? minVotes,
    int? yearFrom,
    int? yearTo,
    bool? upcomingOnly,
    bool? hideMature,
  }) {
    state = GameQuery(
      search: state.search,
      ordering: ordering ?? state.ordering,
      platforms: platforms,
      parentPlatforms: parentPlatforms,
      genres: genres,
      tags: tags,
      stores: stores,
      developers: developers,
      publishers: publishers,
      creators: creators,
      pageSize: state.pageSize,
      minRating: minRating,
      minVotes: minVotes,
      yearFrom: yearFrom,
      yearTo: yearTo,
      upcomingOnly: upcomingOnly ?? false,
      hideMature: hideMature ?? false,
    );
  }

  void reset() => state = const GameQuery(pageSize: AppConfig.pageSize);

  /// Used by the filter sheet, which builds the whole query at once.
  void replace(GameQuery next) => state = next;

  /// Used by a shelf "see all": keep the section sort, drop the local paging.
  void openSection(ExploreSection section) {
    state = section.toQuery(pageSize: AppConfig.pageSize);
  }
}

final searchControllerProvider = NotifierProvider<SearchController, GameQuery>(
  SearchController.new,
);

/// Live text used for suggestions; kept separate from the applied query so a
/// keystroke never re-runs the main search.
final suggestionTermProvider = StateProvider<String>((ref) => '');
