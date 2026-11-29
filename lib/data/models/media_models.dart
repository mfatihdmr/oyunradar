import '../../core/utils/json_util.dart';
import 'references.dart';

/// `/games/{id}/screenshots` — `{id, image, width, height, is_deleted}`.
class Screenshot {
  const Screenshot({
    required this.id,
    required this.url,
    this.width,
    this.height,
    this.isDeleted = false,
  });

  factory Screenshot.from(JsonMap json) => Screenshot(
    id: Json.intValue(json['id']),
    url: Json.strOrEmpty(json['image']),
    width: Json.intOrNull(json['width']),
    height: Json.intOrNull(json['height']),
    isDeleted: Json.boolValue(json['is_deleted']),
  );

  static List<Screenshot> list(Object? value) =>
      Json.listOf(value, Screenshot.from);

  final int id;
  final String url;
  final int? width;
  final int? height;
  final bool isDeleted;

  double? get aspect =>
      (width == null || height == null || height == 0)
          ? null
          : width! / height!;
}

/// `/games/{id}/movies`. Trailers are hosted by the storefront, not YouTube:
/// `data` is a quality map, e.g. `{"480": …movie480.mp4, "max": …movie_max.mp4}`.
class RawgMovie {
  const RawgMovie({
    required this.id,
    required this.name,
    required this.previewUrl,
    required this.qualities,
  });

  factory RawgMovie.from(JsonMap json) {
    final data = Json.mapOrEmpty(json['data']);
    final qualities = <String, String>{};
    data.forEach((key, value) {
      final url = Json.str(value);
      if (url != null && url.startsWith('http')) qualities[key] = url;
    });
    return RawgMovie(
      id: Json.intValue(json['id']),
      name: Json.strOrEmpty(json['name']),
      previewUrl: Json.strOrEmpty(json['preview']),
      qualities: qualities,
    );
  }

  static List<RawgMovie> list(Object? value) =>
      Json.listOf(value, RawgMovie.from);

  final int id;
  final String name;
  final String previewUrl;
  final Map<String, String> qualities;

  /// `max` when present, otherwise the highest numeric resolution.
  String? get bestUrl {
    final max = qualities['max'];
    if (max != null) return max;
    final numeric =
        qualities.keys
            .where((k) => int.tryParse(k) != null)
            .map(int.parse)
            .toList()
          ..sort();
    if (numeric.isEmpty) {
      return qualities.values.isEmpty ? null : qualities.values.first;
    }
    return qualities['${numeric.last}'];
  }

  String? get lowUrl {
    final numeric =
        qualities.keys
            .where((k) => int.tryParse(k) != null)
            .map(int.parse)
            .toList()
          ..sort();
    return numeric.isEmpty ? bestUrl : qualities['${numeric.first}'];
  }

  bool get canPlay => bestUrl != null;
}

/// Filters and pagination for the catalogue-wide `/reviews` endpoint.
class ReviewQuery {
  const ReviewQuery({
    this.game,
    this.platform,
    this.developer,
    this.publisher,
    this.page = 1,
  }) : assert(page > 0);

  factory ReviewQuery.fromQueryParameters(Map<String, String> parameters) =>
      ReviewQuery(
        game: _positive(parameters['game']),
        platform: _positive(parameters['platform']),
        developer: _positive(parameters['developer']),
        publisher: _positive(parameters['publisher']),
        page: _positive(parameters['page']) ?? 1,
      );

  final int? game;
  final int? platform;
  final int? developer;
  final int? publisher;
  final int page;

  bool get hasFilters =>
      game != null ||
      platform != null ||
      developer != null ||
      publisher != null;

  ReviewQuery copyWith({
    int? game,
    int? platform,
    int? developer,
    int? publisher,
    int? page,
    bool clearGame = false,
    bool clearPlatform = false,
    bool clearDeveloper = false,
    bool clearPublisher = false,
  }) => ReviewQuery(
    game: clearGame ? null : (game ?? this.game),
    platform: clearPlatform ? null : (platform ?? this.platform),
    developer: clearDeveloper ? null : (developer ?? this.developer),
    publisher: clearPublisher ? null : (publisher ?? this.publisher),
    page: page ?? this.page,
  );

