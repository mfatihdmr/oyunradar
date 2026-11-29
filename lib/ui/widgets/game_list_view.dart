import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/context_x.dart';
import '../../data/models/game_models.dart';
import '../../data/models/game_query.dart';
import '../../data/rawg_repository.dart';
import '../../state/games.dart';
import 'game_cards.dart';
import 'state_views.dart';

/// Horizontal poster shelf with a title and an optional "see all" action.
class PosterShelf extends StatelessWidget {
  const PosterShelf({
    super.key,
    required this.title,
    required this.games,
    this.onSeeAll,
    this.subtitle,
    this.itemWidth = 144,
  });

  final String title;
  final String? subtitle;
  final List<GameSummary> games;
  final VoidCallback? onSeeAll;
  final double itemWidth;

  @override
  Widget build(BuildContext context) {
    if (games.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: title, subtitle: subtitle, onSeeAll: onSeeAll),
        SizedBox(
          height: itemWidth / 0.75 + 70,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: games.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder:
                (context, index) =>
                    GamePosterCard(game: games[index], width: itemWidth),
          ),
        ),
      ],
    );
  }
}

/// Explore-home shelf backed by one API section.
class GameShelf extends ConsumerWidget {
  const GameShelf({
    super.key,
    required this.section,
    required this.title,
    this.onSeeAll,
  });

  final ExploreSection section;
  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(shelfProvider(section));

    if (async.isLoading) return const ShelfSkeleton();
    if (async.hasError) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: ErrorRetryView(
          error: async.error!,
          compact: true,
          onRetry: () => ref.invalidate(shelfProvider(section)),
        ),
      );
    }

    return PosterShelf(
      title: title,
      games: async.value ?? const <GameSummary>[],
      onSeeAll: onSeeAll,
    );
  }
}

/// Paginated grid/list with infinite scroll. Used by search results, the
/// "see all" screen and every catalogue entity screen.
class GameListView extends ConsumerStatefulWidget {
  const GameListView({
    super.key,
    required this.query,
    this.header,
    this.asList = false,
    this.emptyTitle,
    this.emptyHint,
  });

  final GameQuery query;
  final List<Widget>? header;

  /// Poster grid (default) or one-row-per-game list, which reads better for
  /// search results where the meta line matters.
  final bool asList;
  final String? emptyTitle;
  final String? emptyHint;

  @override
  ConsumerState<GameListView> createState() => _GameListViewState();
}

class _GameListViewState extends ConsumerState<GameListView> {
  final ScrollController _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_controller.hasClients) return;
    final position = _controller.position;
    if (position.pixels >= position.maxScrollExtent - 520) {
      ref.read(gameListProvider(widget.query).notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(gameListProvider(widget.query));

    return async.when(
      loading:
          () => CustomScrollView(
            slivers: [
              ...?widget.header,
              const SliverToBoxAdapter(child: ShelfSkeleton()),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: context.colors.primary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
      error:
          (error, _) => CustomScrollView(
            slivers: [
              ...?widget.header,
              SliverFillRemaining(
                hasScrollBody: false,
                child: ErrorRetryView(
                  error: error,
                  onRetry:
                      () =>
                          ref
                              .read(gameListProvider(widget.query).notifier)
                              .refresh(),
                ),
              ),
            ],
          ),
      data: (state) {
        if (state.isEmpty) {
          return CustomScrollView(
            slivers: [
              ...?widget.header,
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyStateView(
                  title:
                      widget.emptyTitle ??
                      (widget.query.hasSearch
                          ? context.l10n.searchNoResults(
                            widget.query.search!.trim(),
                          )
                          : context.l10n.emptyTitle),
                  hint:
                      widget.emptyHint ??
                      context.l10n.filterApplied(state.count),
                  icon: Icons.sports_esports_outlined,
                  action:
                      state.hasMore
                          ? FilledButton.tonal(
                            onPressed:
                                state.loadingMore
                                    ? null
                                    : () =>
                                        ref
                                            .read(
                                              gameListProvider(
                                                widget.query,
                                              ).notifier,
                                            )
                                            .loadMore(),
                            child: Text(
                              state.loadingMore
                                  ? context.l10n.loadingMore
                                  : context.l10n.viewMore,
                            ),
                          )
                          : null,
                ),
              ),
            ],
          );
        }

        final footer =
            state.loadMoreError != null
                ? Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: ErrorRetryView(
                    error: state.loadMoreError!,
                    compact: true,
                    onRetry:
                        () =>
                            ref
                                .read(gameListProvider(widget.query).notifier)
                                .loadMore(),
                  ),
                )
                : state.hasMore
                ? (state.loadingMore
                    ? const LoadMoreTile()
                    : const SizedBox(height: 24))
                : const EndOfListTile();

        if (widget.asList) {
          return CustomScrollView(
            controller: _controller,
            slivers: [
              ...?widget.header,
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    if (index == state.items.length) return footer;
                    return GameListTile(game: state.items[index]);
                  }, childCount: state.items.length + 1),
                ),
              ),
            ],
          );
        }

        return CustomScrollView(
          controller: _controller,
          slivers: [
            ...?widget.header,
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 134,
                  mainAxisExtent: 244,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 12,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => GamePosterCard(game: state.items[index]),
                  childCount: state.items.length,
                ),
              ),
            ),
            SliverToBoxAdapter(child: footer),
          ],
        );
      },
    );
  }
}

/// Result count line used above a paginated list.
class ResultSummary extends StatelessWidget {
  const ResultSummary({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Text(
        context.l10n.results(count),
        style: context.texts.labelMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
