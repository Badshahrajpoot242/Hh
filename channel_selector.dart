// lib/widgets/channel_selector.dart
import 'package:flutter/material.dart';
import '../services/sports_service.dart';

class ChannelSelector extends StatelessWidget {
  final List<StreamChannel> channels;
  final int selectedIndex;
  final Function(int) onChannelSelected;

  const ChannelSelector({
    super.key,
    required this.channels,
    required this.selectedIndex,
    required this.onChannelSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'CHANNELS',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(channels.length, (index) {
              final ch = channels[index];
              final isSelected = selectedIndex == index;
              return GestureDetector(
                onTap: () => onChannelSelected(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? const LinearGradient(
                            colors: [Color(0xFFe94560), Color(0xFF533483)],
                          )
                        : null,
                    color: isSelected ? null : const Color(0xFF16213e),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected ? Colors.transparent : Colors.white12,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        ch.isWorking ? Icons.circle : Icons.circle_outlined,
                        size: 8,
                        color: ch.isWorking ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        ch.name,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.white70,
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      if (ch.quality.isNotEmpty) ...[
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(
                            color: Colors.amber.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Text(
                            ch.quality,
                            style: const TextStyle(
                              fontSize: 9,
                              color: Colors.amber,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
