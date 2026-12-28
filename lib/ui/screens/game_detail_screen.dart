import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../ads/ad_service.dart';
import '../../ads/ad_widgets.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/context_x.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/game_models.dart';
import '../../data/models/media_models.dart';
import '../../data/models/references.dart';
import '../../router.dart';
import '../../state/games.dart';
import '../../state/library.dart';
import '../../state/list_target.dart';
import '../../state/providers.dart';
import '../widgets/app_ui.dart';
import '../widgets/game_cards.dart';
import '../widgets/remote_image.dart';
import '../widgets/state_views.dart';
import 'reviews_screen.dart';

/// Everything RAWG knows about one game: art, video, facts, ratings, reviews,
/// achievements, collections, add-ons, stores and similar titles.
///
/// The screen is one long scroll because the API returns the whole detail in a
/// single call; sub-resources are merged by `gameWithExtras()` and only fetched
/// when their `*_count` is above zero, which keeps the daily quota intact.
class GameDetailScreen extends ConsumerStatefulWidget {
  const GameDetailScreen({super.key, required this.idOrSlug});

  final String idOrSlug;

  @override
  ConsumerState<GameDetailScreen> createState() => _GameDetailScreenState();
}

class _GameDetailScreenState extends ConsumerState<GameDetailScreen> {
  bool _recorded = false;
  bool _adsEligible = false;
  AdService? _ads;

  @override
  void initState() {
    super.initState();
    _adsEligible = ref.read(adsVisibleProvider);
    if (_adsEligible) _ads = ref.read(adServiceProvider);
    ref.listenManual(adsVisibleProvider, (_, visible) {
      _adsEligible = visible;
      if (visible) _ads ??= ref.read(adServiceProvider);
    });
  }

  @override
  void dispose() {
    // "Ad when leaving a game page" is the placement users accept best, and the
    // service itself throttles it to one every few minutes.
    if (_adsEligible) {
      _ads?.noteDetailView();
      _ads?.showInterstitial();
    }
    super.dispose();
  }

  void _onDetail(GameDetail detail) {
    if (_recorded) return;
    _recorded = true;
    // History is written once per visit, after the frame, so a rebuild of the
    // provider does not spam the store.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(libraryProvider.notifier).didOpen(detail.summary);
    });
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(gameDetailProvider(widget.idOrSlug));
    final savedDetail = ref.watch(localGameDetailProvider(widget.idOrSlug));

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: async.when(
              loading:
                  () => const Stack(
                    children: [
                      _DetailSkeleton(),
                      Positioned(top: 8, left: 4, child: _BackButton()),
                    ],
                  ),
              error:
                  (error, _) =>
                      savedDetail == null
                          ? _DetailError(
                            error: error,
                            onRetry: () {
                              _recorded = false;
                              ref.invalidate(
                                gameDetailProvider(widget.idOrSlug),
                              );
                            },
                          )
                          : _DetailBody(
                            detail: savedDetail,
                            loadError: error,
                            onRetry: () {
                              _recorded = false;
                              ref.invalidate(
                                gameDetailProvider(widget.idOrSlug),
                              );
                            },
                          ),
              data: (detail) {
                _onDetail(detail);
                return _DetailBody(detail: detail);
              },
            ),
          ),
          if (ref.watch(adsVisibleProvider)) const BannerSlot(),
        ],
      ),
    );
  }
}

class _DetailError extends StatelessWidget {
  const _DetailError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const SizedBox.expand(child: ColoredBox(color: Colors.black12)),
        ErrorRetryView(error: error, onRetry: onRetry),
        const Positioned(top: 8, left: 4, child: _BackButton()),
      ],
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: IconButton(
        onPressed:
            () => context.canPop() ? context.pop() : context.go('/explore'),
        icon: const Icon(Icons.arrow_back_rounded),
        style: IconButton.styleFrom(
          backgroundColor: Colors.black38,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Colors.white24),
          ),
        ),
      ),
    );
  }
}

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: const [
        Padding(
          padding: EdgeInsets.all(16),
          child: SkeletonBox(height: 282, radius: 28),
        ),
        SizedBox(height: 12),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: SkeletonBox(height: 52, radius: 20),
        ),
        SizedBox(height: 12),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: SkeletonBox(height: 156, radius: 20),
        ),
      ],
    );
  }
}

