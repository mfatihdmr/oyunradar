import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../ads/ad_widgets.dart';
import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/context_x.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/game_models.dart';
import '../../data/models/game_query.dart';
import '../../data/models/media_models.dart';
import '../../data/rawg_repository.dart';
import '../../state/library.dart';
import '../../state/list_target.dart';
import '../../state/games.dart';
import '../../state/providers.dart';
import '../widgets/app_ui.dart';
import '../widgets/game_cards.dart';
import '../widgets/game_list_view.dart';
import '../widgets/remote_image.dart';
import '../widgets/state_views.dart';
import 'reviews_screen.dart';

String sectionTitle(BuildContext context, String id) {
  final l10n = context.l10n;
  return switch (id) {
    'trending' => l10n.sectionTrending,
    'top_rated' => l10n.sectionTopRated,
    'new_releases' => l10n.sectionNewReleases,
    'upcoming' => l10n.sectionUpcoming,
    'free_to_play' => l10n.sectionFreeToPlay,
    'multiplayer' => l10n.sectionMultiplayer,
    'mobile' => l10n.sectionMobile,
    'indie' => l10n.sectionIndieGems,
    'rpg' => l10n.sectionStoryRich,
    _ => l10n.sectionNews,
  };
}

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  static const _heroSection = ExploreSection(id: 'top_rated', minVotes: 100);
  static const _quickSections = [
    ExploreSection(id: 'trending', ordering: GameOrdering.added),
    ExploreSection(id: 'new_releases', ordering: GameOrdering.releasedDesc),
    ExploreSection(id: 'free_to_play', tags: ['free-to-play']),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final catalogAvailable = AppConfig.hasBackend;
    final sizeAsync = catalogAvailable ? ref.watch(databaseSizeProvider) : null;
    final heroAsync =
        catalogAvailable ? ref.watch(shelfProvider(_heroSection)) : null;
    final adsVisible = ref.watch(adsVisibleProvider);
    final library = ref.watch(libraryProvider);
    final recent = library.of(LibraryTab.history);
    final personalizedQuery =
        catalogAvailable ? ref.watch(forYouQueryProvider) : null;
    final forYou = catalogAvailable ? ref.watch(forYouGamesProvider) : null;
    final reviews =
        catalogAvailable
            ? ref.watch(reviewsPageProvider(const ReviewQuery()))
            : null;

    final hero = heroAsync?.value ?? const <GameSummary>[];
    final shelves = <Widget>[];
    if (catalogAvailable) {
      for (var i = 0; i < defaultExploreSections.length; i++) {
        final section = defaultExploreSections[i];
        shelves.add(
          GameShelf(
            section: section,
            title: sectionTitle(context, section.id),
            onSeeAll:
                () => context.push(
                  ListTarget(
                    kind: EntityKind.section,
                    sectionId: section.id,
                    name: sectionTitle(context, section.id),
                  ).location,
                ),
          ),
        );
        if (adsVisible && (i == 2 || i == 5)) {
          shelves.add(
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: InlineAdSlot(),
            ),
          );
        }
      }
    } else {
      final localShelves = [
        (LibraryTab.liked, l10n.favTabLiked),
        (LibraryTab.wishlist, l10n.favTabWishlist),
        (LibraryTab.played, l10n.favTabPlayed),
      ];
      for (final (tab, title) in localShelves) {
        final games = library.of(tab);
        if (games.isEmpty) continue;
        shelves.add(
          PosterShelf(
            title: title,
            games: games,
            onSeeAll: () {
              ref.read(libraryTabProvider.notifier).state = tab;
              context.go('/library');
            },
          ),
        );
      }
    }

    void openLibrary(LibraryTab tab) {
      ref.read(libraryTabProvider.notifier).state = tab;
      context.go('/library');
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(1.15, -1.05),
          radius: 1.25,
          colors:
              context.isDark
                  ? [
                    Palette.accent.withValues(alpha: 0.17),
                    Palette.accentAlt.withValues(alpha: 0.045),
                    Colors.transparent,
                  ]
                  : [
                    Palette.accent.withValues(alpha: 0.10),
                    Palette.accentAlt.withValues(alpha: 0.035),
                    Colors.transparent,
                  ],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                floating: true,
                title: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        gradient: Palette.heroGradient,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Palette.accent.withValues(alpha: 0.28),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.radar_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        l10n.appTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.texts.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ),
                  ],
                ),
                actions: [
                  Container(
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: context.colors.surfaceContainerHigh,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: context.colors.outlineVariant.withValues(
                          alpha: 0.45,
                        ),
                      ),
                    ),
                    child: IconButton(
                      onPressed: () => context.go('/search'),
                      icon: const Icon(Icons.search_rounded),
                      tooltip: l10n.navSearch,
                    ),
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: _ExploreIntro(gameCount: sizeAsync?.value),
              ),
              if (catalogAvailable)
                const SliverToBoxAdapter(child: _QuickSectionLinks()),
              if (!catalogAvailable) ...[
                SliverToBoxAdapter(
                  child: _OfflineLibraryOverview(
                    state: library,
                    onOpenLibrary: openLibrary,
                  ),
                ),
                const SliverToBoxAdapter(child: _FirstRunCard()),
              ] else if (heroAsync!.isLoading)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 6, 20, 12),
                    child: SkeletonBox(height: 300, radius: 28),
                  ),
                )
              else if (heroAsync.hasError)
                SliverToBoxAdapter(
                  child: _CatalogNotice(
                    child: ErrorRetryView(
                      error: heroAsync.error!,
                      compact: true,
                      onRetry:
                          () => ref.invalidate(shelfProvider(_heroSection)),
                    ),
                  ),
                )
              else if (hero.isNotEmpty)
                SliverToBoxAdapter(child: _HeroCard(game: hero.first))
              else
                SliverToBoxAdapter(
                  child: _CatalogNotice(
                    child: EmptyStateView(
                      icon: Icons.auto_awesome_outlined,
                      title: l10n.sectionTopRated,
                      hint: l10n.exploreCatalogSubtitle,
                      compact: true,
                      action: FilledButton.tonalIcon(
                        onPressed:
                            () => ref.invalidate(shelfProvider(_heroSection)),
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(l10n.refresh),
                      ),
                    ),
                  ),
                ),
              if (catalogAvailable && personalizedQuery != null)
                SliverToBoxAdapter(
                  child: forYou!.when(
                    loading: () => const ShelfSkeleton(),
                    error:
                        (error, _) => _CatalogNotice(
                          child: ErrorRetryView(
                            error: error,
                            compact: true,
                            onRetry: () => ref.invalidate(forYouGamesProvider),
                          ),
                        ),
                    data:
                        (games) =>
                            games.isEmpty
                                ? const SizedBox.shrink()
                                : PosterShelf(
                                  title: l10n.sectionForYou,
                                  games: games,
                                ),
                  ),
                ),
              for (final shelf in shelves) SliverToBoxAdapter(child: shelf),
              if (recent.isNotEmpty)
                SliverToBoxAdapter(
                  child: PosterShelf(
                    title: l10n.sectionContinueBrowsing,
                    games: recent.take(12).toList(),
                    onSeeAll: () => context.go('/library'),
                  ),
                ),
              if (catalogAvailable) ...[
                SliverToBoxAdapter(
                  child: SectionHeader(
                    title: l10n.sectionReviews,
                    onSeeAll: () => context.push('/reviews'),
                  ),
                ),
                SliverToBoxAdapter(
                  child: reviews!.when(
                    loading:
                        () => const Padding(
                          padding: EdgeInsets.fromLTRB(20, 4, 20, 10),
                          child: SkeletonBox(height: 76, radius: 20),
                        ),
                    error:
                        (error, _) => _CatalogNotice(
                          child: ErrorRetryView(
                            error: error,
                            compact: true,
                            onRetry:
                                () => ref.invalidate(
                                  reviewsPageProvider(const ReviewQuery()),
                                ),
                          ),
                        ),
                    data:
                        (page) =>
                            page.results.isEmpty
                                ? _CatalogNotice(
                                  child: EmptyStateView(
                                    icon: Icons.rate_review_outlined,
                                    title: l10n.sectionReviews,
                                    hint: l10n.emptyTitle,
                                    compact: true,
                                  ),
                                )
                                : Column(
                                  children: [
                                    for (final review in page.results.take(3))
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        child: ReviewTile(review: review),
                                      ),
                                  ],
                                ),
                  ),
                ),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExploreIntro extends StatelessWidget {
  const _ExploreIntro({this.gameCount});

  final int? gameCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 5,
              height: 46,
              decoration: BoxDecoration(
                gradient: Palette.heroGradient,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.exploreHero,
                    style: context.texts.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    gameCount == null
                        ? l10n.exploreCatalogSubtitle
                        : l10n.exploreHeroSubtitle(gameCount!),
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
    );
  }
}

