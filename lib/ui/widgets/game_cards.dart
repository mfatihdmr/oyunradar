import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/context_x.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/game_models.dart';
import '../../state/library.dart';
import 'app_ui.dart';
import 'remote_image.dart';

/// Compact numeric rating, coloured by score like the rest of the app.
class RatingBadge extends StatelessWidget {
  const RatingBadge({
    super.key,
    required this.rating,
    this.count,
    this.small = false,
  });

  final double rating;
  final int? count;
  final bool small;

  @override
  Widget build(BuildContext context) {
    if (rating <= 0 && count == null) return const SizedBox.shrink();
    final color = Palette.ratingColor(rating);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 7 : 9,
        vertical: small ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: context.isDark ? 0.12 : 0.09),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: small ? 12 : 14, color: color),
          const SizedBox(width: 3),
          Text(
            Fmt.decimal(rating, context.localeTag, digits: 1),
            style: (small
                    ? context.texts.labelSmall
                    : context.texts.labelMedium)
                ?.copyWith(fontWeight: FontWeight.w700, color: color),
          ),
          if (count != null) ...[
            const SizedBox(width: 4),
            Text(
              Fmt.compact(count, context.localeTag),
              style: context.texts.labelSmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class GamePosterCard extends StatelessWidget {
  const GamePosterCard({super.key, required this.game, this.width, this.onTap});

  final GameSummary game;

  /// Fixed width for horizontal shelves; `null` lets the card fill a grid cell.
  final double? width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Material(
      color: context.isDark ? Palette.darkSurfaceHigh : context.colors.surface,
      elevation: context.isDark ? 0 : 2,
      shadowColor: Colors.black.withValues(alpha: 0.16),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color:
              context.isDark
                  ? Palette.accent.withValues(alpha: 0.16)
                  : context.colors.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: InkWell(
        onTap: onTap ?? () => context.push('/game/${game.idOrSlug}'),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: AspectRatio(
                  aspectRatio: 0.75,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      RemoteImage(
                        url: game.backgroundImage,
                        tier: ImageTier.poster,
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Color(0x66000000)],
                            stops: [0.55, 1],
                          ),
                        ),
                      ),
                      if (game.isUpcoming)
                        Positioned(
                          left: 6,
                          top: 6,
                          child: _Pill(
                            label: context.l10n.detailTba,
                            color: Palette.accentAlt,
                          ),
                        ),
                      if (game.rating > 0)
                        Positioned(
                          right: 6,
                          top: 6,
                          child: _Pill(
                            label: Fmt.decimal(
                              game.rating,
                              context.localeTag,
                              digits: 1,
                            ),
                            color: Palette.ratingColor(game.rating),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      game.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.texts.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _subtitle(context, game),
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
    );

    return width == null ? card : SizedBox(width: width, child: card);
  }

  static String _subtitle(BuildContext context, GameSummary game) {
    final parts = <String>[];
    if (game.release != null) parts.add(game.yearLabel);
    if (game.genres.isNotEmpty) parts.add(game.genres.first.name);
    if (parts.isEmpty) parts.add(Fmt.compact(game.added, context.localeTag));
    return parts.join(' • ');
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.85)),
      ),
      child: Text(
        label,
        style: context.texts.labelSmall?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class GameListTile extends ConsumerWidget {
  const GameListTile({
    super.key,
    required this.game,
    this.showFavourite = true,
    this.onTap,
    this.trailing,
  });

  final GameSummary game;
  final bool showFavourite;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liked =
        showFavourite &&
        ref.watch(libraryProvider.select((s) => s.isLiked(game.slug)));

    return AppSurface(
      onTap: onTap ?? () => context.push('/game/${game.idOrSlug}'),
      padding: const EdgeInsets.all(8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: SizedBox(
              width: 68,
              height: 92,
              child: RemoteImage(
                url: game.backgroundImage,
                tier: ImageTier.poster,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  game.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _meta(context, game),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 5,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    RatingBadge(
                      rating: game.rating,
                      count: game.ratingsCount,
                      small: true,
                    ),
                    if (game.metacritic != null)
                      _MiniScore(score: game.metacritic!),
                    if (game.playtime > 0)
                      MetaChip(
                        label: '${game.playtime} h',
                        icon: Icons.schedule_rounded,
                        color: context.colors.onSurfaceVariant,
                        dense: true,
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (trailing != null || showFavourite)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child:
                  trailing ??
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () async {
                      final added = await ref
                          .read(libraryProvider.notifier)
                          .toggleLiked(game);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context)
                        ..clearSnackBars()
                        ..showSnackBar(
                          SnackBar(
                            duration: const Duration(seconds: 2),
                            content: Text(
                              added
                                  ? context.l10n.favSaved
                                  : context.l10n.favRemoved,
                            ),
                          ),
                        );
                    },
                    tooltip:
                        liked ? context.l10n.favRemove : context.l10n.favAdd,
                    icon: Icon(
                      liked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: liked ? Palette.danger : context.colors.outline,
                    ),
                  ),
            ),
        ],
      ),
    );
  }

  static String _meta(BuildContext context, GameSummary game) {
    final parts = <String>[];
    final year = game.release != null ? game.yearLabel : null;
    if (year != null) parts.add(year);
    if (game.platformNames.isNotEmpty) {
      parts.add(game.platformNames.take(3).join(', '));
    }
    if (game.storeNames.isNotEmpty) {
      parts.add(game.storeNames.take(2).join(', '));
    }
    return parts.join(' • ');
  }
}

