import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oyunradar/app.dart';
import 'package:oyunradar/core/utils/context_x.dart';
import 'package:oyunradar/core/utils/rawg_image.dart';
import 'package:oyunradar/data/models/game_models.dart';
import 'package:oyunradar/data/models/media_models.dart';
import 'package:oyunradar/data/models/rawg_page.dart';
import 'package:oyunradar/data/models/references.dart';
import 'package:oyunradar/l10n/generated/app_localizations.dart';
import 'package:oyunradar/state/games.dart';
import 'package:oyunradar/state/library.dart';
import 'package:oyunradar/state/providers.dart';
import 'package:oyunradar/ui/screens/reviews_screen.dart';
import 'package:oyunradar/ui/widgets/game_cards.dart';
import 'package:oyunradar/ui/widgets/remote_image.dart';
import 'package:oyunradar/ui/widgets/state_views.dart';

import '../support/store.dart';

const gta = GameSummary(
  id: 3498,
  slug: 'grand-theft-auto-v',
  name: 'Grand Theft Auto V',
  release: '2013-09-17',
  rating: 4.48,
  ratingsCount: 16543,
  metacritic: 97,
  playtime: 24,
);

Future<ProviderContainer> storeBacked() async {
  final container = ProviderContainer(
    overrides: [localStoreProvider.overrideWithValue(await openTestStore())],
  );
  addTearDown(container.dispose);
  return container;
}

Widget host(
  Widget child,
  ProviderContainer container, {
  Locale locale = const Locale('en'),
}) => UncontrolledProviderScope(
  container: container,
  child: MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SafeArea(child: child)),
  ),
);

void main() {
  testWidgets('RatingBadge renders the decimal rating and vote count', (
    tester,
  ) async {
    final container = await storeBacked();
    await tester.pumpWidget(
      host(const RatingBadge(rating: 4.48, count: 16543), container),
    );

    expect(find.text('4.5'), findsOneWidget);
    expect(find.textContaining('16.5K'), findsOneWidget);
  });

  testWidgets('RatingBadge renders nothing when there is no rating', (
    tester,
  ) async {
    final container = await storeBacked();
    await tester.pumpWidget(host(const RatingBadge(rating: 0), container));
    expect(find.text('0.0'), findsNothing);
    expect(find.byIcon(Icons.star_rounded), findsNothing);
  });

  testWidgets('GameListTile shows the title, year and favourite state', (
    tester,
  ) async {
    final container = await storeBacked();
    await tester.pumpWidget(host(const GameListTile(game: gta), container));
    await tester.pumpAndSettle();

    expect(find.text('Grand Theft Auto V'), findsOneWidget);
    expect(find.textContaining('2013'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);

    await container.read(libraryProvider.notifier).toggleLiked(gta);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    expect(container.read(libraryProvider).isLiked(gta.slug), isTrue);
  });

  testWidgets('tapping the heart on a tile saves the game', (tester) async {
    final container = await storeBacked();
    await tester.pumpWidget(host(const GameListTile(game: gta), container));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.favorite_border_rounded));
    await tester.pumpAndSettle();

    expect(container.read(libraryBadgeProvider), 1);
  });

  testWidgets('RemoteImage advances through fallback URLs after errors', (
    tester,
  ) async {
    final container = await storeBacked();
    const original = 'https://media.rawg.io/media/screenshots/abc/def.jpg';
    await tester.pumpWidget(
      host(
        const RemoteImage(url: original, width: 120, height: 180),
        container,
      ),
    );

    CachedNetworkImage currentImage() =>
        tester.widget<CachedNetworkImage>(find.byType(CachedNetworkImage));

    expect(currentImage().imageUrl, RawgImage.sized(original, 640));
    currentImage().errorListener!(StateError('resize failed'));
    await tester.pump();
    expect(currentImage().imageUrl, RawgImage.small(original));

    currentImage().errorListener!(StateError('small resize failed'));
    await tester.pump();
    expect(currentImage().imageUrl, original);
  });

  testWidgets('EmptyStateView renders its optional action', (tester) async {
    final container = await storeBacked();
    var taps = 0;
    await tester.pumpWidget(
      host(
        EmptyStateView(
          icon: Icons.wifi_off,
          title: 'Nothing cached yet',
          hint: 'Connect to load the catalogue.',
          action: TextButton(
            onPressed: () => taps++,
            child: const Text('Retry'),
          ),
        ),
        container,
      ),
    );

    expect(find.text('Nothing cached yet'), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('the library tab switches between Turkish and English copy', (
    tester,
  ) async {
    final container = await storeBacked();
    final subject = Builder(
      builder: (context) => Text(context.l10n.navLibrary),
    );

    await tester.pumpWidget(host(subject, container));
    expect(find.text('My Library'), findsOneWidget);

    await tester.pumpWidget(
      host(subject, container, locale: const Locale('tr')),
    );
    expect(find.text('Kütüphanem'), findsOneWidget);
  });

  testWidgets('a plural placeholder is filled from the widget tree', (
    tester,
  ) async {
    final container = await storeBacked();
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) => Text(context.l10n.detailReviewBy('Fatih')),
        ),
        container,
      ),
    );
    expect(find.text('by Fatih'), findsOneWidget);
  });

  testWidgets('TestHarness wires the delegates screens rely on', (
    tester,
  ) async {
    final container = await storeBacked();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestHarness(
          child: Center(child: Text('subject', key: Key('subject'))),
        ),
      ),
    );
    expect(find.byKey(const Key('subject')), findsOneWidget);
    expect(find.text('subject'), findsOneWidget);
  });

  testWidgets('review platform filter preserves the game filter', (
    tester,
  ) async {
    final requests = <ReviewQuery>[];
    final container = ProviderContainer(
      overrides: [
        localStoreProvider.overrideWithValue(await openTestStore()),
        platformsProvider.overrideWith(
          (ref) async => const [Platform(id: 4, name: 'PC', slug: 'pc')],
        ),
        reviewsPageProvider.overrideWith((ref, query) async {
          requests.add(query);
          return RawgPage<RawgReview>.plain(const [
            RawgReview(
              id: 1,
              text: 'A useful review.',
              rating: 5,
              created: '2026-11-01',
              gameId: 3498,
              gameName: 'Grand Theft Auto V',
            ),
          ]);
        }),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ReviewsScreen(initialQuery: ReviewQuery(game: 3498)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('A useful review.'), findsOneWidget);
    expect(requests.single.game, 3498);

    await tester.tap(find.byIcon(Icons.filter_list_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PC'));
    await tester.pumpAndSettle();

    expect(requests.last.game, 3498);
    expect(requests.last.platform, 4);
    expect(requests.last.page, 1);
  });
}
