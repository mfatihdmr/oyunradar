import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../core/config/app_config.dart';
import '../state/providers.dart';
import '../core/utils/context_x.dart';
import 'ad_service.dart';

final adServiceProvider = Provider<AdService>((ref) {
  final service = AdService();
  ref.onDispose(service.dispose);
  unawaited(service.initialize());
  return service;
});

final adPrivacyOptionsProvider = FutureProvider<bool>(
  (ref) => ref.read(adServiceProvider).privacyOptionsRequired,
);

class BannerSlot extends ConsumerStatefulWidget {
  const BannerSlot({super.key, this.adUnitId});

  final String? adUnitId;

  @override
  ConsumerState<BannerSlot> createState() => _BannerSlotState();
}

class _BannerSlotState extends ConsumerState<BannerSlot> {
  BannerAd? _ad;
  AdSize _size = AdSize.banner;
  bool _loaded = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    ref.listenManual(adsVisibleProvider, (_, visible) {
      if (visible) {
        unawaited(_load());
      } else {
        _disposeAd();
      }
    });
    unawaited(_load());
  }

  @override
  void didUpdateWidget(covariant BannerSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.adUnitId != widget.adUnitId && ref.read(adsVisibleProvider)) {
      _disposeAd();
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    if (!ref.read(adsVisibleProvider)) return;
    final generation = ++_generation;
    final service = ref.read(adServiceProvider);
    await service.initialize();
    if (!mounted || generation != _generation || !service.isReady) return;
    if (!ref.read(adsVisibleProvider)) return;

    final size = await service.bannerSizeFor(MediaQuery.sizeOf(context).width);
    if (!mounted ||
        generation != _generation ||
        !ref.read(adsVisibleProvider)) {
      return;
    }
    setState(() => _size = size);

    final ad = service.createBanner(
      adUnitId: widget.adUnitId ?? AppConfig.admobBanner,
      size: size,
      onLoaded: () {
        if (mounted && generation == _generation) {
          setState(() => _loaded = true);
        }
      },
      onFailed: () {
        if (mounted && generation == _generation) {
          setState(() {
            _ad = null;
            _loaded = false;
          });
        }
      },
    );
    if (!mounted ||
        generation != _generation ||
        !ref.read(adsVisibleProvider)) {
      ad.dispose();
      return;
    }
    setState(() => _ad = ad);
  }

  void _disposeAd() {
    _generation++;
    _ad?.dispose();
    if (mounted) {
      setState(() {
        _ad = null;
        _loaded = false;
      });
    }
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (!ref.watch(adsVisibleProvider) || ad == null || !_loaded) {
      return const SizedBox.shrink();
    }
    final l10n = Theme.of(context).textTheme.labelSmall;
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.l10n.adLabel,
            style: l10n?.copyWith(color: Theme.of(context).colorScheme.outline),
          ),
          SizedBox(
            width: _size.width.toDouble(),
            height: _size.height.toDouble(),
            child: AdWidget(ad: ad),
          ),
        ],
      ),
    );
  }
}

class InlineAdSlot extends ConsumerStatefulWidget {
  const InlineAdSlot({
    super.key,
    this.adUnitId,
    this.size = AdSize.mediumRectangle,
  });

  final String? adUnitId;
  final AdSize size;

  @override
  ConsumerState<InlineAdSlot> createState() => _InlineAdSlotState();
}

class _InlineAdSlotState extends ConsumerState<InlineAdSlot> {
  BannerAd? _ad;
  bool _loaded = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    ref.listenManual(adsVisibleProvider, (_, visible) {
      if (visible) {
        unawaited(_load());
      } else {
        _disposeAd();
      }
    });
    unawaited(_load());
  }

  @override
  void didUpdateWidget(covariant InlineAdSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.adUnitId != widget.adUnitId ||
            oldWidget.size != widget.size) &&
        ref.read(adsVisibleProvider)) {
      _disposeAd();
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    if (!ref.read(adsVisibleProvider)) return;
    final generation = ++_generation;
    final service = ref.read(adServiceProvider);
    await service.initialize();
    if (!mounted || generation != _generation || !service.isReady) return;
    if (!ref.read(adsVisibleProvider)) return;

    final ad = service.createBanner(
      adUnitId: widget.adUnitId ?? AppConfig.admobInline,
      size: widget.size,
      onLoaded: () {
        if (mounted && generation == _generation) {
          setState(() => _loaded = true);
        }
      },
      onFailed: () {
        if (mounted && generation == _generation) {
          setState(() {
            _ad = null;
            _loaded = false;
          });
        }
      },
    );
    if (!mounted ||
        generation != _generation ||
        !ref.read(adsVisibleProvider)) {
      ad.dispose();
      return;
    }
    setState(() => _ad = ad);
  }

  void _disposeAd() {
    _generation++;
    _ad?.dispose();
    if (mounted) {
      setState(() {
        _ad = null;
        _loaded = false;
      });
    }
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    final visible = ref.watch(adsVisibleProvider);
    if (!visible || ad == null || !_loaded) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 4),
            child: Text(
              context.l10n.adLabel,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: colors.outline),
            ),
          ),
          Center(
            child: SizedBox(
              width: widget.size.width.toDouble(),
              height: widget.size.height.toDouble(),
              child: AdWidget(ad: ad),
            ),
          ),
        ],
      ),
    );
  }
}
