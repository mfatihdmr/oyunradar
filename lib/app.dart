import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ads/ad_widgets.dart';
import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'l10n/generated/app_localizations.dart';
import 'router.dart';
import 'state/providers.dart';
import 'state/reminders.dart';
import 'ui/widgets/state_views.dart';

class OyunRadarApp extends ConsumerWidget {
  const OyunRadarApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final online = ref.watch(isOnlineProvider);
    // Activates the reminder sync provider and routes notification taps.
    ref.watch(reminderSyncProvider);
    final reminders = ref.watch(releaseReminderServiceProvider);
    reminders.onOpenGame = (slug) {
      ref.read(appRouterProvider).go('/game/$slug');
    };
    // Deferred: a cold-start tap must not navigate mid-build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      reminders.flushPending();
    });

    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      locale: settings.locale,
      supportedLocales: supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: ref.watch(appRouterProvider),
      // Cached lists are shown while offline, so the user only needs to know
      // once, globally, that the network is gone.
      builder: (context, child) => Column(
        children: [
          if (!online && !settings.lowData) const OfflineBanner(),
          Expanded(child: child ?? const SizedBox.shrink()),
        ],
      ),
    );
  }
}

/// Exposed for widget tests: keeps ad initialisation out of the test path.
class TestHarness extends ConsumerWidget {
  const TestHarness({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: supportedLocales,
      home: child,
    );
  }
}

/// Bottom banner shared by every tab, so the ad unit is loaded once.
class AppBanner extends ConsumerWidget {
  const AppBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(adsVisibleProvider)) return const SizedBox.shrink();
    return const BannerSlot();
  }
}
