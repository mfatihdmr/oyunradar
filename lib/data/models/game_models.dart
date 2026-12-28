import '../../core/utils/formatters.dart';
import '../../core/utils/json_util.dart';
import 'game_query.dart';
import 'media_models.dart';
import 'references.dart';

/// Compact game as returned by list endpoints (30 keys in the live payload).
class GameSummary implements GameSummaryLike {
  const GameSummary({
    required this.id,
    required this.slug,
    required this.name,
    this.release,
    this.backgroundImage,
    this.backgroundImageAdditional,
    this.rating = 0,
    this.ratingTop = 0,
    this.ratingsCount = 0,
    this.added = 0,
    this.playtime = 0,
    this.metacritic,
    this.tba = false,
    this.suggestionsCount = 0,
    this.reviewsCount = 0,
    this.reviewsTextCount = 0,
    this.updated,
    this.score,
    this.platforms = const [],
    this.parentPlatforms = const [],
    this.stores = const [],
    this.genres = const [],
    this.tags = const [],
    this.ratings = const [],
    this.addedByStatus,
    this.esrbRating,
    this.shortScreenshots = const [],
    this.dominantColor,
    this.saturatedColor,
  });

  factory GameSummary.from(JsonMap json) {
    final release = Json.str(json['released']);
    return GameSummary(
      id: Json.intValue(json['id']),
      slug: Json.strOrEmpty(json['slug']),
      name: Json.strOrEmpty(json['name']),
      release: release,
      backgroundImage: Json.str(json['background_image']),
      backgroundImageAdditional: Json.str(json['background_image_additional']),
      rating: Json.doubleValue(json['rating']),
      ratingTop: Json.intValue(json['rating_top']),
      ratingsCount: Json.intValue(json['ratings_count']),
      added: Json.intValue(json['added']),
      playtime: Json.intValue(json['playtime']),
      metacritic: Json.intOrNull(json['metacritic']),
      tba: Json.boolValue(json['tba']),
      suggestionsCount: Json.intValue(json['suggestions_count']),
      reviewsCount: Json.intValue(json['reviews_count']),
      reviewsTextCount: Json.intValue(json['reviews_text_count']),
      updated: Json.str(json['updated']),
      score: Json.doubleOrNull(json['score']),
      platforms: PlatformRef.list(json['platforms']),
      parentPlatforms: ParentPlatform.list(json['parent_platforms']),
      stores: StoreRef.list(json['stores']),
      genres: Genre.list(json['genres']),
      // Live tags include non-English duplicates; keep one per slug.
      tags: _uniqueTags(json['tags']),
      ratings: RatingBucket.list(json['ratings']),
      addedByStatus: AddedByStatus.maybeFrom(json['added_by_status']),
      esrbRating: EsrbRating.maybeFrom(json['esrb_rating']),
      shortScreenshots: ShortScreenshot.list(json['short_screenshots']),
      dominantColor: _hex(json['dominant_color']),
      saturatedColor: _hex(json['saturated_color']),
    );
  }

  static List<GameSummary> list(Object? value) =>
      Json.listOf(value, GameSummary.from);

  final int id;
  final String slug;
  final String name;
  final String? release;
  final String? backgroundImage;
  final String? backgroundImageAdditional;
  @override
  final double rating;
  final int ratingTop;
  @override
  final int ratingsCount;
  final int added;
  final int playtime;
  final int? metacritic;
  final bool tba;
  final int suggestionsCount;
  final int reviewsCount;
  final int reviewsTextCount;
  final String? updated;
  final double? score;
  final List<PlatformRef> platforms;
  final List<ParentPlatform> parentPlatforms;
  final List<StoreRef> stores;
  final List<Genre> genres;
  final List<Tag> tags;
  final List<RatingBucket> ratings;
  final AddedByStatus? addedByStatus;
  final EsrbRating? esrbRating;
  final List<ShortScreenshot> shortScreenshots;
  final String? dominantColor;
  final String? saturatedColor;

  @override
  int? get releaseYear => releaseDate?.toLocal().year;