class _DetailBody extends ConsumerWidget {
  const _DetailBody({required this.detail, this.loadError, this.onRetry});

  final GameDetail detail;
  final Object? loadError;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final summary = detail.summary;
    final adsVisible = ref.watch(adsVisibleProvider);
    final similar =
        loadError == null
            ? ref.watch(similarGamesProvider(summary))
            : AsyncData<List<GameSummary>>(const []);
    final gallery = detail.galleryUrls;

    final paragraphs = HtmlText.paragraphs(
      detail.description,
      maxParagraphs: 6,
    );

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 108,
          backgroundColor: Palette.darkSurface,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          titleSpacing: 4,
          title: Text(
            summary.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.texts.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          leading: const _BackButton(),
          automaticallyImplyLeading: false,
          flexibleSpace: const FlexibleSpaceBar(
            background: DecoratedBox(
              decoration: BoxDecoration(gradient: Palette.heroGradient),
            ),
          ),
          actions: [
            IconButton(
              onPressed: () => _share(context, detail),
              icon: const Icon(Icons.share_outlined),
              tooltip: l10n.share,
            ),
          ],
        ),
        SliverToBoxAdapter(child: _Hero(detail: detail, gallery: gallery)),
        if (loadError != null)
          SliverToBoxAdapter(child: _SavedDetailNotice(onRetry: onRetry!)),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: AppSurface(
              padding: const EdgeInsets.all(8),
              child: LibraryActions(game: summary),
            ),
          ),
        ),
        SliverToBoxAdapter(child: _RatingPanel(detail: detail)),
        if (paragraphs.isNotEmpty)
          SliverToBoxAdapter(
            child: _Section(
              title: l10n.detailDescription,
              child: _ReadMore(lines: paragraphs),
            ),
          )
        else
          SliverToBoxAdapter(
            child: _Section(
              title: l10n.detailDescription,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppSurface(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    l10n.detailNoDescription,
                    style: context.texts.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
        SliverToBoxAdapter(child: _Facts(detail: detail)),
        if (detail.platformDetails.any((e) => e.requirements.isNotEmpty))
          SliverToBoxAdapter(
            child: _Section(
              title: l10n.detailRequirements,
              child: _Requirements(detail: detail),
            ),
          ),
        if (gallery.isNotEmpty || detail.movies.isNotEmpty)
          SliverToBoxAdapter(
            child: _Section(
              title: l10n.detailMedia,
              child: _MediaStrip(detail: detail, gallery: gallery),
            ),
          ),
        if (detail.reviews.isNotEmpty)
          SliverToBoxAdapter(
            child: _Section(
              title: l10n.sectionReviews,
              onSeeAll:
                  () => context.push(
                    ReviewQuery(game: detail.summary.id).location,
                  ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    for (final review in detail.reviews.take(3)) ...[
                      ReviewTile(review: review),
                      if (review != detail.reviews.take(3).last)
                        const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
            ),
          ),
        if (adsVisible)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: InlineAdSlot(),
            ),
          ),
        if (detail.achievements.isNotEmpty)
          SliverToBoxAdapter(
            child: _Section(
              title: l10n.sectionAchievements,
              subtitle: l10n.detailAchievementCount(detail.achievementsCount),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppSurface(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: [
                      for (final achievement in detail.achievements.take(8))
                        _AchievementRow(achievement: achievement),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (detail.collections.isNotEmpty)
          SliverToBoxAdapter(
            child: _Section(
              title: l10n.sectionCollections,
              child: _CollectionStrip(collections: detail.collections),
            ),
          ),
        if (detail.additions.isNotEmpty)
          SliverToBoxAdapter(
            child: _Section(
              title: l10n.detailDlc,
              child: _MiniShelf(games: detail.additions),
            ),
          ),
        if (detail.redditPosts.isNotEmpty)
          SliverToBoxAdapter(
            child: _Section(
              title: l10n.sectionRedditPosts,
              child: _RedditList(posts: detail.redditPosts),
            ),
          ),
        if (detail.gameSeries.isNotEmpty)
          SliverToBoxAdapter(
            child: _Section(
              title: l10n.sectionGameSeries,
              child: _MiniShelf(games: detail.gameSeries),
            ),
          ),
        if (similar.isLoading ||
            similar.hasError ||
            (similar.valueOrNull?.isNotEmpty ?? false))
          SliverToBoxAdapter(
            child: _Section(
              title: l10n.sectionSimilarGames,
              child: similar.when(
                loading: () => const SkeletonBox(height: 240),
                error:
                    (error, _) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ErrorRetryView(
                        error: error,
                        compact: true,
                        onRetry:
                            () => ref.invalidate(similarGamesProvider(summary)),
                      ),
                    ),
                data:
                    (games) =>
                        games.isEmpty
                            ? const SizedBox.shrink()
                            : _MiniShelf(games: games),
              ),
            ),
          ),
        if (detail.storeDetails.isNotEmpty)
          SliverToBoxAdapter(
            child: _Section(
              title: l10n.detailStoreLinks,
              child: _StoreList(detail: detail),
            ),
          ),
        SliverToBoxAdapter(child: _Links(detail: detail)),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }

  void _share(BuildContext context, GameDetail detail) {
    final url = 'https://rawg.io/games/${detail.summary.slug}';
    final rating =
        detail.summary.rating > 0
            ? ' • ${Fmt.decimal(detail.summary.rating, context.localeTag, digits: 1)}/5'
            : '';
    SharePlus.instance.share(
      ShareParams(
        text: '${detail.summary.name}$rating\n$url',
        subject: detail.summary.name,
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.child,
    this.subtitle,
    this.onSeeAll,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onSeeAll;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: title, subtitle: subtitle, onSeeAll: onSeeAll),
        child,
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.detail, required this.gallery});

  final GameDetail detail;
  final List<String> gallery;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final summary = detail.summary;
    final art = summary.backgroundImageAdditional ?? summary.backgroundImage;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: AppSurface(
        padding: const EdgeInsets.all(6),
        elevated: true,
        accentBorder: true,
        onTap:
            gallery.isEmpty && detail.movies.isEmpty
                ? null
                : () => context.push(
                  '/game/${summary.idOrSlug}/gallery',
                  extra: GalleryArgs(
                    urls: gallery,
                    index: 0,
                    title: summary.name,
                    movies: detail.movies,
                  ),
                ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            children: [
              SizedBox(
                height: 282,
                width: double.infinity,
                child: RemoteImage(url: art, tier: ImageTier.card),
              ),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: Palette.scrim),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                top: 12,
                child: Row(
                  children: [
                    if (summary.rating > 0)
                      _Chip(
                        icon: Icons.star_rounded,
                        label: Fmt.decimal(
                          summary.rating,
                          context.localeTag,
                          digits: 1,
                        ),
                      ),
                    const Spacer(),
                    if (gallery.isNotEmpty)
                      _Chip(
                        icon: Icons.photo_library_outlined,
                        label: '${gallery.length}',
                      ),
                    if (detail.movies.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      _Chip(
                        icon: Icons.play_arrow_rounded,
                        label: '${detail.movies.length}',
                      ),
                    ],
                  ],
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summary.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.texts.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    if (detail.nameOriginal != null &&
                        detail.nameOriginal != summary.name) ...[
                      const SizedBox(height: 3),
                      Text(
                        detail.nameOriginal!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.texts.bodySmall?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (summary.release != null)
                          _Chip(
                            icon:
                                summary.isUpcoming
                                    ? Icons.schedule
                                    : Icons.event_outlined,
                            label:
                                summary.isUpcoming
                                    ? l10n.detailUpcoming(
                                      Fmt.releaseDate(
                                        summary.release,
                                        context.localeTag,
                                      ),
                                    )
                                    : Fmt.releaseDate(
                                      summary.release,
                                      context.localeTag,
                                    ),
                          ),
                        if (summary.metacritic != null)
                          _Chip(
                            icon: Icons.fact_check_outlined,
                            label:
                                '${l10n.detailMetacritic} ${summary.metacritic}',
                          ),
                        if (summary.playtime > 0)
                          _Chip(
                            icon: Icons.timer_outlined,
                            label: l10n.detailPlaytimeValue(summary.playtime),
                          ),
                        if (summary.esrbRating != null)
                          _Chip(
                            icon: Icons.emoji_people_outlined,
                            label:
                                '${l10n.detailEsrb}: ${summary.esrbRating!.name}',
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

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white70),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.texts.labelSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SavedDetailNotice extends StatelessWidget {
  const _SavedDetailNotice({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: AppSurface(
        padding: const EdgeInsets.all(16),
        accentBorder: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const AppIconBadge(
                  icon: Icons.cloud_off_rounded,
                  size: 40,
                  color: Palette.gold,
                  solid: true,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.detailSavedCopyTitle,
                    style: context.texts.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              l10n.detailSavedCopyBody,
              style: context.texts.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(l10n.retry),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RatingPanel extends StatelessWidget {
  const _RatingPanel({required this.detail});

  final GameDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final summary = detail.summary;
    final buckets = summary.ratings;
    final total = buckets.fold<int>(0, (sum, b) => sum + b.count);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: AppSurface(
        padding: const EdgeInsets.all(16),
        accentBorder: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                RatingBadge(
                  rating: summary.rating,
                  count: summary.ratingsCount,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.detailVotes(summary.ratingsCount),
                        style: context.texts.labelMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        l10n.detailAddedBy(summary.added),
                        style: context.texts.labelSmall?.copyWith(
                          color: context.colors.outline,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (total > 0 && buckets.length > 1) ...[
              const SizedBox(height: 16),
              for (final bucket in buckets.reversed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 78,
                        child: Text(
                          bucket.title,
                          style: context.texts.labelSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: bucket.count / total,
                            minHeight: 7,
                            color: Palette.ratingColor(_scoreFor(bucket.title)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 38,
                        child: Text(
                          '${(bucket.count / total * 100).round()}%',
                          textAlign: TextAlign.end,
                          style: context.texts.labelSmall,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            if (detail.reactions.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final entry in detail.reactions.entries)
                    if (entry.value > 0)
                      _ReactionChip(id: entry.key, count: entry.value),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  static double _scoreFor(String title) => switch (title.toLowerCase()) {
    'exceptional' => 5,
    'recommended' => 4,
    'meh' => 3,
    'skip' => 2,
    _ => 3,
  };
}

class _ReactionChip extends StatelessWidget {
  const _ReactionChip({required this.id, required this.count});

  final String id;
  final int count;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (id) {
      '1' => (Icons.do_not_disturb_on_outlined, Palette.danger),
      '2' => (Icons.sentiment_neutral, Palette.gold),
      '3' => (Icons.thumb_up_outlined, Palette.accentAlt),
      _ => (Icons.favorite, Palette.success),
    };
    return MetaChip(
      label: Fmt.compact(count, context.localeTag),
      icon: icon,
      color: color,
      dense: true,
    );
  }
}

class _ReadMore extends StatefulWidget {
  const _ReadMore({required this.lines});

  final List<String> lines;

  @override
  State<_ReadMore> createState() => _ReadMoreState();
}

class _ReadMoreState extends State<_ReadMore> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = widget.lines.join('\n\n');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AppSurface(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text,
              maxLines: _expanded ? null : 7,
              overflow: _expanded ? null : TextOverflow.ellipsis,
              style: context.texts.bodyMedium?.copyWith(height: 1.45),
            ),
            if (text.length > 420 || widget.lines.length > 3)
              TextButton(
                onPressed: () => setState(() => _expanded = !_expanded),
                child: Text(_expanded ? l10n.viewLess : l10n.viewMore),
              ),
          ],
        ),
      ),
    );
  }
}

/// `platforms[].requirements` from `/games/{id}`. Mostly PC entries carry text,
/// and RAWG ships each tier as one unparsed blob.
class _Requirements extends StatelessWidget {
  const _Requirements({required this.detail});

  final GameDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    String tierLabel(String key) => switch (SpecText.tier(key)) {
      'recommended' => l10n.detailRequirementRecommended,
      'notes' => l10n.detailRequirementNotes,
      _ => l10n.detailRequirementMinimum,
    };

    final cards = <Widget>[];
    for (final entry in detail.platformDetails) {
      if (entry.requirements.isEmpty) continue;
      final tiers = <Widget>[];
      for (final requirement in entry.requirements) {
        final lines = SpecText.lines(requirement.text);
        if (lines.isEmpty) continue;
        tiers.add(
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tierLabel(requirement.key),
                  style: context.texts.labelLarge?.copyWith(
                    color: context.colors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                for (final line in lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('• ', style: context.texts.bodySmall),
                        Expanded(
                          child: Text(
                            line,
                            style: context.texts.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                              height: 1.35,
                            ),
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
      if (tiers.isEmpty) continue;
      cards.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppSurface(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const AppIconBadge(
                      icon: Icons.computer_rounded,
                      size: 34,
                      solid: true,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        entry.platform.name,
                        style: context.texts.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                ...tiers,
              ],
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: cards,
      ),
    );
  }
}

class _Facts extends ConsumerWidget {
  const _Facts({required this.detail});

  final GameDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final summary = detail.summary;

    final rows = <Widget>[
      if (detail.platformDetails.isNotEmpty)
        _FactRow(
          label: l10n.detailPlatforms,
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final entry in detail.platformDetails)
                ActionChip(
                  label: Text(
                    [
                      entry.platform.name,
                      if (entry.releaseYear.isNotEmpty) entry.releaseYear,
                      if (entry.playtime != null && entry.playtime! > 0)
                        l10n.detailPlaytimeValue(entry.playtime!),
                    ].join(' • '),
                  ),
                  onPressed:
                      () => context.push(
                        ListTarget(
                          kind: EntityKind.platform,
                          id: entry.platform.id,
                          name: entry.platform.name,
                        ).location,
                      ),
                ),
            ],
          ),
        ),
      if (summary.genres.isNotEmpty)
        _FactRow(
          label: l10n.detailGenres,
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final genre in summary.genres)
                ActionChip(
                  label: Text(genre.name),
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
      if (summary.tags.isNotEmpty)
        _FactRow(
          label: l10n.detailTags,
          child: GameTagChips(
            labels: summary.tags.map((t) => t.name).toList(growable: false),
            max: 14,
            onTap: (label) {
              final tag = summary.tags.firstWhere((t) => t.name == label);
              context.push(
                ListTarget(
                  kind: EntityKind.tag,
                  slug: tag.slug,
                  name: tag.name,
                ).location,
              );
            },
          ),
        ),
      if (detail.developers.isNotEmpty)
        _FactRow(
          label: l10n.detailDevelopers,
          child: _PersonChips(
            entities: detail.developers,
            kind: EntityKind.developer,
          ),
        ),
      if (detail.publishers.isNotEmpty)
        _FactRow(
          label: l10n.detailPublishers,
          child: _PersonChips(
            entities: detail.publishers,
            kind: EntityKind.publisher,
          ),
        ),
      if (detail.parentGames.isNotEmpty)
        _FactRow(
          label: l10n.detailParentGame,
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final parent in detail.parentGames)
                ActionChip(
                  label: Text(parent.name),
                  onPressed:
                      () =>
                          context.push('/game/${parent.idOrSlug}'),
                ),
            ],
          ),
        ),
      if (detail.developmentTeam.isNotEmpty)
        _FactRow(
          label: l10n.detailDevTeam,
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final member in detail.developmentTeam)
                ActionChip(
                  label: Text(
                    member.positions.isEmpty
                        ? member.name
                        : '${member.name} · ${member.positions.take(2).join(', ')}',
                  ),
                  onPressed:
                      member.id == 0
                          ? null
                          : () => context.push(
                            ListTarget(
                              kind: EntityKind.creator,
                              id: member.id,
                              name: member.name,
                            ).location,
                          ),
                ),
            ],
          ),
        ),
      if (detail.alternativeNames.isNotEmpty)
        _FactRow(
          label: l10n.detailOriginalNames,
          child: Text(detail.alternativeNames.join(', ')),
        ),
      if (detail.metacriticPlatformScores.isNotEmpty)
        _FactRow(
          label: l10n.detailMetacritic,
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final score in detail.metacriticPlatformScores)
                ActionChip(
                  avatar: const Icon(Icons.fact_check_outlined, size: 16),
                  label: Text('${score.platform}: ${score.score}'),
                  onPressed:
                      _metacriticUrl(score) == null
                          ? null
                          : () =>
                              _launchExternal(context, _metacriticUrl(score)!),
                ),
            ],
          ),
        ),
      if (detail.summary.addedByStatus != null)
        _FactRow(
          label: l10n.detailWhereToPlay,
          child: _StatusBars(status: detail.summary.addedByStatus!),
        ),
    ];

    if (rows.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.sectionFacts),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppSurface(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rows,
            ),
          ),
        ),
      ],
    );
  }

  String? _metacriticUrl(MetacriticPlatformScore score) =>
      score.url.isNotEmpty ? score.url : detail.metacriticUrl;
}

class _FactRow extends StatelessWidget {
  const _FactRow({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: context.texts.labelSmall?.copyWith(
              color: context.colors.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

class _PersonChips extends StatelessWidget {
  const _PersonChips({required this.entities, required this.kind});

  final List<NamedEntity> entities;
  final EntityKind kind;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final entity in entities)
          ActionChip(
            label: Text(entity.name),
            onPressed:
                () => context.push(
                  ListTarget(
                    kind: kind,
                    id: entity.id,
                    name: entity.name,
                  ).location,
                ),
          ),
      ],
    );
  }
}

class _StatusBars extends StatelessWidget {
  const _StatusBars({required this.status});

  final AddedByStatus status;

  @override
  Widget build(BuildContext context) {
    final total = status.total == 0 ? 1 : status.total;
    final l10n = context.l10n;
    final rows = <(String, int)>[
      (l10n.favTabWishlist, status.toplay),
      (l10n.detailPlaytime, status.playing),
      (l10n.favTabPlayed, status.beaten),
      (l10n.favTabLiked, status.owned),
    ];
    return Column(
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 74,
                  child: Text(
                    row.$1,
                    style: context.texts.labelSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: row.$2 / total,
                      minHeight: 6,
                      color: Palette.accent,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  Fmt.compact(row.$2, context.localeTag),
                  style: context.texts.labelSmall,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _MediaStrip extends StatelessWidget {
  const _MediaStrip({required this.detail, required this.gallery});

  final GameDetail detail;
  final List<String> gallery;

  @override
  Widget build(BuildContext context) {
    final movies = detail.movies;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (gallery.isNotEmpty)
          SizedBox(
            height: 112,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: gallery.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                void openGallery() {
                  context.push(
                    '/game/${detail.summary.idOrSlug}/gallery',
                    extra: GalleryArgs(
                      urls: gallery,
                      index: index,
                      title: detail.summary.name,
                      movies: movies,
                    ),
                  );
                }

                return AppSurface(
                  padding: const EdgeInsets.all(2),
                  accentBorder: true,
                  onTap: openGallery,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: RemoteImage(
                      url: gallery[index],
                      tier: ImageTier.poster,
                      width: 164,
                      height: 104,
                    ),
                  ),
                );
              },
            ),
          ),
        if (movies.isNotEmpty) ...[
          const SizedBox(height: 12),
          for (final movie in movies.take(3))
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: AppSurface(
                padding: const EdgeInsets.all(4),
                onTap:
                    () => context.push(
                      '/game/${detail.summary.idOrSlug}/gallery',
                      extra: GalleryArgs(
                        urls: gallery,
                        index: 0,
                        title: detail.summary.name,
                        movies: movies,
                        movie: movie,
                      ),
                    ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    children: [
                      AspectRatio(
                        aspectRatio: 16 / 9,
                        child: RemoteImage(
                          url: movie.previewUrl,
                          tier: ImageTier.card,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      ),
                      const Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: Color(0x4D000000)),
                        ),
                      ),
                      const Positioned.fill(
                        child: Center(
                          child: _TrailerPlayBadge(),
                        ),
                      ),
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 10,
                        child: Text(
                          movie.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.texts.labelLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _TrailerPlayBadge extends StatelessWidget {
  const _TrailerPlayBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.black38,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white54),
      ),
      child: const Icon(
        Icons.play_arrow_rounded,
        size: 32,
        color: Colors.white,
      ),
    );
  }
}

class _CollectionStrip extends StatelessWidget {
  const _CollectionStrip({required this.collections});

  final List<GameCollection> collections;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SizedBox(
      height: 154,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: collections.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final collection = collections[index];
          final creator = collection.creator?.label;
          final meta = [
            l10n.browseGameCount(collection.gamesCount),
            if (creator != null && creator.isNotEmpty) creator,
          ].join(' • ');
          return SizedBox(
            width: 190,
            child: AppSurface(
              padding: EdgeInsets.zero,
              accentBorder: true,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    RemoteImage(
                      url: collection.imageUrl,
                      tier: ImageTier.poster,
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(gradient: Palette.scrim),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            collection.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.texts.titleSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            meta,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.texts.labelSmall?.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AchievementRow extends StatelessWidget {
  const _AchievementRow({required this.achievement});

  final Achievement achievement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      leading: SizedBox(
        width: 46,
        height: 46,
        child: RemoteImage(
          url: achievement.image,
          tier: ImageTier.poster,
          radius: 12,
        ),
      ),
      title: Text(
        achievement.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.texts.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        achievement.description,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: context.texts.bodySmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      trailing: MetaChip(
        label: l10n.detailAchievementPercent(achievement.percentLabel),
        icon: Icons.emoji_events_outlined,
        color: Palette.gold,
        dense: true,
      ),
    );
  }
}

class _MiniShelf extends StatelessWidget {
  const _MiniShelf({required this.games});

  final List<GameSummary> games;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 240,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: games.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder:
            (context, index) => GamePosterCard(game: games[index], width: 128),
      ),
    );
  }
}

class _StoreList extends StatelessWidget {
  const _StoreList({required this.detail});

  final GameDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AppSurface(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            for (final entry in detail.storeDetails)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 2,
                ),
                leading: RemoteAvatar(
                  url: entry.store.imageBackground,
                  size: 40,
                ),
                title: Text(
                  entry.store.name,
                  style: context.texts.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  entry.store.domain,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                onTap:
                    () => _launchExternal(
                      context,
                      entry.url ?? 'https://${entry.store.domain}',
                    ),
              ),
            if (detail.summary.isUpcoming)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                child: Text(
                  l10n.detailTba,
                  style: context.texts.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RedditList extends StatelessWidget {
  const _RedditList({required this.posts});

  final List<RedditPost> posts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AppSurface(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            for (final post in posts.take(6))
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                leading: const AppIconBadge(
                  icon: Icons.forum_outlined,
                  size: 36,
                  solid: true,
                ),
                title: Text(
                  post.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  [
                    if (post.username != null) post.username!,
                    if (post.created != null)
                      Fmt.relative(post.created, context.localeTag),
                  ].join(' • '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                onTap:
                    post.url == null
                        ? null
                        : () => _launchExternal(context, post.url!),
              ),
          ],
        ),
      ),
    );
  }
}

Future<void> _launchExternal(BuildContext context, String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null ||
      (uri.scheme != 'https' && uri.scheme != 'http') ||
      uri.host.isEmpty) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.errorNotFound)));
    return;
  }
  try {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.errorNotFound)));
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.errorTitle)));
    }
  }
}

