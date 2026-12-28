import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/context_x.dart';
import '../../data/models/game_query.dart';
import '../../data/models/references.dart';
import '../../state/games.dart';
import 'app_ui.dart';
import 'state_views.dart';

/// Filter sheet. Everything the live API honours is sent upstream — including
/// the release-year range via `dates`; rating, vote-count and upcoming
/// refinements are applied on device because RAWG silently ignores those
/// parameters (verified against the API).
class FilterSheet extends ConsumerStatefulWidget {
  const FilterSheet({super.key, required this.initial, required this.onApply});

  final GameQuery initial;
  final void Function(GameQuery result) onApply;

  static Future<void> show(
    BuildContext context, {
    required GameQuery initial,
    required void Function(GameQuery result) onApply,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => FilterSheet(initial: initial, onApply: onApply),
  );

  static const int yearFloor = 1980;
  static int get yearCeil => DateTime.now().year + 1;
  static const List<int> voteOptions = [0, 50, 200, 1000, 5000];

  @override
  ConsumerState<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<FilterSheet> {
  late final Set<int> _platforms = {...widget.initial.platforms};
  late final Set<int> _parentPlatforms = {...widget.initial.parentPlatforms};
  late final Set<int> _genres = {...widget.initial.genres};
  late final Set<String> _tags = {...widget.initial.tags};
  late final Set<int> _stores = {...widget.initial.stores};
  late final Set<int> _developers = {...widget.initial.developers};
  late final Set<int> _publishers = {...widget.initial.publishers};
  late final Set<int> _creators = {...widget.initial.creators};

  late double _minRating = widget.initial.minRating ?? 0;
  late int _minVotes = widget.initial.minVotes ?? 0;
  late int _yearFrom = widget.initial.yearFrom ?? FilterSheet.yearFloor;
  late int _yearTo = widget.initial.yearTo ?? FilterSheet.yearCeil;
  late bool _upcoming = widget.initial.upcomingOnly;
  late bool _hideMature = widget.initial.hideMature;

  void _apply() {
    widget.onApply(
      GameQuery(
        search: widget.initial.search,
        ordering: widget.initial.ordering,
        platforms: _platforms.toList(),
        parentPlatforms: _parentPlatforms.toList(),
        genres: _genres.toList(),
        tags: _tags.toList(),
        stores: _stores.toList(),
        developers: _developers.toList(),
        publishers: _publishers.toList(),
        creators: _creators.toList(),
        pageSize: widget.initial.pageSize,
        minRating: _minRating > 0 ? _minRating : null,
        minVotes: _minVotes > 0 ? _minVotes : null,
        yearFrom: _yearFrom > FilterSheet.yearFloor ? _yearFrom : null,
        yearTo: _yearTo < FilterSheet.yearCeil ? _yearTo : null,
        upcomingOnly: _upcoming,
        hideMature: _hideMature,
      ),
    );
    Navigator.of(context).pop();
  }

  void _reset() {
    setState(() {
      _platforms.clear();
      _parentPlatforms.clear();
      _genres.clear();
      _tags.clear();
      _stores.clear();
      _developers.clear();
      _publishers.clear();
      _creators.clear();
      _minRating = 0;
      _minVotes = 0;
      _yearFrom = FilterSheet.yearFloor;
      _yearTo = FilterSheet.yearCeil;
      _upcoming = false;
      _hideMature = false;
    });
  }

  int get _activeCount {
    var count = 0;
    if (_platforms.isNotEmpty) count++;
    if (_parentPlatforms.isNotEmpty) count++;
    if (_genres.isNotEmpty) count++;
    if (_tags.isNotEmpty) count++;
    if (_stores.isNotEmpty) count++;
    if (_developers.isNotEmpty) count++;
    if (_publishers.isNotEmpty) count++;
    if (_creators.isNotEmpty) count++;
    if (_minRating > 0) count++;
    if (_minVotes > 0) count++;
    if (_yearFrom > FilterSheet.yearFloor || _yearTo < FilterSheet.yearCeil) {
      count++;
    }
    if (_upcoming) count++;
    if (_hideMature) count++;
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.82,
      maxChildSize: 0.95,
      builder:
          (context, controller) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 12, 8),
                child: Row(
                  children: [
                    const AppIconBadge(icon: Icons.tune_rounded, size: 42),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.filters,
                            style: context.texts.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (_activeCount > 0)
                            Text(
                              l10n.filterApplied(_activeCount),
                              style: context.texts.labelSmall?.copyWith(
                                color: context.colors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: _reset,
                      child: Text(l10n.filterReset),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: controller,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    _GroupTitle(l10n.filterPlatforms),
                    _AsyncChips<Platform, int>(
                      source: ref.watch(platformsProvider),
                      selected: _platforms,
                      idOf: (item) => item.id,
                      labelOf: (item) => item.name,
                      onToggle: (id) => _toggle(_platforms, id),
                    ),
                    _GroupTitle(l10n.filterParentPlatforms),
                    _AsyncChips<ParentPlatform, int>(
                      source: ref.watch(platformFamiliesProvider),
                      selected: _parentPlatforms,
                      idOf: (item) => item.id,
                      labelOf: (item) => item.name,
                      onToggle: (id) => _toggle(_parentPlatforms, id),
                    ),
                    _GroupTitle(l10n.filterGenres),
                    _AsyncChips<Genre, int>(
                      source: ref.watch(genresProvider),
                      selected: _genres,
                      idOf: (item) => item.id,
                      labelOf: (item) => item.name,
                      onToggle: (id) => _toggle(_genres, id),
                    ),
                    _GroupTitle(l10n.filterTags),
                    _AsyncChips<Tag, String>(
                      source: ref.watch(popularTagsProvider),
                      selected: _tags,
                      idOf: (item) => item.slug,
                      labelOf: (item) => item.name,
                      onToggle: (id) => _toggle(_tags, id),
                    ),
                    _GroupTitle(l10n.filterStores),
                    _AsyncChips<Store, int>(
                      source: ref.watch(storesProvider),
                      selected: _stores,
                      idOf: (item) => item.id,
                      labelOf: (item) => item.name,
                      onToggle: (id) => _toggle(_stores, id),
                    ),
                    _GroupTitle(l10n.filterDevelopers),
                    _AsyncChips<NamedEntity, int>(
                      source: ref
                          .watch(
                            peoplePageProvider((
                              kind: PersonKind.developer,
                              page: 1,
                              search: '',
                            )),
                          )
                          .whenData((page) => page.results),
                      selected: _developers,
                      idOf: (item) => item.id,
                      labelOf: (item) => item.name,
                      onToggle: (id) => _toggle(_developers, id),
                    ),
                    _GroupTitle(l10n.filterPublishers),
                    _AsyncChips<NamedEntity, int>(
                      source: ref
                          .watch(
                            peoplePageProvider((
                              kind: PersonKind.publisher,
                              page: 1,
                              search: '',
                            )),
                          )
                          .whenData((page) => page.results),
                      selected: _publishers,
                      idOf: (item) => item.id,
                      labelOf: (item) => item.name,
                      onToggle: (id) => _toggle(_publishers, id),
                    ),
                    _GroupTitle(l10n.filterCreators),
                    _AsyncChips<NamedEntity, int>(
                      source: ref
                          .watch(
                            peoplePageProvider((
                              kind: PersonKind.creator,
                              page: 1,
                              search: '',
                            )),
                          )
                          .whenData((page) => page.results),
                      selected: _creators,
                      idOf: (item) => item.id,
                      labelOf: (item) => item.name,
                      onToggle: (id) => _toggle(_creators, id),
                    ),
                    _GroupTitle(l10n.filterRatingRange),
                    Slider(
                      value: _minRating,
                      max: 5,
                      divisions: 10,
                      label:
                          _minRating == 0
                              ? l10n.clear
                              : _minRating.toStringAsFixed(1),
                      onChanged: (value) => setState(() => _minRating = value),
                    ),
                    _GroupTitle(l10n.filterMinVotes),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final option in FilterSheet.voteOptions)
                          ChoiceChip(
                            label: Text(option == 0 ? l10n.clear : '$option+'),
                            selected: _minVotes == option,
                            onSelected:
                                (_) => setState(() => _minVotes = option),
                          ),
                      ],
                    ),
                    _GroupTitle(l10n.filterReleaseRange),
                    Row(
                      children: [
                        Expanded(
                          child: _YearDropdown(
                            value: _yearFrom,
                            label: l10n.sortReleaseOldest,
                            onChanged:
                                (v) => setState(() {
                                  _yearFrom = v;
                                  if (_yearFrom > _yearTo) _yearTo = _yearFrom;
                                }),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _YearDropdown(
                            value: _yearTo,
                            label: l10n.sortRelease,
                            onChanged:
                                (v) => setState(() {
                                  _yearTo = v;
                                  if (_yearTo < _yearFrom) _yearFrom = _yearTo;
                                }),
                          ),
                        ),
                      ],
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.filterOnlyTba),
                      value: _upcoming,
                      onChanged: (v) => setState(() => _upcoming = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.filterHideMature),
                      value: _hideMature,
                      onChanged: (v) => setState(() => _hideMature = v),
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  border: Border(
                    top: BorderSide(
                      color: context.colors.outlineVariant.withValues(
                        alpha: 0.35,
                      ),
                    ),
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _apply,
                        icon: const Icon(Icons.check_rounded, size: 20),
                        label: Text(l10n.filterApplied(_activeCount)),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
    );
  }

  void _toggle<T>(Set<T> bucket, T id) {
    setState(() {
      if (bucket.contains(id)) {
        bucket.remove(id);
      } else {
        bucket.add(id);
      }
    });
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 10),
    child: Row(
      children: [
        Container(
          width: 3,
          height: 18,
          decoration: BoxDecoration(
            gradient: Palette.heroGradient,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 9),
        Text(
          title,
          style: context.texts.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.1,
          ),
        ),
      ],
    ),
  );
}

class _AsyncChips<Item, Id> extends ConsumerWidget {
  const _AsyncChips({
    required this.source,
    required this.selected,
    required this.idOf,
    required this.labelOf,
    required this.onToggle,
  });

  final AsyncValue<List<Item>> source;
  final Set<Id> selected;
  final Id Function(Item item) idOf;
  final String Function(Item item) labelOf;
  final void Function(Id id) onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Catalogue lists are cached; a spinner would only flicker.
    final items = source.valueOrNull;
    if (items == null) {
      return const Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          SkeletonBox(width: 72, height: 34, radius: 12),
          SkeletonBox(width: 96, height: 34, radius: 12),
          SkeletonBox(width: 62, height: 34, radius: 12),
        ],
      );
    }
    if (items.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final item in items)
          FilterChip(
            label: Text(labelOf(item)),
            selected: selected.contains(idOf(item)),
            onSelected: (_) => onToggle(idOf(item)),
          ),
      ],
    );
  }
}

class _YearDropdown extends StatelessWidget {
  const _YearDropdown({
    required this.value,
    required this.label,
    required this.onChanged,
  });

  final int value;
  final String label;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    const floor = FilterSheet.yearFloor;
    final years = [for (var y = floor; y <= FilterSheet.yearCeil; y++) y];
    return DropdownButtonFormField<int>(
      value: years.contains(value) ? value : floor,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final year in years)
          DropdownMenuItem(value: year, child: Text('$year')),
      ],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}