  /// ESRB Mature/Adult only; used by the kid-safe switch in settings.
  @override
  bool get isMature =>
      (esrbRating?.isMature ?? false) ||
      tags.any((tag) => _matureTagSlugs.contains(tag.slug));

  bool get hasArt => backgroundImage != null;

  DateTime? get releaseDate => Json.date(release);

  @override
  bool get isUpcoming =>
      tba || (releaseDate != null && releaseDate!.isAfter(DateTime.now()));

  String get yearLabel {
    final parsed = releaseDate;
    if (parsed == null) return 'TBA';
    return '${parsed.toLocal().year}';
  }

  List<String> get platformNames => platforms
      .map((p) => p.name)
      .where((n) => n.isNotEmpty)
      .toList(growable: false);

  List<String> get storeNames => stores
      .map((s) => s.store.name)
      .where((n) => n.isNotEmpty)
      .toList(growable: false);

  /// Main rating bucket label (`exceptional`, `recommended`, `meh`, `skip`).
  String get ratingLabel {
    if (ratings.isEmpty) return '';
    final best = ratings.reduce((a, b) => a.count >= b.count ? a : b);
    return best.title;
  }

  /// Slug is the stable identifier for detail routes; id is the fallback for
  /// the handful of records that ship without one.
  String get idOrSlug => slug.isNotEmpty ? slug : '$id';

  @override
  bool operator ==(Object other) => other is GameSummary && other.id == id;

  @override
  int get hashCode => id.hashCode;

  GameDetail get asDetail => GameDetail(summary: this);

  /// Small snapshot stored on device for favourites/history; keeps RAWG data
  /// readable even when the request quota is spent.
  JsonMap toSnapshot() => {
    'id': id,
    'slug': slug,
    'name': name,
    'released': release,
    'tba': tba,
    'background_image': backgroundImage,
    'rating': rating,
    'ratings_count': ratingsCount,
    'added': added,
    'playtime': playtime,
    'metacritic': metacritic,
    'platforms':
        platforms
            .map(
              (p) => {
                'platform': {'id': p.id, 'name': p.name, 'slug': p.slug},
              },
            )
            .toList(),
    'parent_platforms':
        parentPlatforms
            .map(
              (p) => {
                'platform': {'id': p.id, 'name': p.name, 'slug': p.slug},
              },
            )
            .toList(),
    'genres':
        genres
            .map((g) => {'id': g.id, 'name': g.name, 'slug': g.slug})
            .toList(),
    'short_screenshots':
        shortScreenshots.map((s) => {'id': s.id, 'image': s.image}).toList(),
  };

  static GameSummary? fromSnapshot(Object? json) {
    final map = Json.map(json);
    if (map == null) return null;
    return GameSummary.from(map);
  }

  static List<Tag> _uniqueTags(Object? value) {
    final bySlug = <String, Tag>{};
    for (final tag in Tag.list(value)) {
      if (tag.slug.isEmpty) continue;
      final existing = bySlug[tag.slug];
      // Prefer English entries when RAWG returns translations.
      if (existing == null ||
          (existing.language.isNotEmpty && tag.language == 'eng')) {
        bySlug[tag.slug] = tag;
      }
    }
    return bySlug.values.toList(growable: false);
  }

  /// RAWG sends colours without `#`; Flutter needs the hash.
  static String? _hex(Object? value) {
    final text = Json.str(value);
    if (text == null) return null;
    return text.startsWith('#') ? text : '#$text';
  }
}

/// RAWG tags that mark adult content even when no ESRB rating exists; most
/// uncensored releases ship `esrb_rating: null`, so tags carry the signal.
const _matureTagSlugs = {
  'nsfw',
  'nudity',
  'sexual-content',
  'hentai',
  'khentai',
  'eroge',
  'ieroge',
  'ecchi',
  'adult',
};

