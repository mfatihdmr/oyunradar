import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/storage/local_store.dart';
import '../data/models/game_models.dart';
import 'providers.dart';

enum LibraryTab { liked, wishlist, played, history }

class LibraryState {
  const LibraryState({
    this.favourites = const {},
    this.wishlist = const {},
    this.played = const {},
    this.historySlugs = const [],
    this.ratings = const {},
    this.notes = const {},
    this.games = const {},
  });

  final Set<String> favourites;
  final Set<String> wishlist;
  final Set<String> played;
  final List<String> historySlugs;
  final Map<String, double> ratings;
  final Map<String, String> notes;

  /// slug -> locally stored snapshot; the only data available offline.
  final Map<String, GameSummary> games;

  bool isLiked(String slug) => favourites.contains(slug);
  bool isWishlisted(String slug) => wishlist.contains(slug);
  bool isPlayed(String slug) => played.contains(slug);

  double? ratingFor(String slug) => ratings[slug];
  String? noteFor(String slug) => notes[slug];

  int get savedCount => favourites.length + wishlist.length + played.length;

  List<GameSummary> resolve(Iterable<String> slugs) =>
      slugs.map((s) => games[s]).whereType<GameSummary>().toList(growable: false);

  List<GameSummary> of(LibraryTab tab) => switch (tab) {
        LibraryTab.liked => resolve(favourites),
        LibraryTab.wishlist => resolve(wishlist),
        LibraryTab.played => resolve(played),
        LibraryTab.history => resolve(historySlugs),
      };

  LibraryState copyWith({
    Set<String>? favourites,
    Set<String>? wishlist,
    Set<String>? played,
    List<String>? historySlugs,
    Map<String, double>? ratings,
    Map<String, String>? notes,
    Map<String, GameSummary>? games,
  }) =>
      LibraryState(
        favourites: favourites ?? this.favourites,
        wishlist: wishlist ?? this.wishlist,
        played: played ?? this.played,
        historySlugs: historySlugs ?? this.historySlugs,
        ratings: ratings ?? this.ratings,
        notes: notes ?? this.notes,
        games: games ?? this.games,
      );
}

class LibraryController extends Notifier<LibraryState> {
  LocalStore get _store => ref.read(localStoreProvider);

  @override
  LibraryState build() {
    final store = ref.watch(localStoreProvider);
    return _readFrom(store);
  }

  LibraryState _readFrom(LocalStore store) {
    final games = <String, GameSummary>{};
    for (final entry in store.snapshots.entries) {
      final summary = GameSummary.fromSnapshot(entry.value);
      if (summary != null) games[entry.key] = summary;
    }
    return LibraryState(
      favourites: Set<String>.from(store.favourites),
      wishlist: Set<String>.from(store.wishlist),
      played: Set<String>.from(store.played),
      historySlugs: store.history,
      ratings: Map<String, double>.from(store.myRatings),
      notes: Map<String, String>.from(store.myNotes),
      games: games,
    );
  }

  void _remember(GameSummary game) {
    if (state.games.containsKey(game.slug)) return;
    state = state.copyWith(games: {...state.games, game.slug: game});
  }

  /// Persists the snapshot so the library can be drawn without the network.
  /// The first save also stamps the add date used by the yearly recap.
  Future<void> _saveSnapshot(GameSummary game) async {
    await _store.putSnapshot(game.toSnapshot());
    await _store.markLibraryAdded(game.slug);
    _remember(game);
  }

  Future<bool> toggleLiked(GameSummary game) async {
    await _saveSnapshot(game);
    final isLiked = !state.favourites.contains(game.slug);
    await _store.setFavourite(game.slug, isLiked);
    state = state.copyWith(
      favourites: _mutate(state.favourites, game.slug, isLiked),
    );
    return isLiked;
  }

  Future<bool> toggleWishlist(GameSummary game) async {
    await _saveSnapshot(game);
    final added = !state.wishlist.contains(game.slug);
    await _store.setWishlist(game.slug, added);
    state = state.copyWith(
      wishlist: _mutate(state.wishlist, game.slug, added),
    );
    return added;
  }

  Future<bool> togglePlayed(GameSummary game) async {
    await _saveSnapshot(game);
    final added = !state.played.contains(game.slug);
    await _store.setPlayed(game.slug, added);
    state = state.copyWith(played: _mutate(state.played, game.slug, added));
    return added;
  }

  static Set<String> _mutate(Set<String> source, String slug, bool add) {
    final copy = Set<String>.from(source);
    if (add) {
      copy.add(slug);
    } else {
      copy.remove(slug);
    }
    return copy;
  }

  Future<void> setRating(GameSummary game, double? value) async {
    await _saveSnapshot(game);
    await _store.setMyRating(game.slug, value);
    final ratings = Map<String, double>.from(state.ratings);
    if (value == null) {
      ratings.remove(game.slug);
    } else {
      ratings[game.slug] = value;
    }
    state = state.copyWith(ratings: ratings);
    if (value != null) {
      // Rating a game is the strongest positive signal; the prompt itself is
      // throttled inside ReviewPrompt.
      unawaited(ref.read(reviewPromptProvider).maybeRequest());
    }
  }

  Future<void> setNote(GameSummary game, String? value) async {
    await _saveSnapshot(game);
    await _store.setMyNote(game.slug, value);
    final notes = Map<String, String>.from(state.notes);
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      notes.remove(game.slug);
    } else {
      notes[game.slug] = text;
    }
    state = state.copyWith(notes: notes);
  }

  Future<void> didOpen(GameSummary game) async {
    _remember(game);
    await _store.pushHistory(game.toSnapshot());
    final list = List<String>.from(state.historySlugs.where((s) => s != game.slug))
      ..insert(0, game.slug);
    state = state.copyWith(
      historySlugs: list.take(30).toList(),
      games: {...state.games, game.slug: game},
    );
  }

  Future<void> clearHistory() async {
    await _store.clearHistory();
    state = state.copyWith(historySlugs: const []);
  }

  Future<void> resetLibrary() async {
    await _store.resetLibrary();
    state = _readFrom(_store);
  }
}

/// App lifetime: the library is small, local and needed on every screen.
final libraryProvider =
    NotifierProvider<LibraryController, LibraryState>(LibraryController.new);

/// Badge on the library tab: how many games the user liked.
final libraryBadgeProvider = Provider<int>(
  (ref) => ref.watch(libraryProvider.select((s) => s.favourites.length)),
);

final libraryTabProvider = StateProvider<LibraryTab>((ref) => LibraryTab.liked);

final librarySortProvider = StateProvider<LibrarySort>((ref) => LibrarySort.added);

enum LibrarySort { added, title, rating, release }