class _QuickSectionLinks extends StatelessWidget {
  const _QuickSectionLinks();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
        itemCount: ExploreScreen._quickSections.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final section = ExploreScreen._quickSections[index];
          final title = sectionTitle(context, section.id);
          return ActionChip(
            avatar: Icon(_sectionIcon(section.id), size: 17),
            label: Text(title),
            onPressed:
                () => context.push(
                  ListTarget(
                    kind: EntityKind.section,
                    sectionId: section.id,
                    name: title,
                  ).location,
                ),
          );
        },
      ),
    );
  }

  static IconData _sectionIcon(String id) => switch (id) {
    'trending' => Icons.local_fire_department_outlined,
    'new_releases' => Icons.new_releases_outlined,
    'free_to_play' => Icons.savings_outlined,
    _ => Icons.explore_outlined,
  };
}

class _OfflineLibraryOverview extends StatelessWidget {
  const _OfflineLibraryOverview({
    required this.state,
    required this.onOpenLibrary,
  });

  final LibraryState state;
  final ValueChanged<LibraryTab> onOpenLibrary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 12),
      child: AppSurface(
        accentBorder: true,
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const AppIconBadge(
                  icon: Icons.collections_bookmark_rounded,
                  size: 42,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.exploreLocalLibraryTitle,
                        style: context.texts.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.exploreLocalLibraryBody,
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
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _LibraryStat(
                    icon: Icons.favorite_rounded,
                    label: l10n.favTabLiked,
                    count: state.favourites.length,
                    color: Palette.danger,
                    onTap: () => onOpenLibrary(LibraryTab.liked),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _LibraryStat(
                    icon: Icons.bookmark_rounded,
                    label: l10n.favTabWishlist,
                    count: state.wishlist.length,
                    color: Palette.accent,
                    onTap: () => onOpenLibrary(LibraryTab.wishlist),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _LibraryStat(
                    icon: Icons.sports_esports_rounded,
                    label: l10n.favTabPlayed,
                    count: state.played.length,
                    color: Palette.accentAlt,
                    onTap: () => onOpenLibrary(LibraryTab.played),
                  ),
                ),
              ],
            ),
            if (state.games.isEmpty) ...[
              const SizedBox(height: 14),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.offline_pin_outlined,
                    size: 18,
                    color: context.colors.outline,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      l10n.exploreNoLocalGamesHint,
                      style: context.texts.labelSmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LibraryStat extends StatelessWidget {
  const _LibraryStat({
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final int count;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label, $count',
      child: Material(
        color: color.withValues(alpha: context.isDark ? 0.12 : 0.08),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
            child: Column(
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(height: 7),
                Text(
                  '$count',
                  maxLines: 1,
                  style: context.texts.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: context.texts.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FirstRunCard extends StatelessWidget {
  const _FirstRunCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Palette.accent.withValues(alpha: context.isDark ? 0.22 : 0.14),
              Palette.accentAlt.withValues(alpha: context.isDark ? 0.10 : 0.07),
              context.colors.surface,
            ],
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Palette.accent.withValues(alpha: 0.28)),
          boxShadow: [
            BoxShadow(
              color: Palette.accent.withValues(
                alpha: context.isDark ? 0.12 : 0.07,
              ),
              blurRadius: 28,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            children: [
              const Positioned(
                right: -42,
                top: -46,
                child: Icon(
                  Icons.radar_rounded,
                  size: 200,
                  color: Color(0x18FFFFFF),
                ),
              ),
              Positioned(
                right: 28,
                top: 26,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    color: Palette.accentAlt,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: Palette.heroGradient,
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: const Icon(
                        Icons.sports_esports_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      l10n.exploreFirstRunTitle,
                      style: context.texts.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.exploreFirstRunBody,
                      style: context.texts.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        FilledButton.icon(
                          onPressed: () => context.go('/library'),
                          icon: const Icon(Icons.collections_bookmark_outlined),
                          label: Text(l10n.exploreFirstRunAction),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => context.go('/search'),
                          icon: const Icon(Icons.search_rounded),
                          label: Text(l10n.navSearch),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Icon(
                          Icons.offline_pin_outlined,
                          size: 17,
                          color: Palette.success,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.exploreLocalReady,
                            style: context.texts.labelSmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CatalogNotice extends StatelessWidget {
  const _CatalogNotice({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
      child: Container(
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: context.colors.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        child: child,
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.game});

  final GameSummary game;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Palette.accent.withValues(
                alpha: context.isDark ? 0.18 : 0.12,
              ),
              blurRadius: 26,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () => context.push('/game/${game.idOrSlug}'),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: Palette.heroGradient,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: SizedBox(
                height: 300,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    RemoteImage(
                      url:
                          game.backgroundImageAdditional ??
                          game.backgroundImage,
                      tier: ImageTier.card,
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x66000000),
                            Colors.transparent,
                            Color(0xB3000000),
                            Color(0xF2000000),
                          ],
                          stops: [0, 0.28, 0.62, 1],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 18,
                      top: 18,
                      child: _HeroLabel(
                        icon: Icons.auto_awesome_rounded,
                        label: l10n.sectionTopRated,
                        color: Palette.gold,
                      ),
                    ),
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (game.genres.isNotEmpty)
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final genre in game.genres.take(2))
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.14,
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.22,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      genre.name,
                                      style: context.texts.labelSmall?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          if (game.genres.isNotEmpty)
                            const SizedBox(height: 10),
                          Text(
                            game.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.texts.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.7,
                              height: 1.05,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              RatingBadge(
                                rating: game.rating,
                                count: game.ratingsCount,
                              ),
                              if (game.metacritic != null)
                                _HeroMeta(
                                  icon: Icons.analytics_outlined,
                                  label:
                                      '${l10n.detailMetacritic} ${game.metacritic}',
                                  color: Palette.success,
                                ),
                              _HeroMeta(
                                icon: Icons.groups_outlined,
                                label: Fmt.compact(
                                  game.added,
                                  context.localeTag,
                                ),
                                color: Palette.accentAlt,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.exploreViewGame,
                                style: context.texts.labelLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Palette.seed,
                                  size: 19,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroLabel extends StatelessWidget {
  const _HeroLabel({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: context.texts.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroMeta extends StatelessWidget {
  const _HeroMeta({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: context.texts.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
