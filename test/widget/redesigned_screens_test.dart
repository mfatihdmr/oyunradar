import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:oyunradar/ads/ad_widgets.dart';
import 'package:oyunradar/app.dart';
import 'package:oyunradar/core/config/app_config.dart';
import 'package:oyunradar/core/network/api_exception.dart';
import 'package:oyunradar/core/network/rawg_client.dart';
import 'package:oyunradar/core/storage/local_store.dart';
import 'package:oyunradar/core/theme/app_theme.dart';
import 'package:oyunradar/core/utils/context_x.dart';
import 'package:oyunradar/data/models/game_models.dart';
import 'package:oyunradar/data/models/game_query.dart';
import 'package:oyunradar/data/models/media_models.dart';
import 'package:oyunradar/data/models/rawg_page.dart';
import 'package:oyunradar/data/models/references.dart';
import 'package:oyunradar/data/rawg_repository.dart';
import 'package:oyunradar/l10n/generated/app_localizations.dart';
import 'package:oyunradar/router.dart';
import 'package:oyunradar/state/games.dart';
import 'package:oyunradar/state/library.dart';
import 'package:oyunradar/state/list_target.dart';
import 'package:oyunradar/state/providers.dart';
import 'package:oyunradar/ui/screens/browse_screen.dart';
import 'package:oyunradar/ui/screens/gallery_screen.dart';
import 'package:oyunradar/ui/screens/game_detail_screen.dart';
import 'package:oyunradar/ui/screens/game_list_screen.dart';
import 'package:oyunradar/ui/screens/library_screen.dart';
import 'package:oyunradar/ui/screens/reviews_screen.dart';
import 'package:oyunradar/ui/screens/search_screen.dart';
import 'package:oyunradar/ui/screens/settings_screen.dart';
import 'package:oyunradar/ui/screens/shell_screen.dart';
import 'package:oyunradar/ui/widgets/app_ui.dart';
import 'package:oyunradar/ui/widgets/game_cards.dart';
import 'package:oyunradar/ui/widgets/game_list_view.dart';
import 'package:oyunradar/ui/widgets/state_views.dart';

import '../support/store.dart';

const featuredGame = GameSummary(
  id: 3498,
  slug: 'grand-theft-auto-v',
  name: 'Grand Theft Auto V',
  release: '2013-09-17',
  rating: 4.48,
  ratingsCount: 16543,
  metacritic: 97,
  playtime: 24,
  added: 18234,
  platforms: [PlatformRef(id: 4, name: 'PC', slug: 'pc')],
  genres: [
    Genre(id: 4, name: 'Action', slug: 'action'),
    Genre(id: 3, name: 'Adventure', slug: 'adventure'),
  ],
  ratings: [
    RatingBucket(id: 1, title: 'exceptional', count: 9000),
    RatingBucket(id: 2, title: 'recommended', count: 5000),
    RatingBucket(id: 3, title: 'meh', count: 1500),
    RatingBucket(id: 4, title: 'skip', count: 543),
  ],
  addedByStatus: AddedByStatus(owned: 8000, beaten: 4200, toplay: 2300),
  reviewsTextCount: 1,
);

const similarGame = GameSummary(
  id: 3328,
  slug: 'red-dead-redemption-2',
  name: 'Red Dead Redemption 2',
  release: '2018-10-26',
  rating: 4.7,
  ratingsCount: 12000,
  genres: [Genre(id: 4, name: 'Action', slug: 'action')],
);

