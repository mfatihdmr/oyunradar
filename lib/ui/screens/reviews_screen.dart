import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/context_x.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/media_models.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../state/games.dart';
import '../widgets/app_ui.dart';
import '../widgets/game_cards.dart';
import '../widgets/remote_image.dart';
import '../widgets/state_views.dart';

/// Community reviews across the catalogue (`/reviews`).
class ReviewsScreen extends ConsumerStatefulWidget {
  const ReviewsScreen({super.key, this.initialQuery = const ReviewQuery()});

  final ReviewQuery initialQuery;

  @override
  ConsumerState<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends ConsumerState<ReviewsScreen> {
  final ScrollController _controller = ScrollController();
  final List<RawgReview> _items = [];
  late ReviewQuery _query;
  int _page = 1;
  int _requestVersion = 0;
  bool _loading = false;
  bool _hasMore = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery.copyWith(page: 1);
    _controller.addListener(_onScroll);
    unawaited(_loadFirst());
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
    if (position.pixels >= position.maxScrollExtent - 400) {
      unawaited(_loadNext());
    }
  }

  Future<void> _reload({ReviewQuery? query}) {
    final next = (query ?? _query).copyWith(page: 1);
    ref.invalidate(reviewsPageProvider(next));
    return _loadFirst(query: next);
  }

  Future<void> _loadFirst({ReviewQuery? query}) async {
    if (query != null) _query = query.copyWith(page: 1);
    final version = ++_requestVersion;
    setState(() {
      _loading = true;
      _error = null;
      _items.clear();
      _page = 1;
      _hasMore = true;
    });
    await _fetch(version, 1);
  }

  Future<void> _loadNext() async {
    if (_loading || !_hasMore) return;
    final nextPage = _page + 1;
    setState(() {
      _loading = true;
      _error = null;
    });
    await _fetch(_requestVersion, nextPage);
  }

  Future<void> _fetch(int version, int page) async {
    final query = _query.copyWith(page: page);
    try {
      final result = await ref.read(reviewsPageProvider(query).future);
      if (!mounted || version != _requestVersion) return;
      final seen = _items.map((review) => review.id).toSet();
      setState(() {
        _items.addAll(result.results.where((review) => seen.add(review.id)));
        _page = page;
        _hasMore = result.hasMore;
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted || version != _requestVersion) return;
      setState(() {
        _loading = false;
        _error = error;
      });
    }
  }

  void _retry() {
    final nextPage = _items.isEmpty ? 1 : _page + 1;
    ref.invalidate(reviewsPageProvider(_query.copyWith(page: nextPage)));
    if (_items.isEmpty) {
      unawaited(_loadFirst());
    } else {
      unawaited(_loadNext());
    }
  }

  void _selectPlatform(int? platform) {
    if (_query.platform == platform) return;
    unawaited(
      _reload(
        query: _query.copyWith(
          platform: platform,
          clearPlatform: platform == null,
        ),
      ),
    );
  }

  Widget _platformMenu(AppLocalizations l10n) {
    final platforms = ref.watch(platformsProvider);
    return PopupMenuButton<int?>(
      tooltip: l10n.filterPlatforms,
      position: PopupMenuPosition.under,
      onSelected: _selectPlatform,
      itemBuilder:
          (context) => [
            PopupMenuItem<int?>(
              value: null,
              child: Text(l10n.reviewsAllPlatforms),
            ),
            ...platforms.when(
              data:
                  (items) => [
                    for (final platform in items)
                      if (platform.id > 0)
                        PopupMenuItem<int?>(
                          value: platform.id,
                          child: Text(platform.name),
                        ),
                  ],
              loading:
                  () => [
                    const PopupMenuItem<int?>(
                      enabled: false,
                      child: LoadMoreTile(),
                    ),
                  ],
              error:
                  (_, __) => [
                    PopupMenuItem<int?>(
                      enabled: false,
                      child: Text(l10n.errorTitle),
                    ),
                  ],
            ),
          ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                _query.platform == null
                    ? context.colors.outlineVariant.withValues(alpha: 0.4)
                    : context.colors.primary.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Badge(
              isLabelVisible: _query.platform != null,
              child: const Icon(Icons.filter_list_rounded, size: 19),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.expand_more_rounded, size: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final platformMatches =
        ref
            .watch(platformsProvider)
            .valueOrNull
            ?.where((item) => item.id == _query.platform)
            .map((item) => item.name)
            .toList() ??
        const <String>[];
    final platformName = platformMatches.isEmpty ? null : platformMatches.first;
    final header = ScreenHeader(
      title: l10n.sectionReviews,
      trailing: _platformMenu(l10n),
    );

    if (_error != null && _items.isEmpty) {
      return Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              header,
              Expanded(child: ErrorRetryView(error: _error!, onRetry: _retry)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            header,
            if (_query.platform != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Row(
                  children: [
                    MetaChip(
                      label: platformName ?? '${_query.platform}',
                      icon: Icons.desktop_windows_outlined,
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => _selectPlatform(null),
                      child: Text(l10n.clear),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _reload,
                child: ListView.separated(
                  controller: _controller,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                  itemCount: _items.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    if (index == _items.length) {
                      if (_loading) return const LoadMoreTile();
                      if (_error != null) {
                        return ErrorRetryView(
                          error: _error!,
                          compact: true,
                          onRetry: _retry,
                        );
                      }
                      if (_items.isEmpty) {
                        return EmptyStateView(
                          title: l10n.emptyTitle,
                          hint: l10n.searchTryThese,
                          icon: Icons.reviews_outlined,
                        );
                      }
                      return _hasMore
                          ? const SizedBox(height: 8)
                          : const EndOfListTile();
                    }
                    return ReviewTile(review: _items[index], dense: true);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReviewTile extends StatefulWidget {
  const ReviewTile({super.key, required this.review, this.dense = false});

  final RawgReview review;
  final bool dense;

  @override
  State<ReviewTile> createState() => _ReviewTileState();
}

class _ReviewTileState extends State<ReviewTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final review = widget.review;
    final dense = widget.dense;
    final gameSlug = review.gameSlug;
    final plainText = HtmlText.plain(review.text);

    return AppSurface(
      onTap: gameSlug == null ? null : () => context.push('/game/$gameSlug'),
      padding: EdgeInsets.all(dense ? 14 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RemoteAvatar(url: review.gameImageUrl, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  review.gameName ?? review.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.detailReviewBy(review.displayName),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                if (plainText.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    plainText,
                    maxLines: _expanded ? null : (dense ? 4 : 3),
                    overflow: _expanded ? null : TextOverflow.ellipsis,
                    style: context.texts.bodySmall?.copyWith(height: 1.4),
                  ),
                  if (plainText.length > 180)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () => setState(() => _expanded = !_expanded),
                        child: Text(_expanded ? l10n.viewLess : l10n.viewMore),
                      ),
                    ),
                ],
                const SizedBox(height: 6),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    RatingBadge(rating: review.rating, small: true),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.thumb_up_off_alt_rounded, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          Fmt.compact(review.likesCount, context.localeTag),
                          style: context.texts.labelSmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    if (review.platform != null)
                      MetaChip(
                        label: review.platform!.name,
                        icon: Icons.desktop_windows_outlined,
                        dense: true,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
