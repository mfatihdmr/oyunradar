import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/context_x.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/game_models.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../state/wrapped.dart';
import '../widgets/app_ui.dart';
import '../widgets/game_cards.dart';
import '../widgets/state_views.dart';

/// "Year in review" for the on-device library: counts, taste breakdowns and
/// stand-out games, all computed locally and shareable as plain text.
class WrappedScreen extends ConsumerWidget {
  const WrappedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final stats = ref.watch(wrappedStatsProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            ScreenHeader(
              eyebrow: '${AppConfig.appName} • ${stats.year}',
              title: l10n.wrappedTitle(stats.year),
              subtitle: l10n.wrappedSubtitle,
              trailing: IconButton.filledTonal(
                tooltip: l10n.wrappedShare,
                onPressed: stats.isEmpty ? null : () => _share(context, stats),
                icon: const Icon(Icons.share_rounded),
              ),
            ),
            if (stats.isEmpty)
              EmptyStateView(
                icon: Icons.auto_awesome_outlined,
                title: l10n.wrappedEmptyTitle,
                hint: l10n.wrappedEmptyHint,
                accent: Palette.accentAlt,
              )
            else ...[
              _HeroCard(stats: stats),
              const SizedBox(height: 14),
              _StatGrid(stats: stats),
              const SizedBox(height: 14),
              _BreakdownCard(stats: stats),
              if (stats.topUserRated != null ||
                  stats.topRawgRated != null) ...[
                const SizedBox(height: 14),
                _Standouts(stats: stats),
              ],
            ],
          ],
        ),
      ),
    );
  }

  void _share(BuildContext context, WrappedStats stats) {
    final l10n = context.l10n;
    SharePlus.instance.share(
      ShareParams(
        text: _shareText(l10n, stats, context.localeTag),
        subject: l10n.wrappedTitle(stats.year),
      ),
    );
  }

  String _shareText(
    AppLocalizations l10n,
    WrappedStats stats,
    String localeTag,
  ) {
    String pairs(List<(String, int)> items) =>
        items.map((e) => '${e.$1} (${e.$2})').join(', ');
    return [
      l10n.wrappedShareHeading(stats.year),
      '• ${l10n.wrappedStatAdded}: ${stats.addedCount} · '
          '${l10n.wrappedStatPlayed}: ${stats.played} · '
          '${l10n.wrappedStatWishlist}: ${stats.wishlist} · '
          '${l10n.wrappedStatRated}: ${stats.rated}',
      if (stats.averagePlaytimeHours > 0)
        '• ${l10n.wrappedAvgLength}: '
            '${l10n.wrappedHours(Fmt.decimal(stats.averagePlaytimeHours, localeTag))}',
      if (stats.topGenres.isNotEmpty)
        '• ${l10n.wrappedTopGenres}: ${pairs(stats.topGenres)}',
      if (stats.topPlatforms.isNotEmpty)
        '• ${l10n.wrappedTopPlatforms}: ${pairs(stats.topPlatforms)}',
      if (stats.topUserRated != null)
        '• ${l10n.wrappedFavorite}: ${stats.topUserRated!.name}',
      if (stats.topRawgRated != null)
        '• ${l10n.wrappedCritical}: ${stats.topRawgRated!.name}',
      AppConfig.playStoreUrl,
    ].join('\n');
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.stats});

  final WrappedStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: Palette.heroGradient,
        borderRadius: BorderRadius.circular(AppRadii.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${stats.year}',
            style: context.texts.displaySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.wrappedTitle(stats.year),
            style: context.texts.titleMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.85),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '${stats.addedCount}',
            style: context.texts.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            l10n.wrappedStatAdded.toLowerCase(),
            style: context.texts.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.stats});

  final WrappedStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tiles = <(String, int, IconData, Color)>[
      (l10n.wrappedStatAdded, stats.addedCount, Icons.add_rounded, Palette.accent),
      (l10n.wrappedStatPlayed, stats.played, Icons.sports_esports_rounded, Palette.success),
      (l10n.wrappedStatWishlist, stats.wishlist, Icons.bookmark_rounded, Palette.accentAlt),
      (l10n.wrappedStatRated, stats.rated, Icons.star_rounded, Palette.gold),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final tile in tiles)
              SizedBox(
                width: width,
                child: AppSurface(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppIconBadge(
                        icon: tile.$3,
                        size: 34,
                        color: tile.$4,
                        solid: true,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${tile.$2}',
                        style: context.texts.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        tile.$1,
                        style: context.texts.labelMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.stats});

  final WrappedStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppSurface(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (stats.averagePlaytimeHours > 0) ...[
            _BreakdownRow(
              icon: Icons.schedule_rounded,
              label: l10n.wrappedAvgLength,
              value: l10n.wrappedHours(
                Fmt.decimal(stats.averagePlaytimeHours, context.localeTag),
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (stats.topGenres.isNotEmpty) ...[
            _Chips(
              icon: Icons.category_outlined,
              title: l10n.wrappedTopGenres,
              items: stats.topGenres,
            ),
            const SizedBox(height: 12),
          ],
          if (stats.topPlatforms.isNotEmpty)
            _Chips(
              icon: Icons.devices_other_rounded,
              title: l10n.wrappedTopPlatforms,
              items: stats.topPlatforms,
            ),
        ],
      ),
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips({
    required this.icon,
    required this.title,
    required this.items,
  });

  final IconData icon;
  final String title;
  final List<(String, int)> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: context.colors.primary),
            const SizedBox(width: 6),
            Text(
              title,
              style: context.texts.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final item in items)
              MetaChip(label: '${item.$1} · ${item.$2}'),
          ],
        ),
      ],
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: context.colors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: context.texts.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: context.texts.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _Standouts extends StatelessWidget {
  const _Standouts({required this.stats});

  final WrappedStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (stats.topUserRated != null) ...[
          _StandoutCard(
            title: l10n.wrappedFavorite,
            icon: Icons.star_rounded,
            color: Palette.gold,
            game: stats.topUserRated!,
          ),
          const SizedBox(height: 12),
        ],
        if (stats.topRawgRated != null)
          _StandoutCard(
            title: l10n.wrappedCritical,
            icon: Icons.emoji_events_outlined,
            color: Palette.accent,
            game: stats.topRawgRated!,
          ),
      ],
    );
  }
}

class _StandoutCard extends StatelessWidget {
  const _StandoutCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.game,
  });

  final String title;
  final IconData icon;
  final Color color;
  final GameSummary game;

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIconBadge(icon: icon, size: 30, color: color, solid: true),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: context.texts.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GameListTile(game: game, showFavourite: false),
        ],
      ),
    );
  }
}
