import '../core/network/rawg_client.dart';
import '../core/utils/json_util.dart';
import 'models/game_models.dart';
import 'models/game_query.dart';
import 'models/media_models.dart';
import 'models/rawg_page.dart';
import 'models/references.dart';

/// The typed surface over RAWG's *live* public API.
///
/// Endpoint reality check (verified with the key, not the docs): the game
/// sub-resources that exist are screenshots, movies, reviews, achievements,
/// collections, additions, game-series, development-team, parent-games,
/// stores and reddit. `/lists/*`, `/search/suggestions`, `/feed/*`,
/// `/games/{id}/related|clips|uclips|tags|store-links|release-dates|
/// alternative-releases|versions|esrb-ratings|ratings|combined_details` and
/// every `{entity}/{id}/games` route return 404, so catalogue listings always
/// go through `/games?<filters>` instead. Single entities do answer
/// (`/platforms/{id}`, `/genres/{id}`, `/stores/{id}`, `/developers/{id}`,
/// `/publishers/{id}`, `/creators/{id}`), and tags are looked up **by slug** — `/tags/493` is a
/// 404 while `/tags/singleplayer` answers. There is no system-requirements
/// endpoint any more; the only requirements data is the free-text
/// `platforms[].requirements` blob inside `/games/{id}`, which [SpecText]
/// formats for display.
/// Catalogue entities that expose a single-item endpoint.
enum CatalogueEntity { platform, genre, tag, store, developer, publisher }

class RawgRepository {
  RawgRepository(this._client, {this.hideMature = false});

  final RawgClient _client;

  /// Global mature-content switch from settings; folded into every catalogue
  /// query so shelves, search, browse and "similar games" all honour it.
  final bool hideMature;

  static const Duration _ttlCatalogue = Duration(days: 3);
  static const Duration _ttlDetail = Duration(hours: 24);
  static const Duration _ttlList = Duration(hours: 12);

  // ------------------------------------------------------------------ games

  Future<RawgPage<GameSummary>> games(
    GameQuery query, {
    bool forceRefresh = false,
  }) async {
    final effective =
        hideMature && !query.hideMature
            ? query.copyWith(hideMature: true)
            : query;
    final json = await _get(
      'games',
      query: effective.toQueryMap(),
      ttl: _ttlList,
      forceRefresh: forceRefresh,
    );
    final page = RawgPage<GameSummary>.from(
      json,
      GameSummary.from,
      page: effective.page,
      pageSize: effective.pageSize,
    );
    if (!effective.hasLocalRefinement) return page;
    return page.map(
      page.results.where(effective.matchesLocal).toList(growable: false),
    );
  }

  Future<GameDetail> game(String idOrSlug, {bool forceRefresh = false}) async {
    final json = await _get(
      'games/$idOrSlug',
      ttl: _ttlDetail,
      forceRefresh: forceRefresh,
    );
    return GameDetail.from(json);
  }

  /// Detail plus its sub-resources, each skipped when the parent `*_count` is
  /// zero. One game page then costs 1-4 API calls instead of 7, which matters
  /// because a RAWG key only allows 1000 requests per day.
  Future<GameDetail> gameWithExtras(
    String idOrSlug, {
    bool forceRefresh = false,
  }) async {
    final detail = await game(idOrSlug, forceRefresh: forceRefresh);

    final shotList =
        detail.screenshotsCount > 0 ||
                detail.summary.shortScreenshots.isNotEmpty
            ? await _safe(
              screenshots(detail.idOrSlug),
              fallback: const <Screenshot>[],
            )
            : const <Screenshot>[];
    final movieList =
        detail.moviesCount > 0
            ? await _safe(
              movies(detail.idOrSlug),
              fallback: const <RawgMovie>[],
            )
            : const <RawgMovie>[];
    final achievementList =
        detail.achievementsCount > 0
            ? await _safe(
              achievements(detail.idOrSlug),
              fallback: const <Achievement>[],
            )
            : const <Achievement>[];
    final reviewPage =
        detail.reviewsTextCount > 0
            ? await _safe(
              gameReviews(detail.idOrSlug),
              fallback: RawgPage<RawgReview>.plain(const []),
            )
            : RawgPage<RawgReview>.plain(const []);
    final collectionList = await _safe(
      collections(detail.idOrSlug),
      fallback: const <GameCollection>[],
    );
    final additionList =
        detail.additionsCount > 0
            ? await _safe(
              additions(detail.idOrSlug),
              fallback: const <GameSummary>[],
            )
            : const <GameSummary>[];
    final seriesList =
        detail.gameSeriesCount > 0
            ? await _safe(
              gameSeries(detail.idOrSlug),
              fallback: const <GameSummary>[],
            )
            : const <GameSummary>[];
    final parentList =
        detail.parentsCount > 0
            ? await _safe(
              parentGames(detail.idOrSlug),
              fallback: const <GameSummary>[],
            )
            : const <GameSummary>[];
    final teamList =
        detail.creatorsCount > 0
            ? await _safe(
              developmentTeam(detail.idOrSlug),
              fallback: const <TeamMember>[],
            )
            : const <TeamMember>[];
    final redditList =
        detail.redditCount > 0
            ? await _safe(
              redditPosts(detail.idOrSlug),
              fallback: const <RedditPost>[],
            )
            : const <RedditPost>[];

    return detail.copyWith(
      screenshots: shotList,
      movies: movieList,
      achievements: achievementList,
      reviews: reviewPage.results,
      collections: collectionList,
      additions: additionList,
      gameSeries: seriesList,
      parentGames: parentList,
      developmentTeam: teamList,
      redditPosts: redditList,
    );
  }

