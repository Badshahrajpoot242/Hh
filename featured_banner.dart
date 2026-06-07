// lib/widgets/category_chip.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class CategoryChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final String? iconUrl;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const CategoryChip({
    super.key,
    required this.label,
    this.icon,
    this.iconUrl,
    required this.isSelected,
    this.color = const Color(0xFFe94560),
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(colors: [color, color.withBlue(200)])
              : null,
          color: isSelected ? null : const Color(0xFF16213e),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.white12,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (iconUrl != null && iconUrl!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: CachedNetworkImage(imageUrl: iconUrl!, width: 14, height: 14),
              )
            else if (icon != null)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Icon(icon, size: 14, color: Colors.white),
              ),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white60,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---- FEATURED BANNER ----
// lib/widgets/featured_banner.dart
class FeaturedBanner extends StatelessWidget {
  final String imageUrl;
  final String link;

  const FeaturedBanner({super.key, required this.imageUrl, required this.link});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // url_launcher se link open karo
      },
      child: Container(
        margin: const EdgeInsets.all(12),
        height: 140,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            colors: [Color(0xFFe94560), Color(0xFF533483)],
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => const Center(
                  child: Icon(Icons.sports_cricket, color: Colors.white, size: 60),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.transparent, Colors.black.withOpacity(0.5)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