/// `/games/{id}` detail. The live payload does NOT embed screenshots, movies,
/// reviews, achievements or collections — only `*_count` scalars — so those
/// arrays are fetched from their own endpoints and merged with `merge*()`.
class GameDetail {
  GameDetail({
    required this.summary,
    this.nameOriginal,
    this.description,
    this.descriptionRaw,
    this.website,
    this.redditUrl,
    this.redditName,
    this.redditDescription,
    this.redditLogo,
    this.redditCount = 0,
    this.twitchCount = 0,
    this.youtubeCount = 0,
    this.metacriticUrl,
    this.metacriticPlatformScores = const [],
    this.alternativeNames = const [],
    this.platformDetails = const [],
    this.storeDetails = const [],
    this.developers = const [],
    this.publishers = const [],
    this.reactions = const {},
    this.clip,
    this.screenshotsCount = 0,
    this.moviesCount = 0,
    this.creatorsCount = 0,
    this.achievementsCount = 0,
    this.parentAchievementsCount = 0,
    this.additionsCount = 0,
    this.parentsCount = 0,
    this.gameSeriesCount = 0,
    this.screenshots = const [],
    this.movies = const [],
    this.reviews = const [],
    this.achievements = const [],
    this.collections = const [],
    this.additions = const [],
    this.gameSeries = const [],
    this.parentGames = const [],
    this.developmentTeam = const [],
    this.redditPosts = const [],
  });

  factory GameDetail.from(JsonMap json) {
    final summary = GameSummary.from(json);
    return GameDetail(
      summary: summary,
      nameOriginal: Json.str(json['name_original']),
      description: Json.str(json['description']),
      descriptionRaw: Json.str(json['description_raw']),
      website: Json.str(json['website']),
      redditUrl: Json.str(json['reddit_url']),
      redditName: Json.str(json['reddit_name']),
      redditDescription: Json.str(json['reddit_description']),
      redditLogo: Json.str(json['reddit_logo']),
      redditCount: Json.intValue(json['reddit_count']),
      twitchCount: Json.intValue(json['twitch_count']),
      youtubeCount: Json.intValue(json['youtube_count']),
      metacriticUrl: Json.str(json['metacritic_url']),
      metacriticPlatformScores: MetacriticPlatformScore.list(
        json['metacritic_platforms'],
      ),
      alternativeNames: Json.list(
        json['alternative_names'],
      ).map(Json.str).whereType<String>().toList(growable: false),
      platformDetails: GamePlatformDetail.list(json['platforms']),
      storeDetails: GameStoreEntry.list(json['stores']),
      developers: NamedEntity.list(json['developers']),
      publishers: NamedEntity.list(json['publishers']),
      reactions: _reactions(json['reactions']),
      clip: GameClip.maybeFrom(json['clip']),
      screenshotsCount: Json.intValue(json['screenshots_count']),
      moviesCount: Json.intValue(json['movies_count']),
      creatorsCount: Json.intValue(json['creators_count']),
      achievementsCount: Json.intValue(json['achievements_count']),
      parentAchievementsCount: Json.intValue(json['parent_achievements_count']),
      additionsCount: Json.intValue(json['additions_count']),
      parentsCount: Json.intValue(json['parents_count']),
      gameSeriesCount: Json.intValue(json['game_series_count']),
    );
  }

  final GameSummary summary;
  final String? nameOriginal;
  final String? description;
  final String? descriptionRaw;
  final String? website;
  final String? redditUrl;
  final String? redditName;
  final String? redditDescription;
  final String? redditLogo;
  final int redditCount;
  final int twitchCount;
  final int youtubeCount;
  final String? metacriticUrl;
  final List<MetacriticPlatformScore> metacriticPlatformScores;
  final List<String> alternativeNames;
  final List<GamePlatformDetail> platformDetails;
  final List<GameStoreEntry> storeDetails;
  final List<NamedEntity> developers;
  final List<NamedEntity> publishers;
  final Map<String, int> reactions;
  final GameClip? clip;
  final int screenshotsCount;
  final int moviesCount;
  final int creatorsCount;
  final int achievementsCount;
  final int parentAchievementsCount;
  final int additionsCount;
  final int parentsCount;
  final int gameSeriesCount;

