// lib/core/ad_manager.dart
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdManager {
  static bool _initialized = false;
  static bool useTestAds = true;
  // Test IDs provided by Google. Replace with real unit IDs in production.
  static String bannerAdUnitId = kDebugMode
      ? 'ca-app-pub-3940256099942544/6300978111' // test banner
      : 'YOUR_PROD_BANNER_ID';

  static String interstitialAdUnitId = kDebugMode
      ? 'ca-app-pub-3940256099942544/1033173712' // test interstitial
      : 'YOUR_PROD_INTERSTITIAL_ID';

  static String rewardedAdUnitId = kDebugMode
      ? 'ca-app-pub-3940256099942544/5224354917' // test rewarded
      : 'YOUR_PROD_REWARDED_ID';

  static InterstitialAd? _interstitialAd;
  static RewardedAd? _rewardedAd;
  static BannerAd? createBannerAd({BannerAdListener? listener}) {
    return BannerAd(
      adUnitId: bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: listener ?? BannerAdListener(
        onAdLoaded: (ad) => debugPrint('Banner loaded.'),
        onAdFailedToLoad: (ad, err) {
          debugPrint('Banner failed to load: $err');
          ad.dispose();
        },
      ),
    );
  }

  static Future<void> initialize() async {
    if (!_initialized) {
      await MobileAds.instance.initialize();
      _initialized = true;
      loadInterstitial();
      loadRewarded();
    }
  }

  // Interstitial
  static void loadInterstitial() {
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _interstitialAd?.setImmersiveMode(true);
          debugPrint('Interstitial loaded');
        },
        onAdFailedToLoad: (err) {
          debugPrint('Failed to load interstitial: $err');
          _interstitialAd = null;
        },
      ),
    );
  }

  static void showInterstitial(VoidCallback? onClosed) {
    if (_interstitialAd == null) {
      debugPrint('Interstitial not ready; loading');
      loadInterstitial();
      onClosed?.call();
      return;
    }
    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitialAd = null;
        loadInterstitial(); // preload next
        onClosed?.call();
      },
      onAdFailedToShowFullScreenContent: (ad, err) {
        ad.dispose();
        _interstitialAd = null;
        loadInterstitial();
        onClosed?.call();
      },
    );
    _interstitialAd!.show();
  }

  // Rewarded
  static void loadRewarded() {
    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          debugPrint('Rewarded ad loaded');
        },
        onAdFailedToLoad: (err) {
          debugPrint('Rewarded failed to load: $err');
          _rewardedAd = null;
        },
      ),
    );
  }

  static void showRewarded({
    required Function(RewardItem) onRewardEarned,
    Function()? onAdClosed,
  }) {
    if (_rewardedAd == null) {
      debugPrint('Rewarded ad not ready, loading');
      loadRewarded();
      onAdClosed?.call();
      return;
    }
    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedAd = null;
        loadRewarded();
        onAdClosed?.call();
      },
      onAdFailedToShowFullScreenContent: (ad, err) {
        ad.dispose();
        _rewardedAd = null;
        loadRewarded();
        onAdClosed?.call();
      },
    );
    _rewardedAd!.show(onUserEarnedReward: (ad, reward) {
      onRewardEarned(reward);
    });
  }
}
