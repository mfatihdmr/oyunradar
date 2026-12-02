import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../ads/ad_widgets.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/context_x.dart';
import '../../data/models/game_models.dart';
import '../../state/library.dart';
import '../../state/providers.dart';
import '../widgets/app_ui.dart';
import '../widgets/game_cards.dart';
import '../widgets/state_views.dart';

/// The user's own shelf. Everything here is device-local: RAWG's personal-data
/// endpoints need a RAWG login, so favourites, wishlist, played games, history,
/// personal ratings and notes are stored on the device and rendered from the
/// snapshots saved when the item was added.
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: LibraryTab.values.length,
    vsync: this,
  );

  @override
  void initState() {
    super.initState();
    _tabs.addListener(_syncTab);
  }

  void _syncTab() {
    if (_tabs.indexIsChanging) return;
    ref.read(libraryTabProvider.notifier).state =
        LibraryTab.values[_tabs.index];
  }

  @override
  void dispose() {
    _tabs.removeListener(_syncTab);
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(libraryProvider);
    final tab = ref.watch(libraryTabProvider);

    final titles = <String>[
      l10n.favTabLiked,
      l10n.favTabWishlist,
      l10n.favTabPlayed,
      l10n.sectionRecentlyViewed,
    ];
    final counts = [
      state.favourites.length,
      state.wishlist.length,
      state.played.length,
      state.of(LibraryTab.history).length,
    ];
    final sort = ref.watch(librarySortProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ScreenHeader(
              title: l10n.navLibrary,
              subtitle: l10n.favCount(state.savedCount),
              trailing: const AppIconBadge(
                icon: Icons.bookmark_rounded,
                size: 46,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
              child: Row(
                children: [
                  Flexible(
                    child: PopupMenuButton<LibrarySort>(
                      initialValue: sort,
                      onSelected:
                          (value) =>
                              ref.read(librarySortProvider.notifier).state =
                                  value,
                      tooltip: _sortLabel(context, sort),
                      itemBuilder:
                          (context) => [
                            for (final option in LibrarySort.values)
                              PopupMenuItem(
                                value: option,
                                child: Row(
                                  children: [
                                    Icon(
                                      option == sort
                                          ? Icons.check_circle_rounded
                                          : Icons.radio_button_unchecked,
                                      size: 18,
                                      color:
                                          option == sort
                                              ? context.colors.primary
                                              : context.colors.outline,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(_sortLabel(context, option)),
                                  ],
                                ),
                              ),
                          ],
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: context.colors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: context.colors.outlineVariant.withValues(
                              alpha: 0.4,
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.sort_rounded, size: 18),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                _sortLabel(context, sort),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.texts.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const Icon(Icons.expand_more_rounded, size: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  PopupMenuButton<String>(
                    tooltip: l10n.clearAll,
                    onSelected: (value) => _onMenu(value, state),
                    itemBuilder:
                        (context) => [
                          PopupMenuItem(
                            value: 'wrapped',
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.auto_awesome_outlined,
                                  size: 18,
                                ),
                                const SizedBox(width: 10),
                                Text(l10n.wrappedMenu),
                              ],
                            ),
                          ),
                          if (tab == LibraryTab.history)
                            PopupMenuItem(
                              value: 'clearHistory',
                              child: Text(l10n.searchClearHistory),
                            ),
                          PopupMenuItem(
                            value: 'resetLibrary',
                            child: Text(l10n.clearAll),
                          ),
                        ],
                    icon: const Icon(Icons.more_horiz_rounded),
                  ),
                ],
              ),
            ),
            _LibrarySummary(state: state),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              child: TabBar(
                controller: _tabs,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  for (var i = 0; i < titles.length; i++)
                    Tab(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(titles[i]),
                          const SizedBox(width: 6),
                          MetaChip(label: '${counts[i]}', dense: true),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  for (final item in LibraryTab.values) _LibraryList(tab: item),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onMenu(String value, LibraryState state) async {
    final l10n = context.l10n;
    if (value == 'wrapped') {
      context.push('/wrapped');
      return;
    }
    if (value.startsWith('sort:')) {
      final name = value.split(':').last;
      ref.read(librarySortProvider.notifier).state = LibrarySort.values
          .firstWhere((s) => s.name == name);
      return;
    }
    if (value == 'clearHistory') {
      await ref.read(libraryProvider.notifier).clearHistory();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.favRemoved)));
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(l10n.clearAll),
            content: Text(l10n.favCount(state.savedCount)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.clear),
              ),
            ],
          ),
    );
    if (confirmed != true) return;
    await ref.read(libraryProvider.notifier).resetLibrary();
  }
}