  // merged lazily from sub-endpoints
  final List<Screenshot> screenshots;
  final List<RawgMovie> movies;
  final List<RawgReview> reviews;
  final List<Achievement> achievements;
  final List<GameCollection> collections;
  final List<GameSummary> additions;
  final List<GameSummary> gameSeries;
  final List<GameSummary> parentGames;
  final List<TeamMember> developmentTeam;
  final List<RedditPost> redditPosts;

  String get idOrSlug => summary.idOrSlug;

  /// The detail payload reports review counts on the summary fields.
  int get reviewsTextCount => summary.reviewsTextCount;

  bool get hasTrailer => movies.isNotEmpty || moviesCount > 0;

  int get galleryCount =>
      screenshots.isNotEmpty ? screenshots.length : screenshotsCount;

  /// Falls back to the summary's short screenshots when the dedicated endpoint
  /// has not been called (or its quota is spent).
  List<String> get galleryUrls {
    if (screenshots.isNotEmpty) return screenshots.map((s) => s.url).toList();
    return summary.shortScreenshots
        .map((s) => s.image)
        .where((u) => u.isNotEmpty)
        .toList(growable: false);
  }

  String? get bestDescription {
    final raw = Json.str(descriptionRaw);
    if (raw != null) return raw;
    final html = Json.str(description);
    if (html == null) return null;
    return HtmlText.plain(html);
  }

  List<EsrbRating> get ageRatings =>
      summary.esrbRating == null ? const [] : [summary.esrbRating!];

  GameDetail copyWith({
    List<Screenshot>? screenshots,
    List<RawgMovie>? movies,
    List<RawgReview>? reviews,
    List<Achievement>? achievements,
    List<GameCollection>? collections,
    List<GameSummary>? additions,
    List<GameSummary>? gameSeries,
    List<GameSummary>? parentGames,
    List<TeamMember>? developmentTeam,
    List<RedditPost>? redditPosts,
  }) => GameDetail(
    summary: summary,
    nameOriginal: nameOriginal,
    description: description,
    descriptionRaw: descriptionRaw,
    website: website,
    redditUrl: redditUrl,
    redditName: redditName,
    redditDescription: redditDescription,
    redditLogo: redditLogo,
    redditCount: redditCount,
    twitchCount: twitchCount,
    youtubeCount: youtubeCount,
    metacriticUrl: metacriticUrl,
    metacriticPlatformScores: metacriticPlatformScores,
    alternativeNames: alternativeNames,
    platformDetails: platformDetails,
    storeDetails: storeDetails,
    developers: developers,
    publishers: publishers,
    reactions: reactions,
    clip: clip,
    screenshotsCount: screenshotsCount,
    moviesCount: moviesCount,
    creatorsCount: creatorsCount,
    achievementsCount: achievementsCount,
    parentAchievementsCount: parentAchievementsCount,
    additionsCount: additionsCount,
    parentsCount: parentsCount,
    gameSeriesCount: gameSeriesCount,
    screenshots: screenshots ?? this.screenshots,
    movies: movies ?? this.movies,
    reviews: reviews ?? this.reviews,
    achievements: achievements ?? this.achievements,
    collections: collections ?? this.collections,
    additions: additions ?? this.additions,
    gameSeries: gameSeries ?? this.gameSeries,
    parentGames: parentGames ?? this.parentGames,
    developmentTeam: developmentTeam ?? this.developmentTeam,
    redditPosts: redditPosts ?? this.redditPosts,
  );

  static Map<String, int> _reactions(Object? value) {
    final map = Json.map(value);
    if (map == null) return const {};
    return map.map((key, value) => MapEntry(key, Json.intValue(value)));
  }
}

class MetacriticPlatformScore {
  const MetacriticPlatformScore({
    required this.platform,
    required this.score,
    required this.url,
  });

  factory MetacriticPlatformScore.from(JsonMap json) {
    final nested = Json.list(json['metascore']);
    final first = nested.isNotEmpty ? nested.first : null;
    final list = Json.list(json['platform']);
    final platform = list.isNotEmpty ? list.first : null;
    return MetacriticPlatformScore(
      platform: platform == null ? '' : '$platform',
      score: Json.intValue(first),
      url: Json.strOrEmpty(json['url']),
    );
  }

