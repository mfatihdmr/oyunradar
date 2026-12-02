import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../ads/ad_service.dart';
import '../../ads/ad_widgets.dart';
import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/context_x.dart';
import '../../core/utils/formatters.dart';
import '../../state/library.dart';
import '../../state/providers.dart';
import '../../state/reminders.dart';
import '../widgets/app_ui.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final client = ref.read(rawgClientProvider);
    final privacyOptions =
        ref.watch(adPrivacyOptionsProvider).valueOrNull ?? false;
    final savedCount = ref.watch(
      libraryProvider.select((state) => state.savedCount),
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            ScreenHeader(
              title: l10n.navSettings,
              subtitle: '${AppConfig.appName} • ${AppConfig.appVersion}',
              trailing: const AppIconBadge(
                icon: Icons.settings_rounded,
                size: 46,
              ),
            ),
            _SettingsSection(
              title: l10n.settingsAppearance,
              icon: Icons.palette_outlined,
              color: Palette.accent,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                  child: Text(
                    l10n.settingsTheme,
                    style: context.texts.labelLarge,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _SegmentedChoice<ThemeMode>(
                    selected: settings.themeMode,
                    options: [
                      (
                        ThemeMode.system,
                        l10n.settingsThemeSystem,
                        Icons.brightness_auto_outlined,
                      ),
                      (
                        ThemeMode.light,
                        l10n.settingsThemeLight,
                        Icons.light_mode_outlined,
                      ),
                      (
                        ThemeMode.dark,
                        l10n.settingsThemeDark,
                        Icons.dark_mode_outlined,
                      ),
                    ],
                    onChanged: (value) => controller.setThemeMode(value),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(
                    l10n.settingsLanguage,
                    style: context.texts.labelLarge,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: _SegmentedChoice<String>(
                    selected: settings.locale?.toLanguageTag() ?? 'system',
                    options: [
                      (
                        'system',
                        l10n.settingsThemeSystem,
                        Icons.phone_android_outlined,
                      ),
                      ('tr', l10n.settingsLanguageTr, null),
                      ('en', l10n.settingsLanguageEn, null),
                    ],
                    onChanged: (value) async {
                      await controller.setLocale(
                        value == 'system' ? null : Locale(value),
                      );
                    },
                  ),
                ),
                SwitchListTile(
                  title: Text(l10n.settingsImageQuality),
                  subtitle: Text(
                    settings.highResImages
                        ? l10n.settingsQualityHigh
                        : l10n.settingsQualityAuto,
                  ),
                  secondary: const Icon(Icons.hd_outlined),
                  value: settings.highResImages,
                  onChanged: controller.setHighResImages,
                ),
                SwitchListTile(
                  title: Text(l10n.settingsRestrictData),
                  subtitle: Text(l10n.settingsRestrictDataHint),
                  secondary: const Icon(Icons.data_saver_on_outlined),
                  value: settings.lowData,
                  onChanged: (value) {
                    controller.setLowData(value);
                    if (value && settings.highResImages) {
                      controller.setHighResImages(false);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),
            _SettingsSection(
              title: l10n.settingsAds,
              icon: Icons.ads_click_outlined,
              color: Palette.gold,
              children: [
                SwitchListTile(
                  title: Text(l10n.settingsAds),
                  subtitle: Text(l10n.settingsAdsPolicy),
                  value: settings.adsEnabled,
                  onChanged: controller.setAdsEnabled,
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(l10n.settingsAdsPolicy),
                  subtitle: Text(l10n.settingsAdsPolicyBody),
                  onTap:
                      () => showDialog<void>(
                        context: context,
                        builder:
                            (context) => AlertDialog(
                              title: Text(l10n.settingsAdsPolicy),
                              content: SingleChildScrollView(
                                child: Text(l10n.settingsAdsPolicyBody),
                              ),
                              actions: [
                                FilledButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text(l10n.close),
                                ),
                              ],
                            ),
                      ),
                ),
                if (privacyOptions)
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: Text(l10n.settingsAdPrivacyOptions),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () async {
                      final opened =
                          await ref
                              .read(adServiceProvider)
                              .showPrivacyOptions();
                      if (!context.mounted) return;
                      if (!opened) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(context.l10n.errorTitle)),
                        );
                      }
                    },
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  child: _RemoveAdsRow(premiumActive: settings.premiumActive),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _SettingsSection(
              title: l10n.settingsData,
              icon: Icons.storage_rounded,
              color: Palette.accentAlt,
              children: [
                ListTile(
                  leading: const Icon(Icons.dns_outlined),
                  title: Text(l10n.settingsCache),
                  subtitle: Text(Fmt.bytes(client.cache.diskBytes)),
                  trailing: TextButton(
                    onPressed: () async {
                      await client.cache.clear();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.settingsCacheCleared)),
                      );
                    },
                    child: Text(l10n.settingsClearCache),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _SettingsSection(
              title: l10n.settingsNotifications,
              icon: Icons.notifications_outlined,
              color: Palette.accentAlt,
              children: [
                SwitchListTile(
                  title: Text(l10n.settingsComingSoonAlerts),
                  subtitle: Text(l10n.settingsComingSoonAlertsHint),
                  secondary: const Icon(Icons.event_available_outlined),
                  value: settings.remindWishlist,
                  onChanged: (value) => _setReminders(ref, context, value),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _SettingsSection(
              title: l10n.settingsAbout,
              icon: Icons.info_outline_rounded,
              color: Palette.success,
              children: [
                ListTile(
                  leading: const Icon(Icons.verified_outlined),
                  title: Text(l10n.settingsVersion),
                  subtitle: Text(AppConfig.appVersion),
                ),
                ListTile(
                  leading: const Icon(Icons.cloud_outlined),
                  title: Text(l10n.settingsCredits),
                  subtitle: Text(
                    AppConfig.usesProxy
                        ? AppConfig.apiBaseUrl
                        : 'https://rawg.io/apidocs',
                  ),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => _open(context, 'https://rawg.io/apidocs'),
                ),
                ListTile(
                  leading: const Icon(Icons.lock_outline_rounded),
                  title: Text(l10n.settingsPrivacy),
                  enabled: AppConfig.privacyPolicyUrl.isNotEmpty,
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _open(context, AppConfig.privacyPolicyUrl),
                ),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: Text(l10n.settingsTerms),
                  enabled: AppConfig.termsUrl.isNotEmpty,
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _open(context, AppConfig.termsUrl),
                ),
                ListTile(
                  leading: const Icon(Icons.mail_outline_rounded),
                  title: Text(l10n.settingsSupport),
                  enabled: AppConfig.supportEmail.isNotEmpty,
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    final uri = Uri(
                      scheme: 'mailto',
                      path: AppConfig.supportEmail,
                      queryParameters: {
                        'subject':
                            '${AppConfig.appName} ${l10n.settingsSupport}',
                      },
                    );
                    await _open(context, uri.toString());
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.star_outline_rounded),
                  title: Text(l10n.settingsRate),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => _open(context, AppConfig.playStoreUrl),
                ),
                ListTile(
                  leading: const Icon(Icons.share_outlined),
                  title: Text(l10n.settingsShareApp),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap:
                      () => SharePlus.instance.share(
                        ShareParams(
                          text:
                              '${AppConfig.appName}: ${AppConfig.playStoreUrl}',
                          subject: AppConfig.appName,
                        ),
                      ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            AppSurface(
              accentBorder: true,
              child: ListTile(
                leading: const AppIconBadge(
                  icon: Icons.delete_sweep_outlined,
                  size: 38,
                  color: Palette.danger,
                  solid: true,
                ),
                title: Text(l10n.navLibrary),
                subtitle: Text(l10n.clearAll),
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                  color: Palette.danger,
                ),
                onTap: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder:
                        (context) => AlertDialog(
                          icon: const AppIconBadge(
                            icon: Icons.delete_sweep_outlined,
                            color: Palette.danger,
                            solid: true,
                          ),
                          title: Text(l10n.navLibrary),
                          content: Text(l10n.favCount(savedCount)),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: Text(l10n.cancel),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: Palette.danger,
                              ),
                              onPressed: () => Navigator.pop(context, true),
                              child: Text(l10n.clear),
                            ),
                          ],
                        ),
                  );
                  if (confirmed != true) return;
                  await ref.read(libraryProvider.notifier).resetLibrary();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.settingsLibraryCleared)),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.settingsLegalNote,
              textAlign: TextAlign.center,
              style: context.texts.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Enabling reminders needs the Android 13+ runtime grant first; a denial
  /// leaves the toggle off and explains where to re-enable it.
  Future<void> _setReminders(
    WidgetRef ref,
    BuildContext context,
    bool value,
  ) async {
    if (value) {
      final granted = await ref
          .read(releaseReminderServiceProvider)
          .requestPermission();
      if (!granted) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.settingsNotificationsDenied)),
          );
        }
        return;
      }
    }
    await ref
        .read(settingsControllerProvider.notifier)
        .setRemindWishlist(value);
  }

  Future<void> _open(BuildContext context, String url) async {
    if (url.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.errorNotFound)));
      return;
    }
    final uri = Uri.tryParse(url);
    final validScheme = uri?.scheme == 'https' || uri?.scheme == 'mailto';
    if (uri == null ||
        !validScheme ||
        (uri.scheme == 'https' && uri.host.isEmpty)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.errorNotFound)));
      return;
    }
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.errorNetwork)));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.errorTitle)));
      }
    }
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.title,
    required this.icon,
    required this.color,
    required this.children,
  });

  final String title;
  final IconData icon;
  final Color color;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: Row(
              children: [
                AppIconBadge(icon: icon, size: 34, color: color, solid: true),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: context.texts.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...children,
        ],
      ),
    );
  }
}

