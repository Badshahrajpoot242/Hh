// lib/services/sports_service.dart
// ✅ FIREBASE SE SARE CHANNELS, MATCHES, CATEGORIES LOAD HOTE HAIN

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

// ---- MODELS ----

class SportCategory {
  final String id;
  final String name;
  final String iconUrl;
  final String color;
  final bool isActive;
  final int order;

  SportCategory({
    required this.id,
    required this.name,
    required this.iconUrl,
    required this.color,
    this.isActive = true,
    this.order = 0,
  });

  factory SportCategory.fromMap(String id, Map<dynamic, dynamic> map) {
    return SportCategory(
      id: id,
      name: map['name'] ?? '',
      iconUrl: map['icon_url'] ?? '',
      color: map['color'] ?? '#e94560',
      isActive: map['is_active'] ?? true,
      order: map['order'] ?? 0,
    );
  }
}

class LiveMatch {
  final String id;
  final String title;
  final String subtitle;       // e.g. "Day 2 | Session 1"
  final String team1Name;
  final String team1Logo;
  final String team2Name;
  final String team2Logo;
  final String scoreText;      // "IND 287/4 vs PAK 220/10"
  final String thumbnailUrl;
  final String categoryId;
  final String categoryName;
  final bool isLive;
  final bool isFeatured;
  final bool isHD;
  final int viewCount;
  final List<StreamChannel> channels;

  LiveMatch({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.team1Name,
    required this.team1Logo,
    required this.team2Name,
    required this.team2Logo,
    required this.scoreText,
    required this.thumbnailUrl,
    required this.categoryId,
    required this.categoryName,
    required this.isLive,
    required this.isFeatured,
    required this.isHD,
    required this.viewCount,
    required this.channels,
  });

  factory LiveMatch.fromMap(String id, Map<dynamic, dynamic> map) {
    List<StreamChannel> channels = [];
    if (map['channels'] != null) {
      final chMap = Map<dynamic, dynamic>.from(map['channels'] as Map);
      chMap.forEach((key, value) {
        channels.add(StreamChannel.fromMap(key.toString(), Map<dynamic, dynamic>.from(value as Map)));
      });
    }
    channels.sort((a, b) => a.order.compareTo(b.order));

    return LiveMatch(
      id: id,
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      team1Name: map['team1_name'] ?? '',
      team1Logo: map['team1_logo'] ?? '',
      team2Name: map['team2_name'] ?? '',
      team2Logo: map['team2_logo'] ?? '',
      scoreText: map['score_text'] ?? '',
      thumbnailUrl: map['thumbnail_url'] ?? '',
      categoryId: map['category_id'] ?? '',
      categoryName: map['category_name'] ?? '',
      isLive: map['is_live'] ?? false,
      isFeatured: map['is_featured'] ?? false,
      isHD: map['is_hd'] ?? false,
      viewCount: map['view_count'] ?? 0,
      channels: channels,
    );
  }
}

class StreamChannel {
  final String id;
  final String name;      // "Channel 1 HD", "Channel 2"
  final String streamUrl; // M3U8 / MP4 / YouTube link
  final String type;      // 'm3u8', 'mp4', 'youtube', 'webview'
  final bool isWorking;
  final int order;
  final String quality;   // "HD", "SD", "FHD"

  StreamChannel({
    required this.id,
    required this.name,
    required this.streamUrl,
    required this.type,
    required this.isWorking,
    required this.order,
    required this.quality,
  });

  factory StreamChannel.fromMap(String id, Map<dynamic, dynamic> map) {
    return StreamChannel(
      id: id,
      name: map['name'] ?? 'Channel 1',
      streamUrl: map['stream_url'] ?? '',
      type: map['type'] ?? 'm3u8',
      isWorking: map['is_working'] ?? true,
      order: map['order'] ?? 0,
      quality: map['quality'] ?? 'HD',
    );
  }
}

// ---- SERVICE ----

class SportsService extends ChangeNotifier {
  static final SportsService _instance = SportsService._internal();
  factory SportsService() => _instance;
  SportsService._internal();

  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  List<SportCategory> _categories = [];
  List<LiveMatch> _matches = [];
  bool _isLoading = true;
  String _selectedCategoryId = 'all';

  List<SportCategory> get categories => _categories;
  List<LiveMatch> get matches => _matches;
  bool get isLoading => _isLoading;
  String get selectedCategoryId => _selectedCategoryId;

  List<LiveMatch> get filteredMatches {
    if (_selectedCategoryId == 'all') return _matches;
    return _matches.where((m) => m.categoryId == _selectedCategoryId).toList();
  }

  List<LiveMatch> get liveMatches => _matches.where((m) => m.isLive).toList();
  List<LiveMatch> get featuredMatches => _matches.where((m) => m.isFeatured).toList();

  Future<void> initialize() async {
    await Future.wait([_loadCategories(), _loadMatches()]);
    _listenForUpdates();
  }

  Future<void> _loadCategories() async {
    try {
      final snapshot = await _db.child('categories').get();
      if (snapshot.exists) {
        final data = Map<dynamic, dynamic>.from(snapshot.value as Map);
        _categories = data.entries
            .map((e) => SportCategory.fromMap(e.key.toString(), Map<dynamic, dynamic>.from(e.value as Map)))
            .where((c) => c.isActive)
            .toList();
        _categories.sort((a, b) => a.order.compareTo(b.order));
      }
    } catch (e) {
      debugPrint('Categories error: $e');
    }
  }

  Future<void> _loadMatches() async {
    try {
      final snapshot = await _db.child('matches').get();
      if (snapshot.exists) {
        final data = Map<dynamic, dynamic>.from(snapshot.value as Map);
        _matches = data.entries
            .map((e) => LiveMatch.fromMap(e.key.toString(), Map<dynamic, dynamic>.from(e.value as Map)))
            .toList();
      }
    } catch (e) {
      debugPrint('Matches error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _listenForUpdates() {
    // Real-time match updates
    _db.child('matches').onValue.listen((event) {
      if (event.snapshot.exists) {
        final data = Map<dynamic, dynamic>.from(event.snapshot.value as Map);
        _matches = data.entries
            .map((e) => LiveMatch.fromMap(e.key.toString(), Map<dynamic, dynamic>.from(e.value as Map)))
            .toList();
        notifyListeners();
      }
    });

    // Real-time category updates
    _db.child('categories').onValue.listen((event) {
      if (event.snapshot.exists) {
        final data = Map<dynamic, dynamic>.from(event.snapshot.value as Map);
        _categories = data.entries
            .map((e) => SportCategory.fromMap(e.key.toString(), Map<dynamic, dynamic>.from(e.value as Map)))
            .where((c) => c.isActive)
            .toList();
        _categories.sort((a, b) => a.order.compareTo(b.order));
        notifyListeners();
      }
    });
  }

  void selectCategory(String categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }
}
