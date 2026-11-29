import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/context_x.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/game_query.dart';
import '../../data/models/references.dart';
import '../../state/games.dart';
import '../../state/list_target.dart';
import '../widgets/app_ui.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/game_list_view.dart';
import '../widgets/remote_image.dart';
import '../widgets/sort_menu.dart';

/// One paginated list of games for any filter combination: a shelf "see all",
/// a platform, a genre, a store, a developer or a search term.
class GameListScreen extends ConsumerStatefulWidget {
  const GameListScreen({super.key, required this.target});

  final ListTarget target;

  @override
  ConsumerState<GameListScreen> createState() => _GameListScreenState();
}

class _GameListScreenState extends ConsumerState<GameListScreen> {
  late GameQuery _query = widget.target.query;
  late GameOrdering _ordering = widget.target.query.ordering;
  late bool _asList = widget.target.kind == EntityKind.search;

  @override
  void didUpdateWidget(covariant GameListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.target.location != widget.target.location) {
      _query = widget.target.query;
      _ordering = widget.target.query.ordering;
      _asList = widget.target.kind == EntityKind.search;
    }
  }

  @override
  Widget build(BuildContext context) {
    final base = _query;
    final query = base.copyWith(ordering: _ordering);
    final listState = ref.watch(gameListProvider(query)).valueOrNull;
    final header = ref.watch(
      listHeaderProvider((
        kind: widget.target.kind.name,
        idOrSlug: widget.target.entityKey,
      )),
    );
    final entity = header.valueOrNull;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Text(
          widget.target.title.isEmpty ? l10n.searchGames : widget.target.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: _asList ? l10n.viewGrid : l10n.viewList,
            onPressed: () => setState(() => _asList = !_asList),
            icon: Icon(
              _asList ? Icons.grid_view_rounded : Icons.view_agenda_outlined,
            ),
          ),
          SortMenuButton(
            ordering: _ordering,
            onChanged: (value) => setState(() => _ordering = value),
          ),
          IconButton(
            tooltip: l10n.filters,
            onPressed: () async {
              await FilterSheet.show(
                context,
                initial: query,
                onApply:
                    (result) => setState(() {
                      _query = result;
                      _ordering = result.ordering;
                    }),
              );
            },
            icon: Badge(
              isLabelVisible: base.activeFilterCount > 0,
              label: Text('${base.activeFilterCount}'),
              backgroundColor: Palette.accent,
              child: const Icon(Icons.tune_rounded),
            ),
          ),
        ],
      ),
      body: GameListView(
        query: query,
        asList: _asList,
        header: [
          if (entity != null)
            SliverToBoxAdapter(child: _CatalogueBanner(entity: entity)),
          if (listState != null)
            SliverToBoxAdapter(child: ResultSummary(count: listState.count)),
          if (base.hasLocalRefinement)
            SliverToBoxAdapter(
              child: _LocalRefinementNote(count: base.activeFilterCount),
            ),
        ],
      ),
    );
  }
}

/// Cover art and the description RAWG keeps for the entity behind this list
/// (`/platforms/{id}`, `/genres/{id}`, `/stores/{id}`, `/tags/{slug}`,
/// `/developers/{id}`, `/publishers/{id}`), so a filter page reads like a page
/// instead of a bare result count.
class _CatalogueBanner extends StatefulWidget {
  const _CatalogueBanner({required this.entity});

  final NamedEntity entity;

  @override
  State<_CatalogueBanner> createState() => _CatalogueBannerState();
}

class _CatalogueBannerState extends State<_CatalogueBanner> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entity = widget.entity;
    final description = HtmlText.paragraphs(
      entity.description,
      maxParagraphs: 5,
    ).join('\n\n');

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
      child: AppSurface(
        padding: const EdgeInsets.all(12),
        elevated: true,
        accentBorder: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (entity.imageBackground != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Stack(
                  children: [
                    RemoteImage(
                      url: entity.imageBackground,
                      tier: ImageTier.card,
                      width: double.infinity,
                      height: 164,
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(gradient: Palette.scrim),
                    ),
                    Positioned(
                      left: 14,
                      right: 14,
                      bottom: 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entity.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.texts.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (entity.gamesCount != null)
                            Text(
                              l10n.browseGameCount(entity.gamesCount!),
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
            if (description.isNotEmpty)
              GestureDetector(
                onTap: () => setState(() => _expanded = !_expanded),
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    description,
                    maxLines: _expanded ? null : 3,
                    overflow: _expanded ? null : TextOverflow.ellipsis,
                    style: context.texts.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// RAWG ignores rating/date filters upstream, so the visible page is filtered
/// on device; the user should know the total is the unfiltered one.
class _LocalRefinementNote extends StatelessWidget {
  const _LocalRefinementNote({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: AppSurface(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            const Icon(Icons.tune_rounded, size: 16, color: Palette.accent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                context.l10n.filterApplied(count),
                style: context.texts.labelSmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
