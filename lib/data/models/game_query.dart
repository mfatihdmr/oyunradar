import '../../core/utils/json_util.dart';

/// Sort orders. The ones marked "verified live" change the result set on the
/// current API; RAWG silently ignores unknown ordering keys, so the rest fall
/// back to relevance order instead of erroring.
enum GameOrdering {
  rating('-rating'),
  added('-added'),
  releasedDesc('-released'),
  releasedAsc('released'),
  metacritic('-metacritic'),
  ratingsCount('-ratings_count'),
  playtime('-playtime'),
  nameAsc('name'),
  nameDesc('-name'),
  createdDesc('-created'),
  updatedDesc('-updated'),
  matches('matches');

  const GameOrdering(this.value);

  final String value;

  static GameOrdering fromValue(String? value) => GameOrdering.values.firstWhere(
        (o) => o.value == value,
        orElse: () => GameOrdering.rating,
      );
}

/// Filter + sort state for game lists.
///
/// IMPORTANT (verified against the live API, not the docs): only these params
/// actually affect the response — `search`, `platforms`, `stores`, `genres`,
/// `tags`, `developers`, `publishers`, `parent_platforms`, `creators`,
/// `dates`, `ordering`, `page`, `page_size`. `ratings`, `ratings_count`,
/// `released`, `tba`, `esrb_ratings`, `added`, `non-eu`, `search_terms` and
/// `matches` are accepted but **ignored**. Rating / vote / upcoming filters
/// below are applied on the client after each page is fetched; release-year
/// filters go through `dates` server-side so pagination stays correct.
class GameQuery {
  const GameQuery({
    this.search,
    this.ordering = GameOrdering.rating,
    this.platforms = const [],
    this.parentPlatforms = const [],
    this.stores = const [],
    this.genres = const [],
    this.tags = const [],
    this.developers = const [],
    this.publishers = const [],
    this.creators = const [],
    this.page = 1,
    this.pageSize = 20,
    this.minRating,
    this.minVotes,
    this.yearFrom,
    this.yearTo,
    this.upcomingOnly = false,
    this.hideMature = false,
  });

  final String? search;
  final GameOrdering ordering;
  final List<int> platforms;
  final List<int> parentPlatforms;
  final List<int> stores;
  final List<int> genres;
  final List<String> tags;
  final List<int> developers;
  final List<int> publishers;
  final List<int> creators;
  final int page;
  final int pageSize;

  // server-side via `dates`, still re-checked locally for safety
  final int? yearFrom;
  final int? yearTo;

  // client-side refinements
  final double? minRating;
  final int? minVotes;
  final bool upcomingOnly;
  final bool hideMature;

  bool get hasSearch => (search ?? '').trim().length >= 2;

  Map<String, dynamic> toQueryMap() => {
        if (hasSearch) 'search': search!.trim(),
        if (ordering != GameOrdering.matches || hasSearch) 'ordering': ordering.value,
        if (platforms.isNotEmpty) 'platforms': platforms.join(','),
        if (parentPlatforms.isNotEmpty) 'parent_platforms': parentPlatforms.join(','),
        if (stores.isNotEmpty) 'stores': stores.join(','),
        if (genres.isNotEmpty) 'genres': genres.join(','),
        if (tags.isNotEmpty) 'tags': tags.join(','),
        if (developers.isNotEmpty) 'developers': developers.join(','),
        if (publishers.isNotEmpty) 'publishers': publishers.join(','),
        if (creators.isNotEmpty) 'creators': creators.join(','),
        if (yearFrom != null || yearTo != null)
          'dates':
              '${yearFrom ?? 1970}-01-01,${yearTo ?? 2100}-12-31',
        'page': page,
        // RAWG clamps to 40; asking for more just wastes a call.
        'page_size': pageSize > 40 ? 40 : pageSize,
      };

  JsonMap debugJson() => Json.mapOrEmpty(toQueryMap());

