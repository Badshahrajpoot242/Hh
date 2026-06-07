// lib/screens/home_screen.dart
// ✅ HOME SCREEN - Categories, Live Matches, Featured Banner, Ads

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../services/firebase_config_service.dart';
import '../services/sports_service.dart';
import '../services/ad_service.dart';
import '../widgets/match_card.dart';
import '../widgets/category_chip.dart';
import '../widgets/featured_banner.dart';
import 'player_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<FirebaseConfigService, SportsService>(
      builder: (context, configService, sportsService, _) {
        final config = configService.config;

        return Scaffold(
          backgroundColor: const Color(0xFF0f0f1a),
          appBar: _buildAppBar(config),
          drawer: _buildDrawer(config),
          body: sportsService.isLoading
              ? _buildShimmerLoading()
              : _buildContent(config, sportsService),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Bottom Banner Ad
              const BannerAdWidget(),
            ],
          ),
        );
      },
    );
  }

  AppBar _buildAppBar(AppConfig config) {
    return AppBar(
      backgroundColor: const Color(0xFF0f0f1a),
      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (config.logoUrl.isNotEmpty) ...[
            ClipOval(
              child: CachedNetworkImage(
                imageUrl: config.logoUrl,
                width: 32,
                height: 32,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Text(
            config.appName.toUpperCase(),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
              color: Colors.white,
            ),
          ),
        ],
      ),
      actions: [
        // Live indicator
        Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PulsingDot(),
              SizedBox(width: 4),
              Text('LIVE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContent(AppConfig config, SportsService sportsService) {
    return RefreshIndicator(
      onRefresh: () async {
        await sportsService.initialize();
      },
      color: const Color(0xFFe94560),
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // Featured Banner
          if (config.showFeaturedBanner && config.featuredBannerUrl.isNotEmpty)
            SliverToBoxAdapter(
              child: FeaturedBanner(
                imageUrl: config.featuredBannerUrl,
                link: config.featuredBannerLink,
              ),
            ),

          // Categories
          SliverToBoxAdapter(
            child: _buildCategories(sportsService),
          ),

          // Section Title
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 20,
                    decoration: BoxDecoration(
                      color: const Color(0xFFe94560),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'LIVE & UPCOMING',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Match List with Ads in between
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final matches = sportsService.filteredMatches;

                // Har 4 match ke baad ad
                if (index > 0 && index % 4 == 0) {
                  return Column(
                    children: [
                      const MediumRectangleAdWidget(), // 300x250 ad
                      if (index < matches.length)
                        MatchCard(
                          match: matches[index],
                          onTap: () => _openMatch(matches[index]),
                        ),
                    ],
                  );
                }

                if (index >= matches.length) return null;
                return MatchCard(
                  match: matches[index],
                  onTap: () => _openMatch(matches[index]),
                );
              },
              childCount: sportsService.filteredMatches.length + 
                          (sportsService.filteredMatches.length ~/ 4),
            ),
          ),

          // Bottom padding
          const SliverToBoxAdapter(
            child: SizedBox(height: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories(SportsService sportsService) {
    return SizedBox(
      height: 50,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          CategoryChip(
            label: 'All',
            icon: Icons.grid_view,
            isSelected: sportsService.selectedCategoryId == 'all',
            onTap: () => sportsService.selectCategory('all'),
          ),
          ...sportsService.categories.map((cat) => CategoryChip(
            label: cat.name,
            iconUrl: cat.iconUrl,
            isSelected: sportsService.selectedCategoryId == cat.id,
            color: Color(int.parse(cat.color.replaceAll('#', 'FF'), radix: 16)),
            onTap: () => sportsService.selectCategory(cat.id),
          )),
        ],
      ),
    );
  }

  void _openMatch(dynamic match) {
    // Interstitial ad dikhao
    final adService = context.read<AdService>();
    adService.showInterstitialIfReady();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlayerScreen(match: match),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF16213e),
      highlightColor: const Color(0xFF1a2a4a),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 6,
        itemBuilder: (_, __) => Container(
          height: 120,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF16213e),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Drawer _buildDrawer(AppConfig config) {
    return Drawer(
      backgroundColor: const Color(0xFF0f0f1a),
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFe94560), Color(0xFF533483)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (config.logoUrl.isNotEmpty)
                  ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: config.logoUrl,
                      width: 60,
                      height: 60,
                    ),
                  )
                else
                  const Icon(Icons.sports_cricket, size: 60, color: Colors.white),
                const SizedBox(height: 8),
                Text(
                  config.appName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  config.tagline,
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
          _drawerItem(Icons.home, 'Home', () => Navigator.pop(context)),
          if (config.telegramLink.isNotEmpty)
            _drawerItem(Icons.telegram, 'Telegram', () => _launchUrl(config.telegramLink)),
          if (config.whatsappLink.isNotEmpty)
            _drawerItem(Icons.chat, 'WhatsApp', () => _launchUrl(config.whatsappLink)),
          if (config.youtubeLink.isNotEmpty)
            _drawerItem(Icons.play_circle, 'YouTube', () => _launchUrl(config.youtubeLink)),
          if (config.websiteLink.isNotEmpty)
            _drawerItem(Icons.language, 'Website', () => _launchUrl(config.websiteLink)),
          const Divider(color: Colors.white12),
          _drawerItem(Icons.settings, 'Settings', () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
          }),
          const Spacer(),
          // Ad in drawer
          const Padding(
            padding: EdgeInsets.all(8),
            child: BannerAdWidget(),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFe94560)),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      onTap: onTap,
    );
  }

  void _launchUrl(String url) async {
    // url_launcher se open karo
  }
}

// Pulsing dot animation
class _PulsingDot extends StatefulWidget {
  const _PulsingDot();

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.4, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: const CircleAvatar(radius: 4, backgroundColor: Colors.white),
    );
  }
}