  Future<List<Screenshot>> screenshots(
    String idOrSlug, {
    int pageSize = 20,
  }) async {
    final json = await _get(
      'games/$idOrSlug/screenshots',
      query: {'page_size': pageSize},
      ttl: _ttlDetail,
    );
    return Screenshot.list(json['results']);
  }

  Future<List<RawgMovie>> movies(String idOrSlug) async {
    final json = await _get('games/$idOrSlug/movies', ttl: _ttlDetail);
    return RawgMovie.list(json['results']);
  }

  Future<RawgPage<RawgReview>> gameReviews(
    String idOrSlug, {
    int page = 1,
  }) async {
    final json = await _get(
      'games/$idOrSlug/reviews',
      query: {'page': page},
      ttl: _ttlList,
    );
    return RawgPage<RawgReview>.from(json, RawgReview.from, page: page);
  }

  Future<List<Achievement>> achievements(
    String idOrSlug, {
    int pageSize = 20,
  }) async {
    final json = await _get(
      'games/$idOrSlug/achievements',
      query: {'page_size': pageSize},
      ttl: _ttlDetail,
    );
    return Achievement.list(json['results']);
  }

  Future<List<GameCollection>> collections(String idOrSlug) async {
    final json = await _get('games/$idOrSlug/collections', ttl: _ttlList);
    return GameCollection.list(json['results']);
  }

  /// Parents and add-ons; RAWG returns mini game objects here.
  Future<List<GameSummary>> additions(String idOrSlug) async {
    final json = await _get('games/$idOrSlug/additions', ttl: _ttlDetail);
    return GameSummary.list(json['results']);
  }

  /// Other titles in the same series/franchise (GTA V → GTA VI, …).
  Future<List<GameSummary>> gameSeries(
    String idOrSlug, {
    int pageSize = 12,
  }) async {
    final json = await _get(
      'games/$idOrSlug/game-series',
      query: {'page_size': pageSize},
      ttl: _ttlList,
    );
    return GameSummary.list(json['results']);
  }

  /// The base game for DLCs and alternate editions; empty for standalone titles.
  Future<List<GameSummary>> parentGames(String idOrSlug) async {
    final json = await _get('games/$idOrSlug/parent-games', ttl: _ttlList);
    return GameSummary.list(json['results']);
  }

  /// Individually credited team members (writers, producers, …) with their
  /// role names — richer than the studio-level `developers` list.
  Future<List<TeamMember>> developmentTeam(
    String idOrSlug, {
    int pageSize = 40,
  }) async {
    final json = await _get(
      'games/$idOrSlug/development-team',
      query: {'page_size': pageSize},
      ttl: _ttlDetail,
    );
    return TeamMember.list(json['results']);
  }

  /// Hot posts from the game's subreddit, newest first.
  Future<List<RedditPost>> redditPosts(
    String idOrSlug, {
    int pageSize = 10,
  }) async {
    final json = await _get(
      'games/$idOrSlug/reddit',
      query: {'page_size': pageSize},
      ttl: _ttlList,
    );
    return RedditPost.list(json['results']);
  }

  /// "Similar games". `/games/{id}/related` is gone upstream, so this uses the
  /// game's first genre — the same signal RAWG's own similar shelf relies on.
  Future<List<GameSummary>> similarGames(
    GameSummary game, {
    int pageSize = 12,
  }) async {
    if (game.genres.isEmpty) return const [];
    final page = await games(
      GameQuery(
        genres: [game.genres.first.id],
        minVotes: 20,
        pageSize: pageSize,
      ),
    );
    return page.results
        .where((g) => g.slug != game.slug)
        .take(pageSize)
        .toList();
  }

