// lib/services/ad_service.dart
// ✅ GOOGLE ADMOB - BANNER, INTERSTITIAL, REWARDED ADS
// Firebase se Ad Unit IDs change karo bina app update kiye!

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'firebase_config_service.dart';

class AdService extends ChangeNotifier {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  final FirebaseConfigService _configService = FirebaseConfigService();

  BannerAd? _bannerAd;
  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;

  bool _isBannerAdLoaded = false;
  bool _isInterstitialAdLoaded = false;
  bool _isRewardedAdLoaded = false;

  int _videoCount = 0; // Interstitial ke liye counter

  bool get isBannerAdLoaded => _isBannerAdLoaded;
  BannerAd? get bannerAd => _bannerAd;

  // ---- INITIALIZE ----
  static Future<void> initialize() async {
    await MobileAds.instance.initialize();
  }

  // ---- BANNER AD ----
  void loadBannerAd() {
    if (!_configService.config.showBannerAds) return;

    _bannerAd = BannerAd(
      adUnitId: _configService.config.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          _isBannerAdLoaded = true;
          notifyListeners();
        },
        onAdFailedToLoad: (ad, error) {
          _isBannerAdLoaded = false;
          ad.dispose();
          debugPrint('Banner ad failed: ${error.message}');
        },
      ),
    );
    _bannerAd!.load();
  }

  // ---- LARGE BANNER (for Home Screen) ----
  BannerAd createLargeBanner() {
    return BannerAd(
      adUnitId: _configService.config.bannerAdUnitId,
      size: AdSize.mediumRectangle, // 300x250
      request: const AdRequest(),
      listener: const BannerAdListener(),
    )..load();
  }

  // ---- INTERSTITIAL AD ----
  void loadInterstitialAd() {
    if (!_configService.config.showInterstitialAds) return;

    InterstitialAd.load(
      adUnitId: _configService.config.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialAdLoaded = true;

          _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _isInterstitialAdLoaded = false;
              loadInterstitialAd(); // Agli ke liye load karo
            },
          );
        },
        onAdFailedToLoad: (error) {
          _isInterstitialAdLoaded = false;
          debugPrint('Interstitial failed: ${error.message}');
          // Retry after delay
          Future.delayed(const Duration(minutes: 1), loadInterstitialAd);
        },
      ),
    );
  }

  // Video play hone se pehle call karo
  void showInterstitialIfReady() {
    _videoCount++;
    final interval = _configService.config.interstitialAdInterval;

    if (_videoCount % interval == 0 && _isInterstitialAdLoaded && _interstitialAd != null) {
      _interstitialAd!.show();
    }
  }

  // Force show (e.g. back button press)
  bool showInterstitial() {
    if (_isInterstitialAdLoaded && _interstitialAd != null) {
      _interstitialAd!.show();
      return true;
    }
    return false;
  }

  // ---- REWARDED AD ----
  void loadRewardedAd() {
    if (!_configService.config.showRewardedAds) return;

    RewardedAd.load(
      adUnitId: _configService.config.rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isRewardedAdLoaded = true;
        },
        onAdFailedToLoad: (error) {
          _isRewardedAdLoaded = false;
          debugPrint('Rewarded ad failed: ${error.message}');
        },
      ),
    );
  }

  // Rewarded ad dikhao - callback mein reward do
  void showRewardedAd({
    required VoidCallback onRewarded,
    VoidCallback? onFailed,
  }) {
    if (_isRewardedAdLoaded && _rewardedAd != null) {
      _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _isRewardedAdLoaded = false;
          loadRewardedAd();
        },
      );
      _rewardedAd!.show(
        onUserEarnedReward: (ad, reward) => onRewarded(),
      );
    } else {
      onFailed?.call();
    }
  }

  // ---- DISPOSE ----
  void dispose() {
    _bannerAd?.dispose();
    _interstitialAd?.dispose();
    _rewardedAd?.dispose();
  }
}

// ---- BANNER AD WIDGET ----
class BannerAdWidget extends StatefulWidget {
  final AdSize size;
  const BannerAdWidget({super.key, this.size = AdSize.banner});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  void _loadAd() {
    final config = FirebaseConfigService().config;
    if (!config.showBannerAds) return;

    _ad = BannerAd(
      adUnitId: config.bannerAdUnitId,
      size: widget.size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => setState(() => _loaded = true),
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          setState(() => _loaded = false);
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _ad == null) return const SizedBox.shrink();
    return Container(
      alignment: Alignment.center,
      width: _ad!.size.width.toDouble(),
      height: _ad!.size.height.toDouble(),
      child: AdWidget(ad: _ad!),
    );
  }
}

// ---- MEDIUM RECTANGLE AD (300x250) ----
class MediumRectangleAdWidget extends StatefulWidget {
  const MediumRectangleAdWidget({super.key});

  @override
  State<MediumRectangleAdWidget> createState() => _MediumRectangleAdWidgetState();
}

class _MediumRectangleAdWidgetState extends State<MediumRectangleAdWidget> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    final config = FirebaseConfigService().config;
    if (!config.showBannerAds) return;

    _ad = BannerAd(
      adUnitId: config.bannerAdUnitId,
      size: AdSize.mediumRectangle,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => setState(() => _loaded = true),
        onAdFailedToLoad: (ad, _) => ad.dispose(),
      ),
    )..load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _ad == null) return const SizedBox.shrink();
    return Container(
      alignment: Alignment.center,
      width: 300,
      height: 250,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: AdWidget(ad: _ad!),
    );
  }
}
