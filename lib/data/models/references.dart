import '../../core/utils/json_util.dart';

/// An entity RAWG returns in the `{id, name, slug, games_count, image_background}`
/// shape: genres, tags, stores, developers, publishers, platforms.
class NamedEntity {
  const NamedEntity({
    required this.id,
    required this.name,
    required this.slug,
    this.gamesCount,
    this.imageBackground,
    this.description,
  });

  factory NamedEntity.from(JsonMap json) => NamedEntity(
        id: Json.intValue(json['id']),
        name: Json.strOrEmpty(json['name']),
        slug: Json.strOrEmpty(json['slug']),
        gamesCount: Json.intOrNull(json['games_count']),
        imageBackground: Json.str(json['image_background']),
        description: Json.str(json['description']),
      );

  static List<NamedEntity> list(Object? value) => Json.listOf(value, NamedEntity.from);

  final int id;
  final String name;
  final String slug;
  final int? gamesCount;
  final String? imageBackground;
  final String? description;

  bool get isValid => name.isNotEmpty || slug.isNotEmpty;
}

/// `genres[]` list item embeds up to 5 mini games, which lets the Browse tabs
/// render a shelf without any extra `/games` request.
class Genre {
  const Genre({
    required this.id,
    required this.name,
    required this.slug,
    this.gamesCount,
    this.imageBackground,
    this.description,
    this.games = const [],
  });

  factory Genre.from(JsonMap json) => Genre(
        id: Json.intValue(json['id']),
        name: Json.strOrEmpty(json['name']),
        slug: Json.strOrEmpty(json['slug']),
        gamesCount: Json.intOrNull(json['games_count']),
        imageBackground: Json.str(json['image_background']),
        description: Json.str(json['description']),
        games: MiniGame.list(json['games']),
      );

  static List<Genre> list(Object? value) => Json.listOf(value, Genre.from);

  final int id;
  final String name;
  final String slug;
  final int? gamesCount;
  final String? imageBackground;
  final String? description;
  final List<MiniGame> games;
}

class Tag {
  const Tag({
    required this.id,
    required this.name,
    required this.slug,
    required this.language,
    this.gamesCount,
    this.imageBackground,
    this.description,
    this.games = const [],
  });

  factory Tag.from(JsonMap json) => Tag(
        id: Json.intValue(json['id']),
        name: Json.strOrEmpty(json['name']),
        slug: Json.strOrEmpty(json['slug']),
        language: Json.strOrEmpty(json['language']),
        gamesCount: Json.intOrNull(json['games_count']),
        imageBackground: Json.str(json['image_background']),
        description: Json.str(json['description']),
        games: MiniGame.list(json['games']),
      );

  static List<Tag> list(Object? value) => Json.listOf(value, Tag.from);

  final int id;
  final String name;
  final String slug;
  final String language;
  final int? gamesCount;
  final String? imageBackground;
  final String? description;
  final List<MiniGame> games;
}

class Store {
  const Store({
    required this.id,
    required this.name,
    required this.slug,
    required this.domain,
    this.gamesCount,
    this.imageBackground,
    this.description,
    this.games = const [],
  });

  factory Store.from(JsonMap json) => Store(
        id: Json.intValue(json['id']),
        name: Json.strOrEmpty(json['name']),
        slug: Json.strOrEmpty(json['slug']),
        domain: Json.strOrEmpty(json['domain']),
        gamesCount: Json.intOrNull(json['games_count']),
        imageBackground: Json.str(json['image_background']),
        description: Json.str(json['description']),
        games: MiniGame.list(json['games']),
      );

  static List<Store> list(Object? value) => Json.listOf(value, Store.from);

  final int id;
  final String name;
  final String slug;
  final String domain;
  final int? gamesCount;
  final String? imageBackground;
  final String? description;
  final List<MiniGame> games;
}

class Person {
  const Person({
    required this.id,
    required this.name,
    required this.slug,
    this.gamesCount,
    this.imageBackground,
    this.description,
  });

  factory Person.from(JsonMap json) => Person(
        id: Json.intValue(json['id']),
        name: Json.strOrEmpty(json['name']),
        slug: Json.strOrEmpty(json['slug']),
        gamesCount: Json.intOrNull(json['games_count']),
        imageBackground: Json.str(json['image_background']),
        description: Json.str(json['description']),
      );

  static List<Person> list(Object? value) => Json.listOf(value, Person.from);

  final int id;
  final String name;
  final String slug;
  final int? gamesCount;
  final String? imageBackground;
  final String? description;
}

/// `{id, slug, name, added}` — mini game embedded in genre/tag/store/platform
/// list payloads.
class MiniGame {
  const MiniGame({required this.id, required this.slug, required this.name, required this.added});

  factory MiniGame.from(JsonMap json) => MiniGame(
        id: Json.intValue(json['id']),
        slug: Json.strOrEmpty(json['slug']),
        name: Json.strOrEmpty(json['name']),
        added: Json.intValue(json['added']),
      );