String _sortLabel(BuildContext context, LibrarySort sort) {
  final l10n = context.l10n;
  return switch (sort) {
    LibrarySort.added => l10n.favSortAdded,
    LibrarySort.title => l10n.favSortTitle,
    LibrarySort.rating => l10n.favSortRating,
    LibrarySort.release => l10n.favSortRelease,
  };
}

class _LibrarySummary extends StatelessWidget {
  const _LibrarySummary({required this.state});

  final LibraryState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = <(String, int, IconData, Color)>[
      (
        l10n.favTabLiked,
        state.favourites.length,
        Icons.favorite_rounded,
        Palette.danger,
      ),
      (
        l10n.favTabWishlist,
        state.wishlist.length,
        Icons.bookmark_rounded,
        Palette.accentAlt,
      ),
      (
        l10n.favTabPlayed,
        state.played.length,
        Icons.verified_rounded,
        Palette.success,
      ),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            Expanded(
              child: AppSurface(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    AppIconBadge(
                      icon: items[i].$3,
                      size: 30,
                      color: items[i].$4,
                      solid: true,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${items[i].$2}',
                            style: context.texts.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            items[i].$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.texts.labelSmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (i != items.length - 1) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _LibraryList extends ConsumerWidget {
  const _LibraryList({required this.tab});

  final LibraryTab tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(libraryProvider);
    final sort = ref.watch(librarySortProvider);
    final adsVisible = ref.watch(adsVisibleProvider);

    final games = _sorted(state.of(tab), sort, state);

    if (games.isEmpty) {
      final (title, hint, icon, accent) = switch (tab) {
        LibraryTab.liked => (
          l10n.emptyFavorites,
          l10n.emptyFavoritesHint,
          Icons.favorite_border_rounded,
          Palette.danger,
        ),
        LibraryTab.wishlist => (
          l10n.emptyWishlist,
          l10n.emptyWishlistHint,
          Icons.bookmark_add_outlined,
          Palette.accentAlt,
        ),
        LibraryTab.played => (
          l10n.emptyPlayed,
          l10n.emptyPlayedHint,
          Icons.play_circle_outline_rounded,
          Palette.success,
        ),
        LibraryTab.history => (
          l10n.emptyHistory,
          null,
          Icons.history_rounded,
          Palette.accent,
        ),
      };
      return ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          EmptyStateView(
            icon: icon,
            title: title,
            hint: hint,
            accent: accent,
            action:
                tab == LibraryTab.history
                    ? null
                    : FilledButton.tonalIcon(
                      onPressed: () => context.go('/explore'),
                      icon: const Icon(Icons.explore_outlined),
                      label: Text(l10n.navExplore),
                    ),
          ),
          if (adsVisible)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: InlineAdSlot(),
            ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: games.length + (adsVisible ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= games.length) {
          return const InlineAdSlot();
        }
        final game = games[index];
        return _LibraryRow(game: game, tab: tab, state: state);
      },
    );
  }

  static List<GameSummary> _sorted(
    List<GameSummary> source,
    LibrarySort sort,
    LibraryState state,
  ) {
    final list = List<GameSummary>.from(source);
    switch (sort) {
      case LibrarySort.added:
        break;
      case LibrarySort.title:
        list.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      case LibrarySort.rating:
        list.sort(
          (a, b) => (state.ratingFor(b.slug) ?? -1).compareTo(
            state.ratingFor(a.slug) ?? -1,
          ),
        );
      case LibrarySort.release:
        list.sort((a, b) => (b.release ?? '').compareTo(a.release ?? ''));
    }
    return list;
  }
}

class _LibraryRow extends ConsumerWidget {
  const _LibraryRow({
    required this.game,
    required this.tab,
    required this.state,
  });

  final GameSummary game;
  final LibraryTab tab;
  final LibraryState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myRating = state.ratingFor(game.slug);
    final note = state.noteFor(game.slug);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GameListTile(
          game: game,
          showFavourite: false,
          trailing: _RowMenu(game: game, tab: tab),
        ),
        if (myRating != null || (note != null && note.isNotEmpty))
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
            child: AppSurface(
              padding: const EdgeInsets.all(10),
              child: Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (myRating != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 1; i <= 5; i++)
                          Icon(
                            i <= myRating.round()
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            size: 15,
                            color: Palette.gold,
                          ),
                        const SizedBox(width: 6),
                        Text(
                          context.l10n.favMyRating,
                          style: context.texts.labelSmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  if (note != null && note.isNotEmpty)
                    Flexible(
                      child: Text(
                        note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.texts.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 10),
      ],
    );
  }
}

class _RowMenu extends ConsumerWidget {
  const _RowMenu({required this.game, required this.tab});

  final GameSummary game;
  final LibraryTab tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(libraryProvider);
    final current = state.ratingFor(game.slug);

    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_horiz),
      onSelected: (value) => _handle(context, ref, value, current),
      itemBuilder:
          (context) => [
            PopupMenuItem(
              value: 'detail',
              child: Row(
                children: [
                  const Icon(Icons.open_in_new, size: 18),
                  const SizedBox(width: 10),
                  Text(l10n.seeAll),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'rate',
              child: Row(
                children: [
                  Icon(
                    current == null ? Icons.star_border : Icons.star,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Text(l10n.favMyRating),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'note',
              child: Row(
                children: [
                  const Icon(Icons.edit_note, size: 18),
                  const SizedBox(width: 10),
                  Text(l10n.favNote),
                ],
              ),
            ),
            if (current != null)
              PopupMenuItem(
                value: 'clearRating',
                child: Row(
                  children: [
                    const Icon(Icons.clear, size: 18),
                    const SizedBox(width: 10),
                    Text(l10n.favClearRating),
                  ],
                ),
              ),
            if (tab != LibraryTab.history)
              PopupMenuItem(
                value: 'remove',
                child: Row(
                  children: [
                    const Icon(Icons.delete_outline, size: 18),
                    const SizedBox(width: 10),
                    Text(l10n.favRemove),
                  ],
                ),
              )
            else
              PopupMenuItem(
                value: 'remove',
                child: Row(
                  children: [
                    const Icon(Icons.history, size: 18),
                    const SizedBox(width: 10),
                    Text(l10n.searchClearHistory),
                  ],
                ),
              ),
          ],
    );
  }

  Future<void> _handle(
    BuildContext context,
    WidgetRef ref,
    String value,
    double? current,
  ) async {
    final controller = ref.read(libraryProvider.notifier);
    switch (value) {
      case 'detail':
        context.push('/game/${game.idOrSlug}');
      case 'rate':
        final rating = await _showRatingDialog(context, current);
        if (rating != null) await controller.setRating(game, rating);
      case 'clearRating':
        await controller.setRating(game, null);
      case 'note':
        final existing = ref.read(libraryProvider).noteFor(game.slug);
        final note = await _showNoteDialog(context, existing);
        if (note != null) await controller.setNote(game, note);
      case 'remove':
        if (tab == LibraryTab.history) {
          await controller.clearHistory();
        } else {
          // Leaving a list is always a toggle off, whichever tab is open.
          if (stateLiked()) await controller.toggleLiked(game);
          if (stateWishlisted()) await controller.toggleWishlist(game);
          if (statePlayed()) await controller.togglePlayed(game);
        }
    }
  }

  bool stateLiked() => tab == LibraryTab.liked;
  bool stateWishlisted() => tab == LibraryTab.wishlist;
  bool statePlayed() => tab == LibraryTab.played;
}

Future<double?> _showRatingDialog(BuildContext context, double? current) async {
  return showDialog<double>(
    context: context,
    builder: (context) => _RatingDialog(initial: current),
  );
}

class _RatingDialog extends StatefulWidget {
  const _RatingDialog({required this.initial});

  final double? initial;

  @override
  State<_RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<_RatingDialog> {
  late double _value = widget.initial ?? 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.favMyRating),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var star = 1; star <= 5; star++)
                IconButton(
                  onPressed: () => setState(() => _value = star.toDouble()),
                  icon: Icon(
                    star <= _value.round() ? Icons.star : Icons.star_border,
                    color: Palette.gold,
                    size: 30,
                  ),
                ),
            ],
          ),
          if (_value > 0)
            Text(
              l10n.favMyRatingSet(_value.toStringAsFixed(0)),
              style: context.texts.labelMedium,
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, 0.0),
          child: Text(l10n.favClearRating),
        ),
        FilledButton(
          onPressed: _value == 0 ? null : () => Navigator.pop(context, _value),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

Future<String?> _showNoteDialog(BuildContext context, String? existing) async {
  final controller = TextEditingController(text: existing ?? '');
  final l10n = context.l10n;
  final saved = await showDialog<String>(
    context: context,
    builder:
        (context) => AlertDialog(
          title: Text(l10n.favNote),
          content: TextField(
            controller: controller,
            autofocus: true,
            maxLines: 4,
            maxLength: 500,
            decoration: InputDecoration(hintText: l10n.favNoteHint),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: Text(l10n.save),
            ),
          ],
        ),
  );
  return saved;
}