  /// Autocomplete: `/search/suggestions` no longer exists, so a small relevance
  /// search is the closest equivalent.
  Future<List<GameSummary>> autocomplete(String term) async {
    final trimmed = term.trim();
    if (trimmed.length < 2) return const [];
    final page = await games(
      GameQuery(search: trimmed, ordering: GameOrdering.matches, pageSize: 8),
    );
    return page.results;
  }

  // --------------------------------------------------------- catalogue meta

  /// `/genres` embeds 5 mini games per genre, so the Browse tab renders its
  /// shelves without any extra request.
  Future<List<Genre>> genres() async {
    final json = await _get(
      'genres',
      query: {'page_size': 40},
      ttl: _ttlCatalogue,
    );
    return Genre.list(json['results']);
  }

  Future<Genre> genre(int id) async {
    final json = await _get('genres/$id', ttl: _ttlCatalogue);
    return Genre.from(json);
  }

  Future<List<Tag>> popularTags({int pageSize = 40, int page = 1}) async {
    final json = await _get(
      'tags',
      query: {'page_size': pageSize, 'page': page},
      ttl: _ttlCatalogue,
    );
    return dedupeTags(Tag.list(json['results']));
  }

  Future<Tag> tag(String slug) async {
    final json = await _get('tags/$slug', ttl: _ttlCatalogue);
    return Tag.from(json);
  }

  /// Only 10 stores exist upstream; one page is enough.
  Future<List<Store>> stores() async {
    final json = await _get(
      'stores',
      query: {'page_size': 40},
      ttl: _ttlCatalogue,
    );
    return Store.list(json['results']);
  }

  Future<Store> store(int id) async {
    final json = await _get('stores/$id', ttl: _ttlCatalogue);
    return Store.from(json);
  }

  /// `/platforms` returns 50 items per page regardless of `page_size`.
  Future<List<Platform>> platforms() async {
    final first = await _get(
      'platforms',
      query: {'page': 1},
      ttl: _ttlCatalogue,
    );
    final items = Platform.list(first['results']);
    if (first['next'] != null) {
      final second = await _get(
        'platforms',
        query: {'page': 2},
        ttl: _ttlCatalogue,
      );
      return [...items, ...Platform.list(second['results'])];
    }
    return items;
  }

  Future<Platform> platform(String idOrSlug) async {
    final json = await _get('platforms/$idOrSlug', ttl: _ttlCatalogue);
    return Platform.from(json);
  }

  /// `/platforms/lists/parents` — the 14 console families (PC, PlayStation,
  /// Xbox, Nintendo, iOS, Android, Web …) with their member platforms. Used by
  /// the browse tab and by `?parent_platforms=` filters, which are server-side
  /// and therefore much cheaper than OR-ing a dozen platform ids.
  Future<List<ParentPlatform>> platformFamilies() async {
    final json = await _get('platforms/lists/parents', ttl: _ttlCatalogue);
    return ParentPlatform.list(json['results']);
  }

  /// `{entity}/{id}` detail: name, cover, game count and the description RAWG
  /// keeps for each catalogue entry. Tags are addressed by slug upstream
  /// (`/tags/493` is 404, `/tags/singleplayer` answers), so [slug] replaces
  /// [id] for them.
  Future<NamedEntity> catalogueEntity(
    CatalogueEntity kind, {
    int? id,
    String? slug,
  }) async {
    final path = switch (kind) {
      CatalogueEntity.tag => 'tags/${slug ?? ''}',
      CatalogueEntity.platform => 'platforms/$id',
      CatalogueEntity.genre => 'genres/$id',
      CatalogueEntity.store => 'stores/$id',
      CatalogueEntity.developer => 'developers/$id',
      CatalogueEntity.publisher => 'publishers/$id',
    };
    final json = await _get(path, ttl: _ttlCatalogue);
    return NamedEntity.from(json);
  }

  /// Both people endpoints are paged and searchable. Upstream holds ~465k
  /// developers, so the browse tab pulls one page at a time.
  Future<RawgPage<NamedEntity>> developers({int page = 1, String? search}) =>
      _people('developers', page: page, search: search);

  Future<RawgPage<NamedEntity>> publishers({int page = 1, String? search}) =>
      _people('publishers', page: page, search: search);

  /// Voice actors, composers and other credited people — the `/creators`
  /// catalogue upstream, paged and searchable like developers.
  Future<RawgPage<NamedEntity>> creators({int page = 1, String? search}) =>
      _people('creators', page: page, search: search);

