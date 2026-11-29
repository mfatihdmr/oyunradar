import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../core/config/app_config.dart';

class AdService {
  AdService();

  static const Duration interstitialGap = Duration(minutes: 4);
  static const int detailsBeforeInterstitial = 4;
  static const Duration adFreeReward = Duration(days: 3);

  Future<void>? _initialization;
  bool _sdkReady = false;
  bool _privacyOptionsRequired = false;
  InterstitialAd? _interstitial;
  bool _interstitialLoading = false;
  RewardedAd? _rewarded;
  bool _rewardedLoading = false;
  DateTime _lastInterstitial = DateTime.fromMillisecondsSinceEpoch(0);
  int _detailViews = 0;

  bool get isReady => _sdkReady;

  Future<void> initialize() => _initialization ??= _initialize();

  Future<bool> get privacyOptionsRequired async {
    await initialize();
    return _privacyOptionsRequired;
  }

  Future<bool> showPrivacyOptions() async {
    await initialize();
    if (!_privacyOptionsRequired) return false;
    FormError? formError;
    try {
      await ConsentForm.showPrivacyOptionsForm((error) => formError = error);
      return formError == null;
    } catch (error) {
      if (kDebugMode) debugPrint('privacy options failed: $error');
      return false;
    }
  }

  Future<void> _initialize() async {
    if (!AppConfig.adsSupported) return;
    try {
      await MobileAds.instance.initialize();
      final info = ConsentInformation.instance;
      final updated = Completer<void>();
      info.requestConsentInfoUpdate(
        ConsentRequestParameters(tagForUnderAgeOfConsent: false),
        () => updated.complete(),
        (error) => updated.completeError(error),
      );
      await updated.future;

      FormError? formError;
      await ConsentForm.loadAndShowConsentFormIfRequired(
        (error) => formError = error,
      );
      final consentError = formError;
      if (consentError != null) {
        throw StateError(consentError.message);
      }

      _privacyOptionsRequired =
          await info.getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
      if (!await info.canRequestAds()) return;

      final configuredDevices = const String.fromEnvironment(
        'ADMOB_TEST_DEVICE_IDS',
      );
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(
          maxAdContentRating: MaxAdContentRating.pg,
          tagForChildDirectedTreatment: TagForChildDirectedTreatment.no,
          tagForUnderAgeOfConsent: TagForUnderAgeOfConsent.no,
          testDeviceIds:
              configuredDevices.isEmpty
                  ? const []
                  : configuredDevices
                      .split(',')
                      .map((id) => id.trim())
                      .where((id) => id.isNotEmpty)
                      .toList(),
        ),
      );
      _sdkReady = true;
    } catch (error, stack) {
      _sdkReady = false;
      _initialization = null;
      if (kDebugMode) {
        debugPrint('AdMob unavailable: $error\n$stack');
      }
    }
  }

  BannerAd createBanner({
    required String adUnitId,
    required AdSize size,
    VoidCallback? onLoaded,
    VoidCallback? onFailed,
  }) {
    late final BannerAd ad;
    ad = BannerAd(
      adUnitId: adUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => onLoaded?.call(),
        onAdFailedToLoad: (failed, error) {
          failed.dispose();
          if (kDebugMode) {
            debugPrint('banner failed: ${error.code} ${error.message}');
          }
          onFailed?.call();
        },
      ),
    );
    unawaited(ad.load());
    return ad;
  }

  Future<AdSize> bannerSizeFor(double deviceWidth) async {
    final width = deviceWidth.clamp(240, 400).truncate();
    try {
      final size =
          await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width);
      if (size != null) return size;
    } catch (_) {}
    return AdSize.banner;
  }

  void noteDetailView() {
    _detailViews++;
    if (_detailViews % detailsBeforeInterstitial == 0) {
      unawaited(preloadInterstitial());
    }
  }

  Future<bool> preloadInterstitial() async {
    if (!_sdkReady || _interstitialLoading || _interstitial != null) {
      return false;
    }
    _interstitialLoading = true;
    try {
      await InterstitialAd.load(
        adUnitId: AppConfig.admobInterstitial,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _interstitial = ad;
            ad.fullScreenContentCallback =
                FullScreenContentCallback<InterstitialAd>(
                  onAdDismissedFullScreenContent: (shown) {
                    shown.dispose();
                    _interstitial = null;
                    unawaited(preloadInterstitial());
                  },
                  onAdFailedToShowFullScreenContent: (shown, error) {
                    shown.dispose();
                    _interstitial = null;
                  },
                );
          },
          onAdFailedToLoad: (_) {},
        ),
      );
      return _interstitial != null;
    } catch (_) {
      return false;
    } finally {
      _interstitialLoading = false;
    }
  }

  bool showInterstitial() {
    final ad = _interstitial;
    if (!_sdkReady || ad == null) return false;
    if (DateTime.now().difference(_lastInterstitial) < interstitialGap) {
      return false;
    }
    _lastInterstitial = DateTime.now();
    _interstitial = null;
    unawaited(_showInterstitial(ad));
    return true;
  }

  Future<void> _showInterstitial(InterstitialAd ad) async {
    try {
      await ad.show();
    } catch (_) {
      ad.dispose();
    } finally {
      unawaited(preloadInterstitial());
    }
  }

  Future<bool> showRewardedForAdFree() async {
    if (!_sdkReady) return false;
    final cached = _rewarded;
    if (cached != null) return _showRewarded(cached);
    return _loadRewarded();
  }

  Future<bool> _loadRewarded() async {
    if (_rewardedLoading) return false;
    _rewardedLoading = true;
    final completer = Completer<bool>();
    try {
      await RewardedAd.load(
        adUnitId: AppConfig.admobRewarded,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) async {
            _rewarded = ad;
            _rewardedLoading = false;
            if (!completer.isCompleted) completer.complete(_showRewarded(ad));
          },
          onAdFailedToLoad: (_) {
            _rewardedLoading = false;
            if (!completer.isCompleted) completer.complete(false);
          },
        ),
      );
    } catch (_) {
      _rewardedLoading = false;
      if (!completer.isCompleted) completer.complete(false);
    }
    return completer.future;
  }

  Future<bool> _showRewarded(RewardedAd ad) {
    final completer = Completer<bool>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
      onAdDismissedFullScreenContent: (shown) {
        shown.dispose();
        _rewarded = null;
        if (!completer.isCompleted) completer.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (shown, error) {
        shown.dispose();
        _rewarded = null;
        if (!completer.isCompleted) completer.complete(false);
      },
    );
    unawaited(ad.show(onUserEarnedReward: (_, __) => earned = true));
    return completer.future;
  }

  void dispose() {
    _interstitial?.dispose();
    _rewarded?.dispose();
    _interstitial = null;
    _rewarded = null;
  }
}