  Map<String, String> toQueryParameters() => {
    if (game != null) 'game': '$game',
    if (platform != null) 'platform': '$platform',
    if (developer != null) 'developer': '$developer',
    if (publisher != null) 'publisher': '$publisher',
    if (page != 1) 'page': '$page',
  };

  String get location {
    final parameters = toQueryParameters();
    return parameters.isEmpty
        ? '/reviews'
        : Uri(path: '/reviews', queryParameters: parameters).toString();
  }

  static int? _positive(String? value) {
    final parsed = int.tryParse(value ?? '');
    return parsed != null && parsed > 0 ? parsed : null;
  }

  @override
  bool operator ==(Object other) =>
      other is ReviewQuery &&
      other.game == game &&
      other.platform == platform &&
      other.developer == developer &&
      other.publisher == publisher &&
      other.page == page;

  @override
  int get hashCode => Object.hash(game, platform, developer, publisher, page);
}

/// Review. Two flavours exist in the live API:
///  - `/reviews`: `user` is an object, `game` is an object;
///  - `/games/{id}/reviews`: `user` is often `null` (Steam imports) and `game`
///    is a bare integer. Both are handled here.
class RawgReview {
  const RawgReview({
    required this.id,
    required this.text,
    required this.rating,
    required this.created,
    this.username,
    this.avatar,
    this.gameId,
    this.gameSlug,
    this.gameName,
    this.gameImageUrl,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.isText = true,
    this.isExternal = false,
    this.externalStore,
    this.externalAuthor,
    this.externalSource,
    this.platform,
  });

  factory RawgReview.from(JsonMap json) {
    final user = Json.map(json['user']);
    final gameAsMap = Json.map(json['game']);
    final game = gameAsMap ?? const <String, dynamic>{};
    final platform = Json.map(json['platform']);
    return RawgReview(
      id: Json.intValue(json['id']),
      username:
          user != null
              ? Json.str(user['username'])
              : Json.str(json['external_author']),
      avatar:
          user != null
              ? Json.str(user['avatar'])
              : Json.str(json['external_avatar']),
      text: _reviewText(json),
      rating: Json.doubleValue(json['rating']),
      created: Json.strOrEmpty(json['created']),
      gameId:
          gameAsMap != null
              ? Json.intOrNull(game['id'])
              : Json.intOrNull(json['game']),
      gameSlug: Json.str(game['slug']),
      gameName: Json.str(game['name']),
      gameImageUrl: Json.str(game['background_image']),
      likesCount: Json.intValue(json['likes_count']),
      commentsCount: Json.intValue(json['comments_count']),
      isText: json['is_text'] == null ? true : Json.boolValue(json['is_text']),
      isExternal: Json.boolValue(json['is_external']),
      externalStore: Json.str(Json.mapOrEmpty(json['external_store'])['name']),
      externalAuthor: Json.str(json['external_author']),
      externalSource: Json.str(json['external_source']),
      platform: platform == null ? null : PlatformRef.from(platform),
    );
  }

  static List<RawgReview> list(Object? value) =>
      Json.listOf(value, RawgReview.from);

  final int id;
  final String? username;
  final String? avatar;
  final String text;
  final double rating;
  final String created;
  final int? gameId;
  final String? gameSlug;
  final String? gameName;
  final String? gameImageUrl;
  final int likesCount;
  final int commentsCount;
  final bool isText;
  final bool isExternal;
  final String? externalStore;
  final String? externalAuthor;
  final String? externalSource;
  final PlatformRef? platform;

  String get displayName {
    final name = username ?? externalAuthor;
    if (name != null && name.isNotEmpty) return name;
    return isExternal == false ? '' : (externalStore ?? '');
  }

  static String _reviewText(JsonMap json) {
    final text = Json.str(json['text']);
    if (text != null && text.isNotEmpty) return text;
    final preview = Json.str(json['text_preview']);
    if (preview != null && preview.isNotEmpty) return preview;
    final previews =
        Json.list(json['text_previews']).map(Json.str).whereType<String>();
    return previews.join(' ');
  }
}