final richDetail = GameDetail(
  summary: featuredGame,
  nameOriginal: 'Grand Theft Auto Five',
  description:
      '<p>A rich open-world adventure with a long campaign, varied missions and a detailed city to explore.</p>',
  website: 'https://example.invalid',
  redditUrl: 'https://example.invalid/reddit',
  redditCount: 12,
  twitchCount: 8,
  youtubeCount: 20,
  metacriticUrl: 'https://example.invalid/metacritic',
  metacriticPlatformScores: const [
    MetacriticPlatformScore(
      platform: 'PC',
      score: 97,
      url: 'https://example.invalid/metacritic/pc',
    ),
  ],
  alternativeNames: const ['GTA V', 'GTA 5'],
  platformDetails: const [
    GamePlatformDetail(
      platform: PlatformRef(id: 4, name: 'PC', slug: 'pc'),
      releasedAt: '2015-04-14',
      requirements: [
        PlatformRequirement(
          key: 'minimum',
          text: 'OS: Windows 8.1\nProcessor: Intel Core 2 Quad\nMemory: 4 GB',
        ),
      ],
    ),
  ],
  storeDetails: const [
    GameStoreEntry(
      store: Store(
        id: 1,
        name: 'Test Store',
        slug: 'test-store',
        domain: 'example.invalid',
      ),
      url: 'https://example.invalid/store',
    ),
  ],
  developers: const [
    NamedEntity(id: 10, name: 'Test Studio', slug: 'test-studio'),
  ],
  publishers: const [
    NamedEntity(id: 11, name: 'Test Publisher', slug: 'test-publisher'),
  ],
  reactions: const {'3': 24, '1': 5},
  screenshotsCount: 2,
  moviesCount: 1,
  achievementsCount: 1,
  screenshots: const [Screenshot(id: 1, url: ''), Screenshot(id: 2, url: '')],
  movies: const [
    RawgMovie(id: 1, name: 'Official trailer', previewUrl: '', qualities: {}),
  ],
  reviews: const [
    RawgReview(
      id: 1,
      text:
          'A detailed and entertaining world with memorable characters, excellent radio stations and countless optional activities.',
      rating: 5,
      created: '2026-11-01',
      username: 'Fatih',
      gameId: 3498,
      gameName: 'Grand Theft Auto V',
      likesCount: 18,
      platform: PlatformRef(id: 4, name: 'PC', slug: 'pc'),
    ),
  ],
  achievements: const [
    Achievement(
      id: 1,
      name: 'First Victory',
      description: 'Complete the first story mission.',
      image: '',
      percent: 42.5,
    ),
  ],
  collections: const [
    GameCollection(
      id: 1,
      name: 'Curated Collection',
      slug: 'curated-collection',
      gamesCount: 24,
    ),
  ],
  additions: const [similarGame],
);

class FakeRawgRepository implements RawgRepository {
  FakeRawgRepository(this.items);

  final List<GameSummary> items;

