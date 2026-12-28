import '../core/config/app_config.dart';
import '../data/models/game_query.dart';
import '../data/rawg_repository.dart';

/// What a paged game list is showing. Encoded into the `/games` route query
/// parameters so deep links and the back button keep the exact same filter.
enum EntityKind {
  section,
  platform,
  family,
  genre,
  tag,
  store,
  developer,
  publisher,
  creator,
  search,
}

class ListTarget {
  const ListTarget({
    required this.kind,
    this.name = '',
    this.id,
    this.slug,
    this.term,
    this.sectionId,
  });

  factory ListTarget.fromQueryParameters(Map<String, String> params) {
    final kind = EntityKind.values.firstWhere(
      (k) => k.name == params['kind'],
      orElse: () => EntityKind.search,
    );
    return ListTarget(
      kind: kind,
      name: params['name'] ?? '',
      id: int.tryParse(params['id'] ?? ''),
      slug: params['slug'],
      term: params['term'],
      sectionId: params['section'],
    );
  }

  final EntityKind kind;
  final String name;
  final int? id;
  final String? slug;
  final String? term;
  final String? sectionId;

  String get title => name.isNotEmpty ? name : (term ?? '');

  /// Tags are addressed by slug upstream, everything else by numeric id.
  String get entityKey => slug ?? (id == null ? '' : '$id');

  GameQuery get query {
    const size = AppConfig.pageSize;
    return switch (kind) {
      EntityKind.section => _sectionQuery(size),
      EntityKind.platform =>
        GameQuery(platforms: [if (id != null) id!], ordering: GameOrdering.rating, pageSize: size),
      // Console family: one server-side id instead of OR-ing every member.
      EntityKind.family =>
        GameQuery(parentPlatforms: [if (id != null) id!], ordering: GameOrdering.rating, pageSize: size),
      EntityKind.genre =>
        GameQuery(genres: [if (id != null) id!], ordering: GameOrdering.rating, pageSize: size),
      EntityKind.store =>
        GameQuery(stores: [if (id != null) id!], ordering: GameOrdering.added, pageSize: size),
      EntityKind.tag => GameQuery(
          tags: [if (slug != null) slug!],
          ordering: GameOrdering.rating,
          pageSize: size,
        ),
      EntityKind.developer => GameQuery(
          developers: [if (id != null) id!],
          ordering: GameOrdering.rating,
          pageSize: size,
        ),
      EntityKind.publisher => GameQuery(
          publishers: [if (id != null) id!],
          ordering: GameOrdering.rating,
          pageSize: size,
        ),
      // Voice actors, composers and other credited people.
      EntityKind.creator => GameQuery(
          creators: [if (id != null) id!],
          ordering: GameOrdering.rating,
          pageSize: size,
        ),
      EntityKind.search => GameQuery(
          search: term,
          ordering: term == null || term!.isEmpty ? GameOrdering.rating : GameOrdering.matches,
          pageSize: size,
        ),
    };
  }

  GameQuery _sectionQuery(int pageSize) {
    final match = defaultExploreSections.where((s) => s.id == sectionId);
    if (match.isEmpty) return GameQuery(pageSize: pageSize);
    return match.first.toQuery(pageSize: pageSize);
  }

  Map<String, String> get queryParameters => {
        'kind': kind.name,
        if (id != null) 'id': '$id',
        if (slug != null) 'slug': slug!,
        if (term != null && term!.isNotEmpty) 'term': term!,
        if (sectionId != null) 'section': sectionId!,
        if (name.isNotEmpty) 'name': name,
      };

  String get location => Uri(path: '/games', queryParameters: queryParameters).toString();
}