  static List<MetacriticPlatformScore> list(Object? value) =>
      Json.listOf(value, MetacriticPlatformScore.from);

  final String platform;
  final int score;
  final String url;
}

/// `clip` on game detail. RAWG keeps this nullable and the live shape was never
/// observed non-null, so it is parsed defensively.
class GameClip {
  const GameClip({
    required this.data,
    required this.preview,
    this.videoId,
    this.username,
  });

  static GameClip? maybeFrom(Object? value) {
    final map = Json.map(value);
    if (map == null || map.isEmpty) return null;
    final clip = Json.map(map['clip']) ?? map;
    final metadata = Json.mapOrEmpty(clip['metadata']);
    final user = Json.mapOrEmpty(clip['user']);
    final vertical = Json.strOrEmpty(clip['vertical']);
    final full = Json.strOrEmpty(clip['full']);
    final preview = Json.strOrEmpty(clip['preview'] ?? metadata['preview']);
    if (vertical.isEmpty && full.isEmpty && preview.isEmpty) return null;
    return GameClip(
      data: full.isNotEmpty ? full : vertical,
      preview: preview,
      videoId: Json.str(clip['clip_id'] ?? clip['id']),
      username: Json.str(user['username']),
    );
  }

  final String data;
  final String preview;
  final String? videoId;
  final String? username;
}

/// `/games/{id}/development-team` entry: a credited person plus the role
/// names they held on this game (`writer`, `producer`, …).
class TeamMember {
  const TeamMember({
    required this.id,
    required this.name,
    required this.slug,
    this.image,
    this.positions = const [],
  });

  factory TeamMember.from(JsonMap json) => TeamMember(
    id: Json.intValue(json['id']),
    name: Json.strOrEmpty(json['name']),
    slug: Json.strOrEmpty(json['slug']),
    image: Json.str(json['image']),
    positions:
        Json.list(
          json['positions'],
        ).map((p) => Json.strOrEmpty(Json.mapOrEmpty(p)['name'])).where(
          (n) => n.isNotEmpty,
        ).toList(growable: false),
  );

  static List<TeamMember> list(Object? value) =>
      Json.listOf(value, TeamMember.from);

  final int id;
  final String name;
  final String slug;
  final String? image;
  final List<String> positions;
}

/// `/games/{id}/reddit` post. `text` arrives as HTML; [excerpt] is plain.
class RedditPost {
  const RedditPost({
    required this.id,
    required this.title,
    this.excerpt,
    this.url,
    this.image,
    this.username,
    this.usernameUrl,
    this.created,
  });

  factory RedditPost.from(JsonMap json) {
    final text = Json.strOrEmpty(json['text']);
    final image = Json.str(json['image']);
    return RedditPost(
      id: Json.str(json['id']) ?? '',
      title: Json.strOrEmpty(json['name']),
      excerpt: text.isEmpty ? null : HtmlText.plain(text),
      url: Json.str(json['url']),
      image: image == 'None' ? null : image,
      username: Json.str(json['username']),
      usernameUrl: Json.str(json['username_url']),
      created: Json.date(json['created']),
    );
  }

  static List<RedditPost> list(Object? value) =>
      Json.listOf(value, RedditPost.from);

  final String id;
  final String title;
  final String? excerpt;
  final String? url;
  final String? image;
  final String? username;
  final String? usernameUrl;
  final DateTime? created;
}

/// Embedded `short_screenshots[]` on list items.
class ShortScreenshot {
  const ShortScreenshot({required this.id, required this.image});

  factory ShortScreenshot.from(JsonMap json) => ShortScreenshot(
    id: Json.intValue(json['id']),
    image: Json.strOrEmpty(json['image']),
  );

  static List<ShortScreenshot> list(Object? value) =>
      Json.listOf(value, ShortScreenshot.from);

  final int id;
  final String image;
}