  Future<RawgPage<NamedEntity>> _people(
    String entity, {
    required int page,
    String? search,
  }) async {
    final term = search?.trim();
    final json = await _get(
      entity,
      query: {
        'page': page,
        'page_size': 40,
        if (term != null && term.length >= 2) 'search': term,
      },
      ttl: _ttlCatalogue,
    );
    return RawgPage<NamedEntity>.from(json, NamedEntity.from, page: page);
  }

  Future<NamedEntity> developer(int id) async {
    final json = await _get('developers/$id', ttl: _ttlCatalogue);
    return NamedEntity.from(json);
  }

  Future<NamedEntity> publisher(int id) async {
    final json = await _get('publishers/$id', ttl: _ttlCatalogue);
    return NamedEntity.from(json);
  }

  Future<RawgPage<RawgReview>> reviews({
    int? game,
    int? platform,
    int? developer,
    int? publisher,
    int page = 1,
  }) async {
    final json = await _get(
      'reviews',
      query: {
        if (game != null) 'game': game,
        if (platform != null) 'platform': platform,
        if (developer != null) 'developer': developer,
        if (publisher != null) 'publisher': publisher,
        'page': page,
      },
      ttl: _ttlList,
    );
    return RawgPage<RawgReview>.from(json, RawgReview.from, page: page);
  }

  // ------------------------------------------------------- explore shelves

  Future<List<GameSummary>> sectionGames(
    ExploreSection section, {
    int pageSize = 20,
    bool forceRefresh = false,
  }) => games(
    section.toQuery(pageSize: pageSize),
    forceRefresh: forceRefresh,
  ).then((page) => page.results);

  // ------------------------------------------------------------- internals

  Future<JsonMap> _get(
    String path, {
    Map<String, dynamic>? query,
    Duration? ttl,
    bool forceRefresh = false,
  }) async {
    return _client.getJson(
      path,
      query: query,
      ttl: ttl,
      forceRefresh: forceRefresh,
    );
  }

  /// A missing sub-resource must never blank the whole detail screen.
  Future<T> _safe<T>(Future<T> action, {required T fallback}) async {
    try {
      return await action;
    } catch (_) {
      return fallback;
    }
  }

  /// RAWG returns the same tag in several languages with one slug.
  static List<Tag> dedupeTags(List<Tag> tags) {
    final bySlug = <String, Tag>{};
    for (final tag in tags) {
      if (tag.slug.isEmpty) continue;
      final existing = bySlug[tag.slug];
      if (existing == null ||
          (existing.language.isNotEmpty && tag.language == 'eng')) {
        bySlug[tag.slug] = tag;
      }
    }
    return bySlug.values.toList(growable: false);
  }
}

/// A home-screen shelf definition.
class ExploreSection {
  const ExploreSection({
    required this.id,
    this.ordering = GameOrdering.rating,
    this.platforms = const [],
    this.genres = const [],
    this.stores = const [],
    this.tags = const [],
    this.minVotes,
    this.upcomingOnly = false,
  });

  final String id;
  final GameOrdering ordering;
  final List<int> platforms;
  final List<int> genres;
  final List<int> stores;
  final List<String> tags;
  final int? minVotes;
  final bool upcomingOnly;

  GameQuery toQuery({int pageSize = 20}) => GameQuery(
    ordering: ordering,
    platforms: platforms,
    genres: genres,
    stores: stores,
    tags: tags,
    minVotes: minVotes,
    upcomingOnly: upcomingOnly,
    pageSize: pageSize,
  );

  @override
  bool operator ==(Object other) => other is ExploreSection && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// Home shelves, built only from parameters the live API honours.
/// Platform ids: PC 4, PS5 187, Xbox Series X|S 186, Switch 7, Android 21, iOS 3.
const List<ExploreSection> defaultExploreSections = [
  ExploreSection(id: 'trending', ordering: GameOrdering.added),
  ExploreSection(id: 'top_rated', minVotes: 100),
  ExploreSection(
    id: 'new_releases',
    ordering: GameOrdering.releasedDesc,
    platforms: [4, 187, 186, 7],
  ),
  ExploreSection(
    id: 'upcoming',
    ordering: GameOrdering.releasedAsc,
    upcomingOnly: true,
  ),
  ExploreSection(
    id: 'free_to_play',
    tags: ['free-to-play'],
    ordering: GameOrdering.added,
  ),
  ExploreSection(
    id: 'multiplayer',
    tags: ['multiplayer'],
    ordering: GameOrdering.added,
  ),
  ExploreSection(id: 'mobile', platforms: [21, 3], minVotes: 20),
  ExploreSection(id: 'indie', genres: [51]),
  ExploreSection(id: 'rpg', genres: [83]),
];