  static List<MiniGame> list(Object? value) => Json.listOf(value, MiniGame.from);

  final int id;
  final String slug;
  final String name;
  final int added;
}

/// `platforms[].platform` in list items and `parent_platforms[].platform`.
class PlatformRef {
  const PlatformRef({
    required this.id,
    required this.name,
    required this.slug,
    this.gamesCount,
    this.imageBackground,
    this.image,
    this.yearStart,
    this.yearEnd,
  });

  factory PlatformRef.from(JsonMap json) {
    final platform = Json.map(json['platform']) ?? json;
    return PlatformRef(
      id: Json.intValue(platform['id']),
      name: Json.strOrEmpty(platform['name']),
      slug: Json.strOrEmpty(platform['slug']),
      gamesCount: Json.intOrNull(platform['games_count']),
      imageBackground: Json.str(platform['image_background']),
      image: Json.str(platform['image']),
      yearStart: Json.intOrNull(platform['year_start']),
      yearEnd: Json.intOrNull(platform['year_end']),
    );
  }

  static List<PlatformRef> list(Object? value) => Json.listOf(value, PlatformRef.from);

  final int id;
  final String name;
  final String slug;
  final int? gamesCount;
  final String? imageBackground;
  final String? image;
  final int? yearStart;
  final int? yearEnd;

  bool get isMobile => slug == 'android' || slug == 'ios';
}

/// `parent_platforms[]` — console families, a separate id space from platforms.
/// In `/platforms/lists/parents` each family also carries its members, which
/// the in-game `parent_platforms[]` entries do not.
class ParentPlatform {
  const ParentPlatform({
    required this.id,
    required this.name,
    required this.slug,
    this.platforms = const [],
  });

  factory ParentPlatform.from(JsonMap json) {
    final platform = Json.map(json['platform']) ?? json;
    return ParentPlatform(
      id: Json.intValue(platform['id']),
      name: Json.strOrEmpty(platform['name']),
      slug: Json.strOrEmpty(platform['slug']),
      platforms: PlatformRef.list(json['platforms']),
    );
  }

  static List<ParentPlatform> list(Object? value) =>
      Json.listOf(value, ParentPlatform.from);

  final int id;
  final String name;
  final String slug;
  final List<PlatformRef> platforms;

  int get gamesCount =>
      platforms.fold<int>(0, (sum, p) => sum + (p.gamesCount ?? 0));

  /// The busiest member makes the best cover art for a family tile.
  String? get imageBackground {
    String? best;
    int bestCount = -1;
    for (final platform in platforms) {
      final count = platform.gamesCount ?? 0;
      if (platform.imageBackground != null && count > bestCount) {
        best = platform.imageBackground;
        bestCount = count;
      }
    }
    return best;
  }
}

/// `platforms[]` inside `/games/{id}`: adds `released_at` and `requirements`.
class GamePlatformDetail {
  const GamePlatformDetail({
    required this.platform,
    this.releasedAt,
    this.requirements = const [],
    this.playtime,
  });

  factory GamePlatformDetail.from(JsonMap json) {
    final requirements = Json.map(json['requirements']);
    return GamePlatformDetail(
      platform: PlatformRef.from(json),
      releasedAt: Json.str(json['released_at']),
      requirements: requirements == null
          ? const []
          : requirements.entries
              .map((e) => PlatformRequirement(key: e.key, text: Json.strOrEmpty(e.value)))
              .toList(growable: false),
      playtime: Json.intOrNull(json['playtime']),
    );
  }

  static List<GamePlatformDetail> list(Object? value) =>
      Json.listOf(value, GamePlatformDetail.from);

  final PlatformRef platform;
  final String? releasedAt;
  final List<PlatformRequirement> requirements;
  final int? playtime;

  String get releaseYear {
    final parsed = Json.date(releasedAt);
    return parsed == null ? '' : '${parsed.toLocal().year}';
  }
}

class PlatformRequirement {
  const PlatformRequirement({required this.key, required this.text});

  final String key;
  final String text;
}

/// `stores[]` in a list item (wrapped) vs. detail (with outer id/url).
class StoreRef {
  const StoreRef({required this.store, this.id, this.url});

  factory StoreRef.from(JsonMap json) => StoreRef(
        store: NamedEntity.from(Json.mapOrEmpty(json['store'])),
        id: Json.intOrNull(json['id']),
        url: Json.str(json['url']),
      );

  static List<StoreRef> list(Object? value) => Json.listOf(value, StoreRef.from);

  final NamedEntity store;
  final int? id;
  final String? url;
}

class GameStoreEntry {
  const GameStoreEntry({required this.store, this.url});

  factory GameStoreEntry.from(JsonMap json) => GameStoreEntry(
        store: Store.from(Json.mapOrEmpty(json['store'])),
        url: Json.str(json['url']),
      );

  static List<GameStoreEntry> list(Object? value) => Json.listOf(value, GameStoreEntry.from);

  final Store store;
  final String? url;
}

