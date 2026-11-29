import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/context_x.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/game_models.dart';
import '../../data/models/game_query.dart';
import '../../data/models/references.dart';
import '../../state/games.dart';
import '../../state/library.dart';
import '../../state/list_target.dart';
import '../../state/providers.dart';
import '../widgets/app_ui.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/game_cards.dart';
import '../widgets/game_list_view.dart';
import '../widgets/remote_image.dart';
import '../widgets/sort_menu.dart';
import '../widgets/state_views.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _field = TextEditingController(
    text: ref.read(searchControllerProvider).search ?? '',
  );
  Timer? _debounce;
  late List<String> _recent = List<String>.from(
    ref.read(localStoreProvider).searchHistory,
  );

  @override
  void dispose() {
    _debounce?.cancel();
    _field.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 380), () {
      if (!mounted) return;
      ref.read(suggestionTermProvider.notifier).state = value.trim();
    });
  }

  Future<void> _removeRecent(String term) async {
    await ref.read(localStoreProvider).removeSearchTerm(term);
    if (!mounted) return;
    setState(
      () =>
          _recent = List<String>.from(
            ref.read(localStoreProvider).searchHistory,
          ),
    );
  }

  void _submit(String value) {
    final term = value.trim();
    ref.read(searchControllerProvider.notifier).setTerm(term);
    if (term.length >= 2) {
      ref.read(localStoreProvider).pushSearchTerm(term);
      setState(
        () =>
            _recent = List<String>.from(
              ref.read(localStoreProvider).searchHistory,
            ),
      );
    }
    FocusScope.of(context).unfocus();
  }

  void _run(String term) {
    _field.text = term;
    _field.selection = TextSelection.collapsed(offset: term.length);
    _submit(term);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final controller = ref.read(searchControllerProvider.notifier);
    final query = ref.watch(searchControllerProvider);
    final term = ref.watch(suggestionTermProvider);
    final filtering = query.activeFilterCount > 0;
    final catalogAvailable = AppConfig.hasBackend;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ScreenHeader(
              title: l10n.navSearch,
              subtitle: l10n.searchHint,
              trailing: const AppIconBadge(
                icon: Icons.travel_explore_rounded,
                size: 46,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: AppSurface(
                padding: const EdgeInsets.fromLTRB(6, 3, 6, 3),
                accentBorder: true,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _field,
                        textInputAction: TextInputAction.search,
                        onChanged: _onChanged,
                        onSubmitted: _submit,
                        decoration: InputDecoration(
                          hintText: l10n.searchHint,
                          isDense: true,
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon:
                              _field.text.isEmpty
                                  ? null
                                  : IconButton(
                                    icon: const Icon(Icons.close_rounded),
                                    onPressed: () {
                                      _field.clear();
                                      _onChanged('');
                                      ref
                                          .read(suggestionTermProvider.notifier)
                                          .state = '';
                                      controller.setTerm('');
                                    },
                                  ),
                        ),
                      ),
                    ),
                    if (catalogAvailable)
                      IconButton(
                        tooltip: l10n.filters,
                        onPressed: () async {
                          await FilterSheet.show(
                            context,
                            initial: query,
                            onApply: (result) => controller.replace(result),
                          );
                        },
                        icon: Badge(
                          isLabelVisible: filtering,
                          label: Text('${query.activeFilterCount}'),
                          backgroundColor: Palette.accent,
                          child: const Icon(Icons.tune_rounded),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (query.hasSearch)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        filtering
                            ? l10n.filterApplied(query.activeFilterCount)
                            : orderingLabel(context, query.ordering),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.texts.labelMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SortMenuButton(
                      ordering: query.ordering,
                      onChanged: controller.setOrdering,
                    ),
                  ],
                ),
              ),
            Expanded(child: _body(query, term)),
          ],
        ),
      ),
    );
  }

  Widget _body(GameQuery query, String term) {
    if (query.hasSearch) {
      return AppConfig.hasBackend
          ? GameListView(
            query: query,
            asList: true,
            emptyHint: context.l10n.emptySearch,
          )
          : _offlineResults(query);
    }

    if (term.length < 2) {
      return AppConfig.hasBackend ? _starting() : _offlineStarting();
    }

    final suggestions = ref.watch(autocompleteProvider(term));

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        if (_recent.isNotEmpty)
          _RecentRow(
            terms: _recent,
            onPick: _run,
            onRemove: _removeRecent,
            onClear: () async {
              await ref.read(localStoreProvider).clearSearchHistory();
              if (mounted) setState(() => _recent = const []);
            },
          ),
        SectionHeader(title: context.l10n.searchGames),
        suggestions.when(
          loading: () => const LoadingView(),
          error: (error, _) => ErrorRetryView(error: error, compact: true),
          data:
              (games) =>
                  games.isEmpty
                      ? EmptyStateView(
                        title: context.l10n.searchNoResults(term),
                        hint: context.l10n.searchTryThese,
                        compact: true,
                      )
                      : Column(
                        children: [
                          for (final game in games)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                              child: GameListTile(
                                game: game,
                                onTap:
                                    () =>
                                        context.push('/game/${game.idOrSlug}'),
                              ),
                            ),
                        ],
                      ),
        ),
        const Divider(height: 24),
        _CatalogueMatches(term: term),
      ],
    );
  }

  Widget _offlineNotice() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: AppSurface(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const AppIconBadge(
              icon: Icons.cloud_off_rounded,
              size: 34,
              color: Palette.accentAlt,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.l10n.searchOfflineHint,
                style: context.texts.labelSmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _offlineStarting() {
    final l10n = context.l10n;
    final games = ref
        .watch(libraryProvider)
        .games
        .values
        .toList(growable: false);
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        if (_recent.isNotEmpty)
          _RecentRow(
            terms: _recent,
            onPick: _run,
            onRemove: _removeRecent,
            onClear: () async {
              await ref.read(localStoreProvider).clearSearchHistory();
              if (mounted) setState(() => _recent = const []);
            },
          ),
        _offlineNotice(),
        SectionHeader(title: l10n.exploreLocalGames),
        if (games.isEmpty)
          EmptyStateView(
            title: l10n.exploreNoLocalGames,
            hint: l10n.exploreNoLocalGamesHint,
            compact: true,
            action: FilledButton.tonalIcon(
              onPressed: () => context.go('/library'),
              icon: const Icon(Icons.collections_bookmark_outlined),
              label: Text(l10n.exploreFirstRunAction),
            ),
          )
        else
          for (final game in games.take(20))
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: GameListTile(game: game),
            ),
      ],
    );
  }

  Widget _offlineResults(GameQuery query) {
    final l10n = context.l10n;
    final term = query.search!.trim().toLowerCase();
    final games =
        ref.watch(libraryProvider).games.values.where((game) {
          if (!query.matchesLocal(game)) return false;
          final searchable =
              [
                game.name,
                game.slug,
                ...game.genres.map((genre) => genre.name),
                ...game.platformNames,
                ...game.tags.map((tag) => tag.name),
              ].join(' ').toLowerCase();
          return _matchesLocalText(searchable, term) ||
              _matchesLocalText(game.name, term);
        }).toList();
    games.sort(
      (a, b) => switch (query.ordering) {
        GameOrdering.rating => b.rating.compareTo(a.rating),
        GameOrdering.added => b.added.compareTo(a.added),
        GameOrdering.releasedDesc => _compareOptionalInt(
          a.releaseYear,
          b.releaseYear,
          descending: true,
        ),
        GameOrdering.releasedAsc => _compareOptionalInt(
          a.releaseYear,
          b.releaseYear,
        ),
        GameOrdering.metacritic => _compareOptionalInt(
          a.metacritic,
          b.metacritic,
          descending: true,
        ),
        GameOrdering.ratingsCount => b.ratingsCount.compareTo(a.ratingsCount),
        GameOrdering.playtime => b.playtime.compareTo(a.playtime),
        GameOrdering.nameAsc => a.name.toLowerCase().compareTo(
          b.name.toLowerCase(),
        ),
        GameOrdering.nameDesc => b.name.toLowerCase().compareTo(
          a.name.toLowerCase(),
        ),
        GameOrdering.matches => _compareMatch(a, b, term),
        GameOrdering.createdDesc ||
        GameOrdering.updatedDesc => b.added.compareTo(a.added),
      },
    );

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _offlineNotice()),
        SliverToBoxAdapter(child: ResultSummary(count: games.length)),
        if (games.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyStateView(
              title: l10n.searchOfflineEmpty,
              hint: l10n.searchOfflineHint,
              icon: Icons.search_off_rounded,
              action: FilledButton.tonalIcon(
                onPressed: () => context.go('/library'),
                icon: const Icon(Icons.collections_bookmark_outlined),
                label: Text(l10n.exploreFirstRunAction),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GameListTile(game: games[index]),
                ),
                childCount: games.length,
              ),
            ),
          ),
      ],
    );
  }

  static bool _matchesLocalText(String text, String term) {
    if (text.toLowerCase().contains(term)) return true;
    final initials =
        text
            .toLowerCase()
            .split(RegExp(r'\s+'))
            .where((word) => word.isNotEmpty)
            .map((word) => word[0])
            .join();
    return initials.startsWith(term);
  }

  static int _compareOptionalInt(int? a, int? b, {bool descending = false}) {
    if (a == null) return b == null ? 0 : 1;
    if (b == null) return -1;
    final result = a.compareTo(b);
    return descending ? -result : result;
  }

  static int _compareMatch(GameSummary a, GameSummary b, String term) {
    final aStarts = _matchesLocalText(a.name, term);
    final bStarts = _matchesLocalText(b.name, term);
    if (aStarts != bStarts) return aStarts ? -1 : 1;
    return b.added.compareTo(a.added);
  }

  /// Empty state: recent terms plus genre shortcuts, so the screen is never
  /// just a blinking cursor.
  Widget _starting() {
    final l10n = context.l10n;
    final genres = ref.watch(genresProvider).valueOrNull ?? const <Genre>[];

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(0, 4, 0, 32),
      children: [
        if (_recent.isNotEmpty)
          _RecentRow(
            terms: _recent,
            onPick: _run,
            onRemove: _removeRecent,
            onClear: () async {
              await ref.read(localStoreProvider).clearSearchHistory();
              if (mounted) setState(() => _recent = const []);
            },
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: AppSurface(
            padding: const EdgeInsets.all(18),
            accentBorder: true,
            child: Row(
              children: [
                const AppIconBadge(icon: Icons.auto_awesome_rounded, size: 46),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.searchGames,
                        style: context.texts.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        l10n.searchTypeToStart,
                        style: context.texts.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SectionHeader(title: l10n.searchTryThese),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final genre in genres)
                ActionChip(
                  label: Text(genre.name),
                  avatar: RemoteAvatar(url: genre.imageBackground, size: 22),
                  onPressed:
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
        ),
      ],
    );
  }
}

class _RecentRow extends StatelessWidget {
  const _RecentRow({
    required this.terms,
    required this.onPick,
    required this.onRemove,
    required this.onClear,
  });

  final List<String> terms;
  final ValueChanged<String> onPick;
  final ValueChanged<String> onRemove;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.searchRecent, onSeeAll: onClear),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final term in terms)
                InputChip(
                  avatar: const Icon(Icons.history_rounded, size: 16),
                  label: Text(term),
                  onPressed: () => onPick(term),
                  onDeleted: () => onRemove(term),
                  deleteIcon: const Icon(Icons.close_rounded, size: 16),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Non-game hits: genres, tags, platforms, stores and developers that match the
/// typed term. Catalogue hits are matched locally against already cached lists;
/// only developers need a request.
class _CatalogueMatches extends ConsumerWidget {
  const _CatalogueMatches({required this.term});

  final String term;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lower = term.toLowerCase();

    final genres =
        (ref.watch(genresProvider).valueOrNull ?? const <Genre>[])
            .where((g) => g.name.toLowerCase().contains(lower))
            .toList();
    final tags =
        (ref.watch(popularTagsProvider).valueOrNull ?? const <Tag>[])
            .where(
              (t) =>
                  t.name.toLowerCase().contains(lower) ||
                  t.slug.contains(lower),
            )
            .toList();
    final platforms =
        (ref.watch(platformsProvider).valueOrNull ?? const <Platform>[])
            .where((p) => p.name.toLowerCase().contains(lower))
            .toList();
    final stores =
        (ref.watch(storesProvider).valueOrNull ?? const <Store>[])
            .where((s) => s.name.toLowerCase().contains(lower))
            .toList();
    final people =
        term.length >= 3
            ? ref
                .watch(
                  peoplePageProvider((
                    kind: PersonKind.developer,
                    page: 1,
                    search: term,
                  )),
                )
                .valueOrNull
            : null;

    final rows = <Widget>[];

    for (final genre in genres.take(4)) {
      rows.add(
        _SuggestionRow(
          label: l10n.browseGenresTitle,
          title: genre.name,
          imageUrl: genre.imageBackground,
          icon: Icons.category_outlined,
          count: genre.gamesCount,
          onTap:
              () => context.push(
                ListTarget(
                  kind: EntityKind.genre,
                  id: genre.id,
                  name: genre.name,
                ).location,
              ),
        ),
      );
    }
    for (final tag in tags.take(4)) {
      rows.add(
        _SuggestionRow(
          label: l10n.searchTags,
          title: tag.name,
          imageUrl: tag.imageBackground,
          icon: Icons.sell_outlined,
          count: tag.gamesCount,
          onTap:
              () => context.push(
                ListTarget(
                  kind: EntityKind.tag,
                  slug: tag.slug,
                  name: tag.name,
                ).location,
              ),
        ),
      );
    }
    for (final platform in platforms.take(4)) {
      rows.add(
        _SuggestionRow(
          label: l10n.searchPlatforms,
          title: platform.name,
          imageUrl: platform.imageBackground,
          icon: Icons.desktop_windows_outlined,
          count: platform.gamesCount,
          onTap:
              () => context.push(
                ListTarget(
                  kind: EntityKind.platform,
                  id: platform.id,
                  name: platform.name,
                ).location,
              ),
        ),
      );
    }
    for (final store in stores.take(4)) {
      rows.add(
        _SuggestionRow(
          label: l10n.searchStores,
          title: store.name,
          imageUrl: store.imageBackground,
          icon: Icons.storefront_outlined,
          count: store.gamesCount,
          onTap:
              () => context.push(
                ListTarget(
                  kind: EntityKind.store,
                  id: store.id,
                  name: store.name,
                ).location,
              ),
        ),
      );
    }
    for (final dev in (people?.results ?? const <NamedEntity>[]).take(4)) {
      rows.add(
        _SuggestionRow(
          label: l10n.searchDevelopers,
          title: dev.name,
          imageUrl: dev.imageBackground,
          icon: Icons.engineering_outlined,
          count: dev.gamesCount,
          onTap:
              () => context.push(
                ListTarget(
                  kind: EntityKind.developer,
                  id: dev.id,
                  name: dev.name,
                ).location,
              ),
        ),
      );
    }

    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [SectionHeader(title: l10n.browseFeatured), ...rows],
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({
    required this.label,
    required this.title,
    required this.imageUrl,
    required this.icon,
    required this.count,
    required this.onTap,
  });

  final String label;
  final String title;
  final String? imageUrl;
  final IconData icon;
  final int? count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: AppSurface(
        onTap: onTap,
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            RemoteAvatar(url: imageUrl, size: 42, fallbackIcon: icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label.toUpperCase(),
                    style: context.texts.labelSmall?.copyWith(
                      color: context.colors.primary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.7,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.texts.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (count != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      Fmt.compact(count, context.localeTag),
                      style: context.texts.labelSmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded, size: 20),
          ],
        ),
      ),
    );
  }
}
