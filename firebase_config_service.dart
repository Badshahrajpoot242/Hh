// lib/services/firebase_config_service.dart
// ✅ YE SERVICE FIREBASE SE SARI APP SETTINGS LOAD KARTI HAI
// Firebase Console se kuch bhi change karo - app real-time update hogi!

import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

class AppConfig {
  // App Basic Info
  final String appName;
  final String logoUrl;
  final String tagline;
  final String primaryColor;
  final String accentColor;

  // Home Screen
  final String homeTitle;
  final String homeSubtitle;
  final String featuredBannerUrl;
  final String featuredBannerLink;
  final bool showFeaturedBanner;

  // Ads Config
  final String bannerAdUnitId;
  final String interstitialAdUnitId;
  final String rewardedAdUnitId;
  final bool showBannerAds;
  final bool showInterstitialAds;
  final bool showRewardedAds;
  final int interstitialAdInterval; // har X video ke baad ad dikhao

  // Footer / Social Links
  final String telegramLink;
  final String whatsappLink;
  final String youtubeLink;
  final String websiteLink;

  // Maintenance Mode
  final bool maintenanceMode;
  final String maintenanceMessage;

  // Update Dialog
  final bool forceUpdate;
  final String updateUrl;
  final String updateMessage;
  final String currentVersion;

  AppConfig({
    this.appName = 'Sports Live',
    this.logoUrl = '',
    this.tagline = 'Live Cricket & All Sports',
    this.primaryColor = '#1a1a2e',
    this.accentColor = '#e94560',
    this.homeTitle = 'LIVE SPORTS',
    this.homeSubtitle = 'Watch Cricket, Football & More',
    this.featuredBannerUrl = '',
    this.featuredBannerLink = '',
    this.showFeaturedBanner = true,
    this.bannerAdUnitId = 'ca-app-pub-3940256099942544/6300978111', // Test ID
    this.interstitialAdUnitId = 'ca-app-pub-3940256099942544/1033173712',
    this.rewardedAdUnitId = 'ca-app-pub-3940256099942544/5224354917',
    this.showBannerAds = true,
    this.showInterstitialAds = true,
    this.showRewardedAds = false,
    this.interstitialAdInterval = 3,
    this.telegramLink = '',
    this.whatsappLink = '',
    this.youtubeLink = '',
    this.websiteLink = '',
    this.maintenanceMode = false,
    this.maintenanceMessage = 'App is under maintenance. Please try again later.',
    this.forceUpdate = false,
    this.updateUrl = '',
    this.updateMessage = 'New version available! Please update.',
    this.currentVersion = '1.0.0',
  });

  factory AppConfig.fromMap(Map<String, dynamic> map) {
    return AppConfig(
      appName: map['app_name'] ?? 'Sports Live',
      logoUrl: map['logo_url'] ?? '',
      tagline: map['tagline'] ?? 'Live Cricket & All Sports',
      primaryColor: map['primary_color'] ?? '#1a1a2e',
      accentColor: map['accent_color'] ?? '#e94560',
      homeTitle: map['home_title'] ?? 'LIVE SPORTS',
      homeSubtitle: map['home_subtitle'] ?? 'Watch Cricket, Football & More',
      featuredBannerUrl: map['featured_banner_url'] ?? '',
      featuredBannerLink: map['featured_banner_link'] ?? '',
      showFeaturedBanner: map['show_featured_banner'] ?? true,
      bannerAdUnitId: map['banner_ad_unit_id'] ?? 'ca-app-pub-3940256099942544/6300978111',
      interstitialAdUnitId: map['interstitial_ad_unit_id'] ?? 'ca-app-pub-3940256099942544/1033173712',
      rewardedAdUnitId: map['rewarded_ad_unit_id'] ?? 'ca-app-pub-3940256099942544/5224354917',
      showBannerAds: map['show_banner_ads'] ?? true,
      showInterstitialAds: map['show_interstitial_ads'] ?? true,
      showRewardedAds: map['show_rewarded_ads'] ?? false,
      interstitialAdInterval: map['interstitial_ad_interval'] ?? 3,
      telegramLink: map['telegram_link'] ?? '',
      whatsappLink: map['whatsapp_link'] ?? '',
      youtubeLink: map['youtube_link'] ?? '',
      websiteLink: map['website_link'] ?? '',
      maintenanceMode: map['maintenance_mode'] ?? false,
      maintenanceMessage: map['maintenance_message'] ?? 'Under maintenance.',
      forceUpdate: map['force_update'] ?? false,
      updateUrl: map['update_url'] ?? '',
      updateMessage: map['update_message'] ?? 'Please update.',
      currentVersion: map['current_version'] ?? '1.0.0',
    );
  }
}

class FirebaseConfigService extends ChangeNotifier {
  static final FirebaseConfigService _instance = FirebaseConfigService._internal();
  factory FirebaseConfigService() => _instance;
  FirebaseConfigService._internal();

  AppConfig _config = AppConfig();
  AppConfig get config => _config;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  Future<void> initialize() async {
    await _loadFromDatabase();
    _listenForChanges(); // Real-time listener
  }

  // Firebase Realtime Database se load karo
  Future<void> _loadFromDatabase() async {
    try {
      final snapshot = await _db.child('app_config').get();
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        _config = AppConfig.fromMap(data);
      }
    } catch (e) {
      debugPrint('Config load error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Real-time changes sunna
  void _listenForChanges() {
    _db.child('app_config').onValue.listen((event) {
      if (event.snapshot.exists) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        _config = AppConfig.fromMap(data);
        notifyListeners();
      }
    });
  }
}