  GameQuery copyWith({
    String? search,
    GameOrdering? ordering,
    List<int>? platforms,
    List<int>? parentPlatforms,
    List<int>? stores,
    List<int>? genres,
    List<String>? tags,
    List<int>? developers,
    List<int>? publishers,
    List<int>? creators,
    int? page,
    int? pageSize,
    double? minRating,
    int? minVotes,
    int? yearFrom,
    int? yearTo,
    bool? upcomingOnly,
    bool? hideMature,
    bool clearSearch = false,
    bool clearRating = false,
    bool clearVotes = false,
    bool clearYears = false,
  }) =>
      GameQuery(
        search: clearSearch ? null : (search ?? this.search),
        ordering: ordering ?? this.ordering,
        platforms: platforms ?? this.platforms,
        parentPlatforms: parentPlatforms ?? this.parentPlatforms,
        stores: stores ?? this.stores,
        genres: genres ?? this.genres,
        tags: tags ?? this.tags,
        developers: developers ?? this.developers,
        publishers: publishers ?? this.publishers,
        creators: creators ?? this.creators,
        page: page ?? this.page,
        pageSize: pageSize ?? this.pageSize,
        minRating: clearRating ? null : (minRating ?? this.minRating),
        minVotes: clearVotes ? null : (minVotes ?? this.minVotes),
        yearFrom: clearYears ? null : (yearFrom ?? this.yearFrom),
        yearTo: clearYears ? null : (yearTo ?? this.yearTo),
        upcomingOnly: upcomingOnly ?? this.upcomingOnly,
        hideMature: hideMature ?? this.hideMature,
      );

  /// Groups shown as a badge on the filter button.
  int get activeFilterCount {
    var count = 0;
    if (platforms.isNotEmpty) count++;
    if (parentPlatforms.isNotEmpty) count++;
    if (stores.isNotEmpty) count++;
    if (genres.isNotEmpty) count++;
    if (tags.isNotEmpty) count++;
    if (developers.isNotEmpty) count++;
    if (publishers.isNotEmpty) count++;
    if (creators.isNotEmpty) count++;
    if (minRating != null) count++;
    if (minVotes != null) count++;
    if (yearFrom != null || yearTo != null) count++;
    if (upcomingOnly) count++;
    if (hideMature) count++;
    return count;
  }

  bool get hasLocalRefinement =>
      minRating != null ||
      minVotes != null ||
      yearFrom != null ||
      yearTo != null ||
      upcomingOnly ||
      hideMature;

  /// Stable identity for provider keys and cache lookup.
  String get cacheKey {
    final parts = toQueryMap().entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final base = parts.map((e) => '${e.key}=${e.value}').join('&');
    return '$base|local=$minRating,$minVotes,$yearFrom,$yearTo,$upcomingOnly,$hideMature';
  }

  /// Provider family keys compare by identity, so two equal filter states must
  /// share one page of results instead of refetching.
  @override
  bool operator ==(Object other) => other is GameQuery && other.cacheKey == cacheKey;

  @override
  int get hashCode => cacheKey.hashCode;

  /// Client-side predicate applied to every fetched page.
  bool matchesLocal(GameSummaryLike game) {
    if (minRating != null && game.rating < minRating!) return false;
    if (minVotes != null && game.ratingsCount < minVotes!) return false;
    if (upcomingOnly && !game.isUpcoming) return false;
    if (yearFrom != null || yearTo != null) {
      final year = game.releaseYear;
      if (year == null) return false;
      if (yearFrom != null && year < yearFrom!) return false;
      if (yearTo != null && year > yearTo!) return false;
    }
    if (hideMature && game.isMature) return false;
    return true;
  }

}

/// Projection of the fields [GameQuery.matchesLocal] needs.
abstract class GameSummaryLike {
  double get rating;
  int get ratingsCount;
  bool get isUpcoming;
  int? get releaseYear;
  bool get isMature;
}
