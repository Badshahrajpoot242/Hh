// lib/screens/player_screen.dart
// ✅ VIDEO PLAYER SCREEN - Better Player, Channel Switching, Ads

import 'package:better_player/better_player.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../services/ad_service.dart';
import '../services/sports_service.dart';
import '../widgets/channel_selector.dart';

class PlayerScreen extends StatefulWidget {
  final LiveMatch match;
  const PlayerScreen({super.key, required this.match});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  BetterPlayerController? _betterPlayerController;
  int _selectedChannelIndex = 0;
  bool _isFullscreen = false;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadChannel(0);
  }

  void _loadChannel(int index) {
    if (widget.match.channels.isEmpty) return;

    final channel = widget.match.channels[index];

    // Previous controller dispose
    _betterPlayerController?.dispose();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _selectedChannelIndex = index;
    });

    BetterPlayerDataSource dataSource;

    // Stream type ke hisab se player configure karo
    switch (channel.type) {
      case 'm3u8':
        dataSource = BetterPlayerDataSource(
          BetterPlayerDataSourceType.network,
          channel.streamUrl,
          videoFormat: BetterPlayerVideoFormat.hls,
          liveStream: true,
          headers: {
            'User-Agent': 'Mozilla/5.0 (Android 13; Mobile; rv:109.0) Gecko/109.0 Firefox/109.0',
            'Referer': 'https://cricfree.sc',
          },
        );
        break;
      case 'mp4':
        dataSource = BetterPlayerDataSource(
          BetterPlayerDataSourceType.network,
          channel.streamUrl,
        );
        break;
      default:
        dataSource = BetterPlayerDataSource(
          BetterPlayerDataSourceType.network,
          channel.streamUrl,
          videoFormat: BetterPlayerVideoFormat.hls,
          liveStream: widget.match.isLive,
        );
    }

    _betterPlayerController = BetterPlayerController(
      BetterPlayerConfiguration(
        autoPlay: true,
        looping: false,
        aspectRatio: 16 / 9,
        fullScreenByDefault: false,
        allowedScreenSleep: false,
        fit: BoxFit.contain,
        controlsConfiguration: BetterPlayerControlsConfiguration(
          enableFullscreen: true,
          enableMute: true,
          enablePlayPause: true,
          enableSkips: false,
          enableAudioTracks: false,
          controlBarColor: Colors.black54,
          iconsColor: Colors.white,
          textColor: Colors.white,
          progressBarPlayedColor: const Color(0xFFe94560),
          progressBarBufferedColor: Colors.white38,
          liveTextColor: Colors.red,
          showLiveWidget: widget.match.isLive,
          loadingColor: const Color(0xFFe94560),
          playerTheme: BetterPlayerTheme.custom,
        ),
        eventListener: (event) {
          if (event.betterPlayerEventType == BetterPlayerEventType.initialized) {
            setState(() => _isLoading = false);
          } else if (event.betterPlayerEventType == BetterPlayerEventType.exception) {
            setState(() {
              _isLoading = false;
              _errorMessage = 'Stream not available. Try another channel.';
            });
          }
        },
      ),
      betterPlayerDataSource: dataSource,
    );

    setState(() {});
  }

  @override
  void dispose() {
    _betterPlayerController?.dispose();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0f0f1a),
      appBar: _isFullscreen
          ? null
          : AppBar(
              backgroundColor: const Color(0xFF0f0f1a),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () {
                  context.read<AdService>().showInterstitial();
                  Navigator.pop(context);
                },
              ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.match.title,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (widget.match.subtitle.isNotEmpty)
                    Text(
                      widget.match.subtitle,
                      style: const TextStyle(fontSize: 11, color: Colors.white54),
                    ),
                ],
              ),
            ),
      body: Column(
        children: [
          // ---- VIDEO PLAYER ----
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              color: Colors.black,
              child: Stack(
                children: [
                  if (_betterPlayerController != null)
                    BetterPlayer(controller: _betterPlayerController!),
                  if (_isLoading)
                    const Center(
                      child: CircularProgressIndicator(color: Color(0xFFe94560)),
                    ),
                  if (_errorMessage != null)
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red, size: 48),
                          const SizedBox(height: 8),
                          Text(
                            _errorMessage!,
                            style: const TextStyle(color: Colors.white70),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          TextButton.icon(
                            onPressed: () => _loadChannel(_selectedChannelIndex),
                            icon: const Icon(Icons.refresh, color: Color(0xFFe94560)),
                            label: const Text('Retry', style: TextStyle(color: Color(0xFFe94560))),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ---- SCORE / MATCH INFO ----
                  _buildMatchInfo(),

                  // ---- BANNER AD after player ----
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: BannerAdWidget(size: AdSize.banner),
                  ),

                  // ---- CHANNEL SELECTOR ----
                  if (widget.match.channels.isNotEmpty)
                    ChannelSelector(
                      channels: widget.match.channels,
                      selectedIndex: _selectedChannelIndex,
                      onChannelSelected: _loadChannel,
                    ),

                  // ---- MEDIUM RECTANGLE AD ----
                  const MediumRectangleAdWidget(),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchInfo() {
    final match = widget.match;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF16213e), Color(0xFF0f0f1a)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          // Teams
          Row(
            children: [
              Expanded(
                child: _buildTeam(match.team1Name, match.team1Logo, CrossAxisAlignment.start),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: match.isLive ? Colors.red : Colors.grey[800],
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  match.isLive ? '● LIVE' : 'UPCOMING',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Expanded(
                child: _buildTeam(match.team2Name, match.team2Logo, CrossAxisAlignment.end),
              ),
            ],
          ),

          // Score
          if (match.scoreText.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF1a1a3e),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                match.scoreText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTeam(String name, String logoUrl, CrossAxisAlignment align) {
    return Column(
      crossAxisAlignment: align,
      children: [
        if (logoUrl.isNotEmpty)
          CachedNetworkImage(imageUrl: logoUrl, width: 48, height: 48)
        else
          const Icon(Icons.sports_cricket, color: Colors.white54, size: 40),
        const SizedBox(height: 4),
        Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

// ignore_for_file: undefined_identifier
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