class EsrbRating {
  const EsrbRating({required this.id, required this.name, required this.slug});

  factory EsrbRating.from(JsonMap json) => EsrbRating(
        id: Json.intValue(json['id']),
        name: Json.strOrEmpty(json['name']),
        slug: Json.strOrEmpty(json['slug']),
      );

  static EsrbRating? maybeFrom(Object? value) {
    final map = Json.map(value);
    return map == null ? null : EsrbRating.from(map);
  }

  static List<EsrbRating> list(Object? value) => Json.listOf(value, EsrbRating.from);

  final int id;
  final String name;
  final String slug;

  /// Age gate used to warn before showing mature art.
  int get minimumAge => switch (slug) {
        'everyone' => 0,
        'everyone-10-plus' => 10,
        'teen' => 13,
        'mature' => 17,
        'adults-only' => 18,
        _ => 0,
      };

  bool get isMature => minimumAge >= 17;
}

/// `ratings[]` buckets; RAWG only sends buckets with votes.
class RatingBucket {
  const RatingBucket({required this.id, required this.title, required this.count, this.percent});

  factory RatingBucket.from(JsonMap json) => RatingBucket(
        id: Json.intValue(json['id']),
        title: Json.strOrEmpty(json['title'] ?? json['name']),
        count: Json.intValue(json['count']),
        percent: Json.doubleOrNull(json['percent']),
      );

  static List<RatingBucket> list(Object? value) => Json.listOf(value, RatingBucket.from);

  final int id;
  final String title;
  final int count;
  final double? percent;
}

class AddedByStatus {
  const AddedByStatus({
    this.yet = 0,
    this.owned = 0,
    this.beaten = 0,
    this.toplay = 0,
    this.dropped = 0,
    this.playing = 0,
  });

  static AddedByStatus? maybeFrom(Object? value) {
    final map = Json.map(value);
    if (map == null) return null;
    return AddedByStatus(
      yet: Json.intValue(map['yet']),
      owned: Json.intValue(map['owned']),
      beaten: Json.intValue(map['beaten']),
      toplay: Json.intValue(map['toplay']),
      dropped: Json.intValue(map['dropped']),
      playing: Json.intValue(map['playing']),
    );
  }

  final int yet;
  final int owned;
  final int beaten;
  final int toplay;
  final int dropped;
  final int playing;

  int get total => yet + owned + beaten + toplay + dropped + playing;
}

/// `/platforms` item: 50 per page, embeds `games[]`, `image`/years mostly null.
class Platform {
  const Platform({
    required this.id,
    required this.name,
    required this.slug,
    this.gamesCount,
    this.imageBackground,
    this.image,
    this.description,
    this.yearStart,
    this.yearEnd,
    this.games = const [],
  });

  factory Platform.from(JsonMap json) => Platform(
        id: Json.intValue(json['id']),
        name: Json.strOrEmpty(json['name']),
        slug: Json.strOrEmpty(json['slug']),
        gamesCount: Json.intOrNull(json['games_count']),
        imageBackground: Json.str(json['image_background']),
        image: Json.str(json['image']),
        description: Json.str(json['description']),
        yearStart: Json.intOrNull(json['year_start']),
        yearEnd: Json.intOrNull(json['year_end']),
        games: MiniGame.list(json['games']),
      );

  static List<Platform> list(Object? value) => Json.listOf(value, Platform.from);

  final int id;
  final String name;
  final String slug;
  final int? gamesCount;
  final String? imageBackground;
  final String? image;
  final String? description;
  final int? yearStart;
  final int? yearEnd;
  final List<MiniGame> games;
}

/// Live RAWG platform ids (they differ from the documented ones; verified
/// against `/platforms`). Used for the filter chips and quick sections.
class RawgPlatformIds {
  const RawgPlatformIds._();

  static const int xboxOne = 1;
  static const int ios = 3;
  static const int pc = 4;
  static const int macos = 5;
  static const int linux = 6;
  static const int switchConsole = 7;
  static const int ps2 = 15;
  static const int ps3 = 16;
  static const int psp = 17;
  static const int ps4 = 18;
  static const int android = 21;
  static const int ps1 = 27;
  static const int xbox360 = 14;
  static const int ps5 = 187;
  static const int xboxSeriesX = 186;
  static const int web = 171;

  /// Platform families used by `?parent_platforms=`.
  static const int familyPc = 1;
  static const int familyPlayStation = 2;
  static const int familyXbox = 3;
  static const int familyMac = 5;
  static const int familyLinux = 6;
  static const int familyNintendo = 7;

  static const List<int> featured = [pc, ps5, xboxSeriesX, switchConsole, ps4, xboxOne];
  static const List<int> mobile = [android, ios];

  static const Map<int, String> iconsByFamily = {
    familyPc: 'desktop_windows',
    familyPlayStation: 'sports_esports',
    familyXbox: 'sports_esports',
    familyNintendo: 'phone_android',
    familyMac: 'apple',
    familyLinux: 'developer_board',
  };
}
