// lib/widgets/match_card.dart
// ✅ HOME SCREEN MATCH CARD

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../services/sports_service.dart';

class MatchCard extends StatelessWidget {
  final LiveMatch match;
  final VoidCallback onTap;

  const MatchCard({super.key, required this.match, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF16213e), Color(0xFF1a1a3e)],
          ),
          borderRadius: BorderRadius.circular(14),
          border: match.isFeatured
              ? Border.all(color: const Color(0xFFe94560), width: 1.5)
              : Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Row(
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                bottomLeft: Radius.circular(14),
              ),
              child: Stack(
                children: [
                  match.thumbnailUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: match.thumbnailUrl,
                          width: 110,
                          height: 80,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => _defaultThumbnail(),
                        )
                      : _defaultThumbnail(),

                  // Live badge
                  if (match.isLive)
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'LIVE',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                  // HD badge
                  if (match.isHD)
                    Positioned(
                      bottom: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(3),
                          border: Border.all(color: Colors.amber, width: 0.5),
                        ),
                        child: const Text(
                          'HD',
                          style: TextStyle(
                            fontSize: 9,
                            color: Colors.amber,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Match Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Sport category
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFe94560).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        match.categoryName.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 9,
                          color: Color(0xFFe94560),
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),

                    // Match title
                    Text(
                      match.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    if (match.subtitle.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        match.subtitle,
                        style: const TextStyle(color: Colors.white54, fontSize: 11),
                      ),
                    ],

                    if (match.scoreText.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        match.scoreText,
                        style: const TextStyle(
                          color: Colors.greenAccent,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Arrow
            const Padding(
              padding: EdgeInsets.only(right: 10),
              child: Icon(
                Icons.play_circle_fill,
                color: Color(0xFFe94560),
                size: 32,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _defaultThumbnail() {
    return Container(
      width: 110,
      height: 80,
      color: const Color(0xFF1a1a4e),
      child: const Center(
        child: Icon(Icons.sports_cricket, color: Colors.white30, size: 30),
      ),
    );
  }
}