class _Links extends StatelessWidget {
  const _Links({required this.detail});

  final GameDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final links = <(String, String, IconData)>[
      if (detail.website != null)
        (l10n.browseWebsite, detail.website!, Icons.language),
      if (detail.redditUrl != null)
        (
          '${l10n.detailReddit} (${detail.redditCount})',
          detail.redditUrl!,
          Icons.forum_outlined,
        ),
      if (detail.twitchCount > 0)
        (
          '${l10n.detailTwitch} (${detail.twitchCount})',
          'https://www.twitch.tv/search?term=${Uri.encodeComponent(detail.summary.name)}',
          Icons.live_tv,
        ),
      if (detail.youtubeCount > 0)
        (
          '${l10n.detailYoutube} (${detail.youtubeCount})',
          'https://www.youtube.com/results?search_query=${Uri.encodeComponent('${detail.summary.name} game')}',
          Icons.smart_display_outlined,
        ),
      if (detail.metacriticUrl != null)
        (
          l10n.detailMetacritic,
          detail.metacriticUrl!,
          Icons.fact_check_outlined,
        ),
    ];

    if (links.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.detailExternalLinks),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppSurface(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (final link in links)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 2,
                    ),
                    leading: AppIconBadge(icon: link.$3, size: 36, solid: true),
                    title: Text(
                      link.$1,
                      style: context.texts.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      link.$2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                    onTap: () => _launchExternal(context, link.$2),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