class _SegmentedChoice<T> extends StatelessWidget {
  const _SegmentedChoice({
    required this.selected,
    required this.options,
    required this.onChanged,
  });

  final T selected;
  final List<(T, String, IconData?)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 340) {
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in options)
                ChoiceChip(
                  avatar: option.$3 == null ? null : Icon(option.$3, size: 17),
                  label: Text(option.$2),
                  selected: option.$1 == selected,
                  onSelected: (_) => onChanged(option.$1),
                ),
            ],
          );
        }
        return SegmentedButton<T>(
          showSelectedIcon: false,
          expandedInsets: const EdgeInsets.all(4),
          segments: [
            for (final option in options)
              ButtonSegment(
                value: option.$1,
                icon: option.$3 == null ? null : Icon(option.$3, size: 18),
                label: Text(option.$2),
              ),
          ],
          selected: {selected},
          onSelectionChanged: (value) => onChanged(value.first),
        );
      },
    );
  }
}

class _RemoveAdsRow extends ConsumerStatefulWidget {
  const _RemoveAdsRow({required this.premiumActive});

  final bool premiumActive;

  @override
  ConsumerState<_RemoveAdsRow> createState() => _RemoveAdsRowState();
}

class _RemoveAdsRowState extends ConsumerState<_RemoveAdsRow> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = widget.premiumActive ? Palette.success : Palette.gold;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: context.isDark ? 0.16 : 0.12),
            Palette.accent.withValues(alpha: context.isDark ? 0.1 : 0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIconBadge(
                icon:
                    widget.premiumActive
                        ? Icons.verified_rounded
                        : Icons.play_circle_outline_rounded,
                color: accent,
                solid: true,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.premiumActive
                          ? l10n.rewardedUnlocked
                          : l10n.removeAds,
                      style: context.texts.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.rewardedBody,
                      style: context.texts.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!widget.premiumActive) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: _busy ? null : _request,
                icon:
                    _busy
                        ? const SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                        : const Icon(Icons.play_arrow_rounded),
                label: Text(l10n.rewardedTitle),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _request() async {
    if (_busy) return;
    setState(() => _busy = true);
    final service = ref.read(adServiceProvider);
    final earned = await service.showRewardedForAdFree();
    if (earned) {
      await ref
          .read(settingsControllerProvider.notifier)
          .grantAdFree(AdService.adFreeReward);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          earned ? context.l10n.rewardedUnlocked : context.l10n.errorNetwork,
        ),
      ),
    );
  }
}
