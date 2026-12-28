import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/context_x.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/references.dart';
import '../../state/games.dart';
import '../../state/list_target.dart';
import '../widgets/app_ui.dart';
import '../widgets/remote_image.dart';
import '../widgets/state_views.dart';

/// Catalogue browser: every "list of entities" endpoint RAWG still exposes.
/// Each tile pushes the shared [GameListScreen] with the matching filter, so a
/// platform, genre, tag, store, developer or publisher page is one query away.
class BrowseScreen extends ConsumerStatefulWidget {
  const BrowseScreen({super.key});

  @override
  ConsumerState<BrowseScreen> createState() => _BrowseScreenState();
}

enum _BrowseSort { popular, alphabetical }

class _BrowseScreenState extends ConsumerState<BrowseScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: _tabsSpec.length,
    vsync: this,
  );
  _BrowseSort _sort = _BrowseSort.popular;

  static const _tabsSpec = <_TabSpec>[
    _TabSpec(Icons.layers_outlined),
    _TabSpec(Icons.desktop_windows_outlined),
    _TabSpec(Icons.category_outlined),
    _TabSpec(Icons.sell_outlined),
    _TabSpec(Icons.storefront_outlined),
    _TabSpec(Icons.engineering_outlined),
    _TabSpec(Icons.campaign_outlined),
    _TabSpec(Icons.mic_external_on_outlined),
  ];

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final titles = <String>[
      l10n.browseFamiliesTitle,
      l10n.sectionPlatforms,
      l10n.sectionGenres,
      l10n.sectionTags,
      l10n.sectionStores,
      l10n.sectionDevelopers,
      l10n.sectionPublishers,
      l10n.browseCreatorsTitle,
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ScreenHeader(
              title: l10n.navBrowse,
              subtitle: l10n.browseFeatured,
              trailing: IconButton.filledTonal(
                isSelected: _sort == _BrowseSort.alphabetical,
                onPressed:
                    () => setState(() {
                      _sort =
                          _sort == _BrowseSort.popular
                              ? _BrowseSort.alphabetical
                              : _BrowseSort.popular;
                    }),
                tooltip:
                    _sort == _BrowseSort.popular
                        ? l10n.browseFeatured
                        : l10n.browseAZ,
                icon: Icon(
                  _sort == _BrowseSort.popular
                      ? Icons.local_fire_department_rounded
                      : Icons.sort_by_alpha_rounded,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TabBar(
                controller: _tabs,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  for (var i = 0; i < titles.length; i++)
                    Tab(
                      text: titles[i],
                      icon: Icon(_tabsSpec[i].icon),
                      iconMargin: EdgeInsets.zero,
                      height: 52,
                    ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  _EntityGrid(
                    title: l10n.browseFamiliesTitle,
                    alphabetical: _sort == _BrowseSort.alphabetical,
                    loader: () => ref.read(platformFamiliesProvider.future),
                    builder:
                        (items) => [
                          for (final family in items)
                            _TileData(
                              name: family.name,
                              count: family.gamesCount,
                              imageUrl: family.imageBackground,
                              // One family id filters every console in that family.
                              onTap:
                                  () => context.push(
                                    ListTarget(
                                      kind: EntityKind.family,
                                      id: family.id,
                                      name: family.name,
                                    ).location,
                                  ),
                            ),
                        ],
                  ),
                  _EntityGrid(
                    title: l10n.browsePlatformsTitle,
                    alphabetical: _sort == _BrowseSort.alphabetical,
                    loader: () => ref.read(platformsProvider.future),
                    builder:
                        (items) => [
                          for (final platform in items)
                            _TileData(
                              name: platform.name,
                              count: platform.gamesCount,
                              imageUrl: platform.imageBackground,
                              // Platforms are an id filter, exactly like genres and stores.
                              onTap:
                                  () => context.push(
                                    ListTarget(
                                      kind: EntityKind.platform,
                                      id: platform.id,
                                      name: platform.name,
                                    ).location,
                                  ),
                            ),
                        ],
                  ),
                  _EntityGrid(
                    title: l10n.browseGenresTitle,
                    alphabetical: _sort == _BrowseSort.alphabetical,
                    loader: () => ref.read(genresProvider.future),
                    builder:
                        (items) => [
                          for (final genre in items)
                            _TileData(
                              name: genre.name,
                              count: genre.gamesCount,
                              imageUrl: genre.imageBackground,
                              onTap:
                                  () => context.push(
                                    ListTarget(
                                      kind: EntityKind.genre,
                                      id: genre.id,
                                      name: genre.name,
                                    ).location,
                                  ),
                            ),
                        ],
                  ),
                  _EntityGrid(
                    title: l10n.browseTagsTitle,
                    alphabetical: _sort == _BrowseSort.alphabetical,
                    loader: () => ref.read(popularTagsProvider.future),
                    builder:
                        (items) => [
                          for (final tag in items)
                            _TileData(
                              name: tag.name,
                              count: tag.gamesCount,
                              imageUrl: tag.imageBackground,
                              // Tags are addressed by slug upstream.
                              onTap:
                                  () => context.push(
                                    ListTarget(
                                      kind: EntityKind.tag,
                                      slug: tag.slug,
                                      name: tag.name,
                                    ).location,
                                  ),
                            ),
                        ],
                  ),
                  _EntityGrid(
                    title: l10n.browseStoresTitle,
                    alphabetical: _sort == _BrowseSort.alphabetical,
                    compact: true,
                    loader: () => ref.read(storesProvider.future),
                    builder:
                        (items) => [
                          for (final store in items)
                            _TileData(
                              name: store.name,
                              count: store.gamesCount,
                              imageUrl: store.imageBackground,
                              avatar: true,
                              onTap:
                                  () => context.push(
                                    ListTarget(
                                      kind: EntityKind.store,
                                      id: store.id,
                                      name: store.name,
                                    ).location,
                                  ),
                            ),
                        ],
                  ),
                  _PeopleList(
                    kind: PersonKind.developer,
                    title: l10n.browsePeopleTitle,
                  ),
                  _PeopleList(
                    kind: PersonKind.publisher,
                    title: l10n.sectionPublishers,
                  ),
                  _PeopleList(
                    kind: PersonKind.creator,
                    title: l10n.browseCreatorsTitle,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabSpec {
  const _TabSpec(this.icon);
  final IconData icon;
}

class _TileData {
  const _TileData({
    required this.name,
    required this.onTap,
    this.count,
    this.imageUrl,
    this.avatar = false,
  });

  final String name;
  final int? count;
  final String? imageUrl;
  final bool avatar;
  final VoidCallback onTap;
}

/// Generic async grid so each catalogue tab shares one loading/error path.
class _EntityGrid<T> extends ConsumerStatefulWidget {
  const _EntityGrid({
    required this.title,
    required this.loader,
    required this.builder,
    this.alphabetical = false,
    this.compact = false,
  });

  final String title;
  final Future<List<T>> Function() loader;
  final List<_TileData> Function(List<T> items) builder;
  final bool alphabetical;
  final bool compact;

  @override
  ConsumerState<_EntityGrid<T>> createState() => _EntityGridState<T>();
}

class _EntityGridState<T> extends ConsumerState<_EntityGrid<T>> {
  late Future<List<T>> _future = widget.loader();

  Future<void> _reload() async {
    final future = widget.loader();
    setState(() => _future = future);
    await future;
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _reload,
      child: FutureBuilder<List<T>>(
        future: _future,
        builder: (context, snapshot) {
          final done = snapshot.connectionState == ConnectionState.done;
          var tiles = <_TileData>[];
          if (done && !snapshot.hasError) {
            tiles = widget.builder(snapshot.data ?? <T>[]);
            tiles.sort(
              widget.alphabetical
                  ? (a, b) =>
                      a.name.toLowerCase().compareTo(b.name.toLowerCase())
                  : (a, b) => (b.count ?? 0).compareTo(a.count ?? 0),
            );
          }
          final delegate = SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: widget.compact ? 150 : 190,
            childAspectRatio: widget.compact ? 1.15 : 0.82,
            crossAxisSpacing: 10,
            mainAxisSpacing: 12,
          );
          return CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: ScreenHeader(
                  title: widget.title,
                  subtitle:
                      done && !snapshot.hasError
                          ? context.l10n.browseGameCount(tiles.length)
                          : (widget.alphabetical
                              ? context.l10n.browseAZ
                              : context.l10n.browseFeatured),
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                ),
              ),
              if (snapshot.hasError)
                SliverToBoxAdapter(
                  child: ErrorRetryView(
                    error: snapshot.error!,
                    onRetry: _reload,
                  ),
                )
              else if (!done)
                SliverGrid(
                  gridDelegate: delegate,
                  delegate: SliverChildBuilderDelegate(
                    (_, __) =>
                        const SkeletonBox(height: 150, radius: AppRadii.lg),
                    childCount: 8,
                  ),
                )
              else if (tiles.isEmpty)
                SliverToBoxAdapter(
                  child: EmptyStateView(
                    title: context.l10n.emptyTitle,
                    icon: Icons.grid_view_outlined,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                  sliver: SliverGrid(
                    gridDelegate: delegate,
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _EntityTile(
                        data: tiles[index],
                        compact: widget.compact,
                      ),
                      childCount: tiles.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _EntityTile extends StatelessWidget {
  const _EntityTile({required this.data, this.compact = false});

  final _TileData data;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (data.avatar) {
      return AppSurface(
        onTap: data.onTap,
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            RemoteAvatar(url: data.imageUrl, size: 42),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.texts.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.browseGameCount(data.count ?? 0),
                    style: context.texts.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 18),
          ],
        ),
      );
    }

    return AppSurface(
      onTap: data.onTap,
      elevated: true,
      accentBorder: true,
      radius: AppRadii.lg,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RemoteImage(
            url: data.imageUrl,
            tier: ImageTier.poster,
            width: double.infinity,
            height: double.infinity,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(gradient: Palette.scrim),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 10,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.name,
                  maxLines: compact ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.titleSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (data.count != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    Fmt.compact(data.count, context.localeTag),
                    style: context.texts.labelSmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Developers and publishers: paged and searchable upstream, so this tab owns
/// its own scroll + query state instead of a one-shot list.
class _PeopleList extends ConsumerStatefulWidget {
  const _PeopleList({required this.kind, required this.title});

  final PersonKind kind;
  final String title;

  @override
  ConsumerState<_PeopleList> createState() => _PeopleListState();
}

class _PeopleListState extends ConsumerState<_PeopleList> {
  final TextEditingController _search = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final List<Widget> _pages = [];
  int _page = 1;
  String _term = '';
  bool _loading = true;
  bool _hasMore = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _start();
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    if (position.pixels >= position.maxScrollExtent - 400) _next();
  }

  Future<void> _start() async {
    setState(() {
      _loading = true;
      _error = null;
      _pages.clear();
      _page = 1;
      _hasMore = true;
    });
    await _fetch();
  }

  Future<void> _next() async {
    if (_loading || !_hasMore) return;
    setState(() => _loading = true);
    _page++;
    await _fetch();
  }

  Future<void> _fetch() async {
    try {
      final page = await ref.read(
        peoplePageProvider((
          kind: widget.kind,
          page: _page,
          search: _term,
        )).future,
      );
      if (!mounted) return;
      setState(() {
        _pages.addAll([
          for (final entity in page.results)
            _PersonRow(entity: entity, kind: widget.kind),
        ]);
        _hasMore = page.hasMore;
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error;
        if (_page > 1) _page--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        ScreenHeader(
          title: widget.title,
          subtitle: switch (widget.kind) {
            PersonKind.developer => l10n.searchDevelopers,
            PersonKind.publisher => l10n.sectionPublishers,
            PersonKind.creator => l10n.browseCreatorsTitle,
          },
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: AppSurface(
            padding: const EdgeInsets.all(4),
            accentBorder: true,
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) {
                _term = value.trim();
                _start();
              },
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: switch (widget.kind) {
                  PersonKind.developer => l10n.searchDevelopers,
                  PersonKind.publisher => l10n.sectionPublishers,
                  PersonKind.creator => l10n.browseCreatorsTitle,
                },
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon:
                    _term.isEmpty
                        ? null
                        : IconButton(
                          onPressed: () {
                            _search.clear();
                            _term = '';
                            _start();
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
              ),
            ),
          ),
        ),
        if (_error != null && _pages.isEmpty)
          Expanded(child: ErrorRetryView(error: _error!, onRetry: _start))
        else
          Expanded(
            child:
                _pages.isEmpty
                    ? (_loading
                        ? const LoadingView()
                        : ListView(
                          children: [
                            EmptyStateView(
                              title: l10n.emptyTitle,
                              icon: Icons.person_search_outlined,
                              compact: true,
                            ),
                          ],
                        ))
                    : Scrollbar(
                      controller: _scroll,
                      child: ListView(
                        controller: _scroll,
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                        children: [
                          for (final page in _pages)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: page,
                            ),
                          if (_loading) const LoadMoreTile(),
                          if (!_hasMore && !_loading) const EndOfListTile(),
                        ],
                      ),
                    ),
          ),
      ],
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({required this.entity, required this.kind});

  final NamedEntity entity;
  final PersonKind kind;

  @override
  Widget build(BuildContext context) {
    void onTap() {
      context.push(
        ListTarget(
          kind: switch (kind) {
            PersonKind.developer => EntityKind.developer,
            PersonKind.publisher => EntityKind.publisher,
            PersonKind.creator => EntityKind.creator,
          },
          id: entity.id,
          name: entity.name,
        ).location,
      );
    }

    return AppSurface(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          RemoteAvatar(
            url: entity.imageBackground,
            size: 44,
            fallbackIcon: switch (kind) {
              PersonKind.developer => Icons.code_rounded,
              PersonKind.publisher => Icons.campaign_rounded,
              PersonKind.creator => Icons.mic_external_on_outlined,
            },
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entity.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.browseGameCount(entity.gamesCount ?? 0),
                  style: context.texts.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, size: 20),
        ],
      ),
    );
  }
}