/// `/games/{id}/achievements` — `{id, name, description, image, percent}` and
/// `percent` arrives as a **string** (`"1.46"`).
class Achievement {
  const Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.image,
    required this.percent,
  });

  factory Achievement.from(JsonMap json) => Achievement(
    id: Json.intValue(json['id']),
    name: Json.strOrEmpty(json['name']),
    description: Json.strOrEmpty(json['description']),
    image: Json.strOrEmpty(json['image'] ?? json['image_url']),
    percent: Json.doubleValue(json['percent']),
  );

  static List<Achievement> list(Object? value) =>
      Json.listOf(value, Achievement.from);

  final int id;
  final String name;
  final String description;
  final String image;
  final double percent;

  String get percentLabel {
    final rounded = (percent * 10).round() / 10;
    return rounded == rounded.roundToDouble()
        ? '${rounded.round()}%'
        : '${rounded.toStringAsFixed(1)}%';
  }
}

/// `/games/{id}/collections` — user curated lists on RAWG.
class GameCollection {
  const GameCollection({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.gamesCount = 0,
    this.likesCount = 0,
    this.postsCount = 0,
    this.gameBackground,
    this.shareImage,
    this.created,
    this.updated,
    this.language,
    this.creator,
    this.backgrounds = const [],
    this.gameCovers = const [],
  });

  factory GameCollection.from(JsonMap json) => GameCollection(
    id: Json.intValue(json['id']),
    name: Json.strOrEmpty(json['name']),
    slug: Json.strOrEmpty(json['slug']),
    description: Json.str(json['description_raw'] ?? json['description']),
    gamesCount: Json.intValue(json['games_count']),
    likesCount: Json.intValue(json['likes_count']),
    postsCount: Json.intValue(json['posts_count']),
    gameBackground: Json.str(json['game_background']),
    shareImage: Json.str(json['share_image']),
    created: Json.str(json['created']),
    updated: Json.str(json['updated']),
    language: Json.str(json['language']),
    creator: CollectionCreator.maybeFrom(json['creator']),
    backgrounds: CollectionBackground.list(json['backgrounds']),
    gameCovers: Json.list(
      json['game_covers'],
    ).map(Json.str).whereType<String>().toList(growable: false),
  );

  static List<GameCollection> list(Object? value) =>
      Json.listOf(value, GameCollection.from);

  final int id;
  final String name;
  final String slug;
  final String? description;
  final int gamesCount;
  final int likesCount;
  final int postsCount;
  final String? gameBackground;
  final String? shareImage;
  final String? created;
  final String? updated;
  final String? language;
  final CollectionCreator? creator;
  final List<CollectionBackground> backgrounds;
  final List<String> gameCovers;

  String? get imageUrl =>
      backgrounds.isNotEmpty
          ? backgrounds.first.url
          : (shareImage ?? gameBackground);
}

class CollectionCreator {
  const CollectionCreator({
    required this.id,
    required this.username,
    this.fullName,
    this.avatar,
    this.gamesCount,
    this.collectionsCount,
  });

  static CollectionCreator? maybeFrom(Object? value) {
    final map = Json.map(value);
    if (map == null) return null;
    return CollectionCreator(
      id: Json.intValue(map['id']),
      username: Json.strOrEmpty(map['username']),
      fullName: Json.str(map['full_name']),
      avatar: Json.str(map['avatar']),
      gamesCount: Json.intOrNull(map['games_count']),
      collectionsCount: Json.intOrNull(map['collections_count']),
    );
  }

  static List<CollectionCreator> list(Object? value) =>
      Json.listOf(value, (json) => CollectionCreator.maybeFrom(json)!);

  final int id;
  final String username;
  final String? fullName;
  final String? avatar;
  final int? gamesCount;
  final int? collectionsCount;

  String get label => fullName ?? username;
}

class CollectionBackground {
  const CollectionBackground({
    required this.url,
    this.dominantColor,
    this.saturatedColor,
  });

  factory CollectionBackground.from(JsonMap json) => CollectionBackground(
    url: Json.strOrEmpty(json['url']),
    dominantColor: Json.str(json['dominant_color']),
    saturatedColor: Json.str(json['saturated_color']),
  );

  static List<CollectionBackground> list(Object? value) =>
      Json.listOf(value, CollectionBackground.from);

  final String url;
  final String? dominantColor;
  final String? saturatedColor;
}