class _MiniScore extends StatelessWidget {
  const _MiniScore({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    final color =
        score >= 75
            ? Palette.success
            : (score >= 50 ? Palette.gold : Palette.danger);
    return MetaChip(label: 'MC $score', color: color, dense: true);
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.onSeeAll,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final titleRow = Row(
      children: [
        Container(
          width: 4,
          height: subtitle == null ? 24 : 36,
          decoration: BoxDecoration(
            gradient: Palette.heroGradient,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: context.texts.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: context.texts.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        if (onSeeAll != null)
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onSeeAll,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.l10n.seeAll,
                    style: context.texts.labelMedium?.copyWith(
                      color: context.colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, size: 17),
                ],
              ),
            ),
          ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 16, 10),
      child: titleRow,
    );
  }
}

class GameTagChips extends StatelessWidget {
  const GameTagChips({
    super.key,
    required this.labels,
    this.max = 8,
    this.onTap,
  });

  final List<String> labels;
  final int max;
  final void Function(String label)? onTap;

  @override
  Widget build(BuildContext context) {
    final shown = labels.take(max).toList(growable: false);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final label in shown)
          ActionChip(
            label: Text(label),
            onPressed: onTap == null ? null : () => onTap!(label),
          ),
      ],
    );
  }
}

/// Small helper used by several screens: the library flag row.
class LibraryActions extends ConsumerWidget {
  const LibraryActions({super.key, required this.game});

  final GameSummary game;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(libraryProvider);
    final controller = ref.read(libraryProvider.notifier);
    final liked = state.isLiked(game.slug);
    final wishlisted = state.isWishlisted(game.slug);
    final played = state.isPlayed(game.slug);

    void announce(String label) =>
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              duration: const Duration(seconds: 2),
              content: Text(label),
            ),
          );

    return Row(
      children: [
        _Action(
          icon: liked ? Icons.favorite : Icons.favorite_border,
          active: liked,
          color: Palette.danger,
          label: liked ? context.l10n.favRemove : context.l10n.favAdd,
          onTap: () async {
            final added = await controller.toggleLiked(game);
            if (!context.mounted) return;
            announce(added ? context.l10n.favSaved : context.l10n.favRemoved);
          },
        ),
        const SizedBox(width: 10),
        _Action(
          icon: wishlisted ? Icons.bookmark_added : Icons.bookmark_add_outlined,
          active: wishlisted,
          color: Palette.accentAlt,
          label: context.l10n.favMarkWishlist,
          onTap: () async {
            final added = await controller.toggleWishlist(game);
            if (!context.mounted) return;
            announce(added ? context.l10n.favSaved : context.l10n.favRemoved);
          },
        ),
        const SizedBox(width: 10),
        _Action(
          icon: played ? Icons.verified : Icons.play_circle_outline,
          active: played,
          color: Palette.success,
          label: context.l10n.favMarkPlayed,
          onTap: () async {
            final added = await controller.togglePlayed(game);
            if (!context.mounted) return;
            announce(added ? context.l10n.favSaved : context.l10n.favRemoved);
          },
        ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.active,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final bool active;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: FilledButton.tonalIcon(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          backgroundColor:
              active
                  ? color.withValues(alpha: context.isDark ? 0.16 : 0.12)
                  : context.colors.surfaceContainerHigh,
          foregroundColor: active ? color : context.colors.onSurfaceVariant,
        ),
        icon: Icon(icon, size: 18, color: active ? color : null),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}
