import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/context_x.dart';
import '../../data/models/game_query.dart';

String orderingLabel(BuildContext context, GameOrdering ordering) {
  final l10n = context.l10n;
  return switch (ordering) {
    GameOrdering.rating => l10n.sortRating,
    GameOrdering.added => l10n.sortAdded,
    GameOrdering.releasedDesc => l10n.sortRelease,
    GameOrdering.releasedAsc => l10n.sortReleaseOldest,
    GameOrdering.metacritic => l10n.detailMetacritic,
    GameOrdering.ratingsCount => l10n.sortReviews,
    GameOrdering.playtime => l10n.sortPlaytime,
    GameOrdering.nameAsc => l10n.sortNameAsc,
    GameOrdering.nameDesc => l10n.sortNameDesc,
    GameOrdering.createdDesc => l10n.sortCreated,
    GameOrdering.updatedDesc => l10n.sortUpdated,
    GameOrdering.matches => l10n.sortMatches,
  };
}

/// Ordering picker. Only orders that the live API actually honour are offered.
class SortMenuButton extends StatelessWidget {
  const SortMenuButton({
    super.key,
    required this.ordering,
    required this.onChanged,
  });

  final GameOrdering ordering;
  final ValueChanged<GameOrdering> onChanged;

  static const _choices = <GameOrdering>[
    GameOrdering.rating,
    GameOrdering.added,
    GameOrdering.releasedDesc,
    GameOrdering.releasedAsc,
    GameOrdering.ratingsCount,
    GameOrdering.metacritic,
    GameOrdering.playtime,
    GameOrdering.nameAsc,
    GameOrdering.nameDesc,
    GameOrdering.createdDesc,
    GameOrdering.updatedDesc,
  ];

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<GameOrdering>(
      tooltip: context.l10n.sort,
      initialValue: ordering,
      position: PopupMenuPosition.under,
      constraints: const BoxConstraints(minWidth: 210, maxWidth: 280),
      onSelected: onChanged,
      itemBuilder:
          (context) => [
            for (final choice in _choices)
              PopupMenuItem(
                value: choice,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color:
                        choice == ordering
                            ? context.colors.primary.withValues(alpha: 0.1)
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        choice == ordering
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked,
                        size: 18,
                        color:
                            choice == ordering
                                ? context.colors.primary
                                : context.colors.outline,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          orderingLabel(context, choice),
                          style: context.texts.labelMedium?.copyWith(
                            fontWeight:
                                choice == ordering
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: context.colors.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.sort_rounded, size: 19),
            const SizedBox(width: 6),
            const Icon(Icons.expand_more_rounded, size: 16),
          ],
        ),
      ),
    );
  }
}
