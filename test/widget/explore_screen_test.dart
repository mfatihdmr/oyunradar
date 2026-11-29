import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oyunradar/core/config/app_config.dart';
import 'package:oyunradar/core/network/api_exception.dart';
import 'package:oyunradar/core/theme/app_theme.dart';
import 'package:oyunradar/core/utils/context_x.dart';
import 'package:oyunradar/data/models/game_models.dart';
import 'package:oyunradar/data/models/media_models.dart';
import 'package:oyunradar/data/models/rawg_page.dart';
import 'package:oyunradar/data/models/references.dart';
import 'package:oyunradar/l10n/generated/app_localizations.dart';
import 'package:oyunradar/state/games.dart';
import 'package:oyunradar/state/providers.dart';
import 'package:oyunradar/ui/screens/explore_screen.dart';
import 'package:oyunradar/ui/widgets/state_views.dart';

import '../support/store.dart';

const featured = GameSummary(
  id: 3498,
  slug: 'grand-theft-auto-v',
  name: 'Grand Theft Auto V',
  release: '2013-09-17',
  rating: 4.48,
  ratingsCount: 16543,
  metacritic: 97,
  playtime: 24,
  added: 18234,
  genres: [
    Genre(id: 4, name: 'Action', slug: 'action'),
    Genre(id: 3, name: 'Adventure', slug: 'adventure'),
  ],
);

Future<ProviderContainer> exploreContainer() async {
  final store = await openTestStore();
  await store.pushHistory(featured.toSnapshot());
  final container = ProviderContainer(
    overrides: [
      localStoreProvider.overrideWithValue(store),
      adsVisibleProvider.overrideWithValue(false),
      databaseSizeProvider.overrideWith((ref) async => 850000),
      shelfProvider.overrideWith((ref, section) async => [featured]),
      reviewsPageProvider.overrideWith(
        (ref, query) async => RawgPage<RawgReview>.plain(const [
          RawgReview(
            id: 1,
            text: 'A useful community review.',
            rating: 5,
            created: '2026-11-01',
            gameId: 3498,
            gameName: 'Grand Theft Auto V',
          ),
        ]),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Widget exploreHost(ProviderContainer container) => UncontrolledProviderScope(
  container: container,
  child: MaterialApp(
    theme: AppTheme.dark(),
    locale: const Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: const ExploreScreen(),
  ),
);

void main() {
  testWidgets('explore renders local or catalogue mode without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = await exploreContainer();

    await tester.pumpWidget(exploreHost(container));
    await tester.pumpAndSettle();

    if (AppConfig.hasBackend) {
      expect(find.text('Katalog bağlantısı bekleniyor'), findsNothing);
      expect(find.text('Oyunu keşfet'), findsOneWidget);
      expect(find.text('Grand Theft Auto V'), findsWidgets);
      expect(find.widgetWithText(ActionChip, 'Şimdi trend'), findsOneWidget);
    } else {
      expect(find.text('Kütüphanen burada'), findsOneWidget);
      expect(find.text('Sevdiklerim'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Katalog bağlantısı bekleniyor'),
        300,
        scrollable:
            find
                .descendant(
                  of: find.byType(CustomScrollView),
                  matching: find.byType(Scrollable),
                )
                .first,
      );
      expect(find.text('Katalog bağlantısı bekleniyor'), findsOneWidget);
      expect(find.text('Kütüphanemi aç'), findsOneWidget);
      expect(find.text('Oyunu keşfet'), findsNothing);
      expect(
        find.text('Uygulama henüz veri sunucusuna bağlı değil.'),
        findsNothing,
      );
      expect(find.byIcon(Icons.refresh), findsNothing);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(find.text('Grand Theft Auto V'), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'empty offline explore keeps the library overview useful',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final store = await openTestStore();
      final container = ProviderContainer(
        overrides: [
          localStoreProvider.overrideWithValue(store),
          adsVisibleProvider.overrideWithValue(false),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(exploreHost(container));
      await tester.pumpAndSettle();

      expect(find.text('Kütüphanen burada'), findsOneWidget);
      expect(
        find.text(
          'Katalog bağlantısı kurulduğunda kaydettiğin oyunlar burada görünecek.',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
    skip: AppConfig.hasBackend,
  );

  testWidgets('a backend error does not offer an ineffective retry', (
    tester,
  ) async {
    final container = await exploreContainer();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark(),
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ErrorRetryView(
              error: BackendNotConfiguredException(),
              onRetry: () {},
            ),
          ),
        ),
      ),
    );

    final context = tester.element(find.byType(ErrorRetryView));
    expect(find.text(context.l10n.errorBackendMissing), findsOneWidget);
    expect(find.text(context.l10n.retry), findsNothing);
    expect(find.byIcon(Icons.refresh), findsNothing);
  });
}