  @override
  Future<RawgPage<GameSummary>> games(
    GameQuery query, {
    bool forceRefresh = false,
  }) async => RawgPage.plain(items, pageSize: query.pageSize);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class ControlledRawgRepository implements RawgRepository {
  ControlledRawgRepository(this.detail);

  final GameDetail detail;
  int attempts = 0;

  @override
  Future<GameDetail> gameWithExtras(
    String idOrSlug, {
    bool forceRefresh = false,
  }) async {
    attempts++;
    if (attempts == 1) throw const BackendNotConfiguredException();
    return detail;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void useViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<ProviderContainer> testContainer({
  LocalStore? store,
  RawgRepository? repository,
  List<Override> overrides = const [],
}) async {
  final container = ProviderContainer(
    overrides: [
      localStoreProvider.overrideWithValue(store ?? await openTestStore()),
      adsVisibleProvider.overrideWithValue(false),
      onlineStatusProvider.overrideWith((ref) => Stream.value(true)),
      if (repository != null)
        rawgRepositoryProvider.overrideWithValue(repository),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Widget host(
  Widget child,
  ProviderContainer container, {
  Locale locale = const Locale('en'),
  bool dark = false,
}) => UncontrolledProviderScope(
  container: container,
  child: MaterialApp(
    theme: dark ? AppTheme.dark() : AppTheme.light(),
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  ),
);

Finder verticalScrollable() =>
    find
        .descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        )
        .first;

Future<void> expectNoOverflow(WidgetTester tester) async {
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('shell switches between navigation rail and floating bar', (
    tester,
  ) async {
    useViewport(tester, const Size(1000, 800));
    final store = await openTestStore();
    await store.setLocaleCode('en');
    await store.setThemeMode('dark');
    final names = ['explore', 'search', 'browse', 'library', 'settings'];
    final container = await testContainer(
      store: store,
      overrides: [
        appRouterProvider.overrideWith((ref) {
          final router = GoRouter(
            initialLocation: '/explore',
            routes: [
              StatefulShellRoute.indexedStack(
                builder:
                    (context, state, navigationShell) =>
                        AppShell(navigationShell: navigationShell),
                branches: [
                  for (final name in names)
                    StatefulShellBranch(
                      routes: [
                        GoRoute(
                          path: '/$name',
                          builder:
                              (_, __) => const Scaffold(
                                body: Center(child: Text('Shell content')),
                              ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          );
          ref.onDispose(router.dispose);
          return router;
        }),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const OyunRadarApp(),
      ),
    );
    await expectNoOverflow(tester);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    tester.view.physicalSize = const Size(320, 640);
    await expectNoOverflow(tester);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('search history delete removes the term from ui and storage', (
    tester,
  ) async {
    useViewport(tester, const Size(320, 640));
    final store = await openTestStore();
    await store.pushSearchTerm('Hades');
    await store.pushSearchTerm('GTA');
    final container = await testContainer(
      store: store,
      overrides: [
        genresProvider.overrideWith(
          (ref) async => const [Genre(id: 4, name: 'Action', slug: 'action')],
        ),
      ],
    );

    await tester.pumpWidget(host(const SearchScreen(), container));
    await expectNoOverflow(tester);
    expect(find.byType(InputChip), findsNWidgets(2));

    await tester.tap(
      find.descendant(
        of: find.widgetWithText(InputChip, 'Hades'),
        matching: find.byIcon(Icons.close_rounded),
      ),
    );
    await expectNoOverflow(tester);

    expect(find.text('Hades'), findsNothing);
    expect(find.byType(InputChip), findsOneWidget);
    expect(store.searchHistory, ['GTA']);
  });

  testWidgets(
    'search without a backend filters saved games locally',
    (tester) async {
      useViewport(tester, const Size(320, 640));
      final store = await openTestStore();
      await store.putSnapshot(featuredGame.toSnapshot());
      await store.putSnapshot(similarGame.toSnapshot());
      await store.setFavourite(featuredGame.slug, true);
      await store.setWishlist(similarGame.slug, true);
      final container = await testContainer(store: store);

      await tester.pumpWidget(host(const SearchScreen(), container));
      await expectNoOverflow(tester);
      expect(
        find.text(
          'Without a catalogue connection, search only covers saved games.',
        ),
        findsOneWidget,
      );
      expect(find.byTooltip('Filters'), findsNothing);

      await tester.enterText(find.byType(TextField), 'GTA');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await expectNoOverflow(tester);

      expect(container.read(searchControllerProvider).search, 'GTA');
      expect(container.read(libraryProvider).games, hasLength(2));
      expect(find.byType(ResultSummary), findsOneWidget);
      expect(find.byType(GameListTile), findsOneWidget);
      expect(find.text('Grand Theft Auto V'), findsOneWidget);
      expect(find.text('Red Dead Redemption 2'), findsNothing);
      expect(
        find.text('Uygulama henüz veri sunucusuna bağlı değil.'),
        findsNothing,
      );
    },
    skip: AppConfig.hasBackend,
  );

  testWidgets('browse categories render on a narrow dark screen', (
    tester,
  ) async {
    useViewport(tester, const Size(320, 640));
    final container = await testContainer(
      repository: FakeRawgRepository(const []),
      overrides: [
        platformFamiliesProvider.overrideWith(
          (ref) async => const [
            ParentPlatform(
              id: 1,
              name: 'PC',
              slug: 'pc',
              platforms: [
                PlatformRef(id: 4, name: 'PC', slug: 'pc', gamesCount: 12000),
              ],
            ),
            ParentPlatform(id: 2, name: 'PlayStation', slug: 'playstation'),
          ],
        ),
        platformsProvider.overrideWith(
          (ref) async => const [
            Platform(id: 4, name: 'PC', slug: 'pc', gamesCount: 12000),
          ],
        ),
        genresProvider.overrideWith(
          (ref) async => const [
            Genre(id: 4, name: 'Action', slug: 'action', gamesCount: 5000),
          ],
        ),
        popularTagsProvider.overrideWith((ref) async => const []),
        storesProvider.overrideWith((ref) async => const []),
        peoplePageProvider.overrideWith(
          (ref, key) async => RawgPage<NamedEntity>.plain(const []),
        ),
      ],
    );

    await tester.pumpWidget(
      host(
        const BrowseScreen(),
        container,
        locale: const Locale('tr'),
        dark: true,
      ),
    );
    await expectNoOverflow(tester);
    expect(find.text('PC'), findsWidgets);

    final l10n = tester.element(find.byType(BrowseScreen)).l10n;
    final genresTab = find.widgetWithText(Tab, l10n.sectionGenres);
    await tester.scrollUntilVisible(
      genresTab,
      180,
      scrollable: find.descendant(
        of: find.byType(TabBar),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(genresTab);
    await expectNoOverflow(tester);
    expect(find.text('Action'), findsOneWidget);
  });

  testWidgets(
    'library summary and tab-specific empty state fit narrow screens',
    (tester) async {
      useViewport(tester, const Size(320, 640));
      final store = await openTestStore();
      await store.setFavourite(featuredGame.slug, true);
      await store.setPlayed(featuredGame.slug, true);
      await store.pushHistory(featuredGame.toSnapshot());
      final container = await testContainer(store: store);

      await tester.pumpWidget(host(const LibraryScreen(), container));
      await expectNoOverflow(tester);
      expect(find.text('Grand Theft Auto V'), findsOneWidget);
      expect(container.read(libraryProvider).savedCount, 2);
      expect(find.byType(AppSurface), findsWidgets);

      final l10n = tester.element(find.byType(LibraryScreen)).l10n;
      await tester.tap(find.widgetWithText(Tab, l10n.favTabWishlist));
      await expectNoOverflow(tester);
      expect(find.text(l10n.emptyWishlist), findsOneWidget);
      expect(find.text(l10n.emptyWishlistHint), findsOneWidget);
    },
  );

  testWidgets('settings use compact controls and persist language changes', (
    tester,
  ) async {
    useViewport(tester, const Size(320, 640));
    final store = await openTestStore();
    final client = await RawgClient.create(deviceId: 'settings-test');
    final container = await testContainer(
      store: store,
      overrides: [
        rawgClientProvider.overrideWithValue(client),
        adPrivacyOptionsProvider.overrideWith((ref) async => false),
      ],
    );

    await tester.pumpWidget(host(const SettingsScreen(), container));
    await expectNoOverflow(tester);
    expect(find.byType(SegmentedButton), findsNothing);
    expect(find.byType(ChoiceChip), findsNWidgets(6));

    final l10n = tester.element(find.byType(SettingsScreen)).l10n;
    final turkish = await AppLocalizations.delegate.load(const Locale('tr'));
    expect(turkish.settingsCache, 'Önbellek boyutu');
    expect(turkish.settingsClearCache, 'Önbelleği temizle');
    expect(turkish.settingsCacheCleared, 'Önbellek temizlendi');
    await tester.tap(find.widgetWithText(ChoiceChip, l10n.settingsLanguageTr));
    await expectNoOverflow(tester);
    expect(
      container.read(settingsControllerProvider).locale?.languageCode,
      'tr',
    );
    expect(store.localeCode, 'tr');

    await tester.scrollUntilVisible(
      find.text(l10n.settingsLegalNote),
      320,
      scrollable: find.byType(Scrollable).first,
    );
    await expectNoOverflow(tester);
    expect(find.text(l10n.settingsLegalNote), findsOneWidget);
  });

  testWidgets('game list toggles layouts and keeps result summary visible', (
    tester,
  ) async {
    useViewport(tester, const Size(320, 640));
    final container = await testContainer(
      repository: FakeRawgRepository(const [featuredGame, similarGame]),
      overrides: [listHeaderProvider.overrideWith((ref, key) async => null)],
    );
    const target = ListTarget(kind: EntityKind.genre, id: 4, name: 'Action');

    await tester.pumpWidget(
      host(const GameListScreen(target: target), container),
    );
    await expectNoOverflow(tester);
    expect(find.byType(GamePosterCard), findsNWidgets(2));
    expect(find.byType(ResultSummary), findsOneWidget);
    expect(find.byTooltip('List view'), findsOneWidget);
    expect(find.byTooltip('Filters'), findsOneWidget);

    await tester.tap(find.byTooltip('List view'));
    await expectNoOverflow(tester);
    expect(find.byType(GameListTile), findsNWidgets(2));
    expect(find.byType(ResultSummary), findsOneWidget);
    expect(find.byTooltip('Grid view'), findsOneWidget);
  });

  testWidgets('rich game detail lays out every section on a narrow screen', (
    tester,
  ) async {
    useViewport(tester, const Size(320, 640));
    final container = await testContainer(
      overrides: [
        gameDetailProvider.overrideWith((ref, id) async => richDetail),
        similarGamesProvider.overrideWith(
          (ref, game) async => const [similarGame],
        ),
      ],
    );

    await tester.pumpWidget(
      host(const GameDetailScreen(idOrSlug: 'grand-theft-auto-v'), container),
    );
    await expectNoOverflow(tester);
    expect(find.text('Grand Theft Auto V'), findsWidgets);

    for (final text in [
      'Test Studio',
      'First Victory',
      'Curated Collection',
      'Red Dead Redemption 2',
      'Test Store',
      'example.invalid',
    ]) {
      final target = find.text(text);
      if (target.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          target,
          360,
          scrollable: verticalScrollable(),
        );
      } else {
        await tester.ensureVisible(target.first);
      }
      await expectNoOverflow(tester);
      expect(target, findsWidgets);
    }
  });

  testWidgets('saved game detail stays readable and can retry live data', (
    tester,
  ) async {
    useViewport(tester, const Size(320, 640));
    final store = await openTestStore();
    await store.putSnapshot(featuredGame.toSnapshot());
    final repository = ControlledRawgRepository(richDetail);
    final container = await testContainer(
      store: store,
      repository: repository,
      overrides: [
        similarGamesProvider.overrideWith((ref, game) async => const []),
      ],
    );

    await tester.pumpWidget(
      host(const GameDetailScreen(idOrSlug: 'grand-theft-auto-v'), container),
    );
    await expectNoOverflow(tester);
    expect(find.text('Grand Theft Auto V'), findsWidgets);
    expect(find.text('Saved game details'), findsOneWidget);
    expect(
      find.text('The app is not connected to a data server yet.'),
      findsNothing,
    );
    expect(repository.attempts, 1);

    final retry = find.text('Try again');
    await tester.scrollUntilVisible(
      retry,
      360,
      scrollable: verticalScrollable(),
    );
    await tester.tap(retry);
    await expectNoOverflow(tester);

    expect(repository.attempts, 2);
    expect(find.text('Saved game details'), findsNothing);
  });

  testWidgets('similar games error offers a working retry', (tester) async {
    useViewport(tester, const Size(320, 640));
    var attempts = 0;
    final container = await testContainer(
      overrides: [
        gameDetailProvider.overrideWith((ref, id) async => richDetail),
        similarGamesProvider.overrideWith((ref, game) async {
          attempts++;
          if (attempts == 1) throw const NetworkException();
          return const [similarGame];
        }),
      ],
    );

    await tester.pumpWidget(
      host(const GameDetailScreen(idOrSlug: 'grand-theft-auto-v'), container),
    );
    await expectNoOverflow(tester);
    await tester.scrollUntilVisible(
      find.byType(ErrorRetryView),
      360,
      scrollable: verticalScrollable(),
    );
    await expectNoOverflow(tester);
    expect(attempts, 1);

    final l10n = tester.element(find.byType(ErrorRetryView)).l10n;
    await tester.tap(
      find.descendant(
        of: find.byType(ErrorRetryView),
        matching: find.text(l10n.retry),
      ),
    );
    await expectNoOverflow(tester);
    expect(attempts, 2);
    expect(find.text('Red Dead Redemption 2'), findsWidgets);
  });

  testWidgets('gallery keeps controls readable and lists multiple trailers', (
    tester,
  ) async {
    useViewport(tester, const Size(320, 640));
    final container = await testContainer();
    const movies = [
      RawgMovie(id: 1, name: 'Trailer one', previewUrl: '', qualities: {}),
      RawgMovie(id: 2, name: 'Trailer two', previewUrl: '', qualities: {}),
    ];

    await tester.pumpWidget(
      host(
        const GalleryScreen(
          args: GalleryArgs(
            urls: ['', ''],
            index: 0,
            title: 'Grand Theft Auto V',
            movies: movies,
          ),
        ),
        container,
      ),
    );
    await expectNoOverflow(tester);
    final l10n = tester.element(find.byType(GalleryScreen)).l10n;
    expect(find.byIcon(Icons.share_outlined), findsOneWidget);
    expect(find.text(l10n.galleryZoomHint), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsWidgets);
    expect(find.byType(ListView), findsOneWidget);

    await tester.tap(find.text(l10n.detailOpenTrailer));
    await expectNoOverflow(tester);
    expect(find.text('Trailer one'), findsOneWidget);
    expect(find.text('Trailer two'), findsOneWidget);
    expect(find.text(l10n.sectionVideos), findsOneWidget);
  });

  testWidgets('empty gallery stays dark under a light app theme', (
    tester,
  ) async {
    useViewport(tester, const Size(320, 640));
    final container = await testContainer();
    await tester.pumpWidget(
      host(
        const GalleryScreen(
          args: GalleryArgs(urls: [], index: 0, title: 'Empty'),
        ),
        container,
      ),
    );
    await expectNoOverflow(tester);
    final l10n = tester.element(find.byType(GalleryScreen)).l10n;
    expect(find.text(l10n.errorNotFound), findsOneWidget);
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      Colors.black,
    );
  });

  testWidgets('long review expands and collapses without narrow overflow', (
    tester,
  ) async {
    useViewport(tester, const Size(320, 640));
    final container = await testContainer();
    final reviewText = List.filled(
      6,
      'This is a deliberately long community review that checks the expanded reading state.',
    ).join(' ');
    final review = RawgReview(
      id: 1,
      text: reviewText,
      rating: 4,
      created: '2026-11-01',
      username: 'Fatih',
      gameName: 'Grand Theft Auto V',
      likesCount: 9,
      platform: PlatformRef(id: 4, name: 'PC', slug: 'pc'),
    );

    await tester.pumpWidget(
      host(
        Scaffold(
          body: SingleChildScrollView(
            child: ReviewTile(review: review, dense: true),
          ),
        ),
        container,
      ),
    );
    await expectNoOverflow(tester);
    final text = tester.widget<Text>(find.text(review.text));
    expect(text.maxLines, 4);

    await tester.tap(find.text('Show more'));
    await expectNoOverflow(tester);
    expect(tester.widget<Text>(find.text(review.text)).maxLines, isNull);
    expect(find.text('Show less'), findsOneWidget);

    await tester.tap(find.text('Show less'));
    await expectNoOverflow(tester);
    expect(tester.widget<Text>(find.text(review.text)).maxLines, 4);
  });
}
