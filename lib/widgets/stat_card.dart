import 'package:flutter/material.dart';
import '../theme.dart';
import 'glass_card.dart';

class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final Color accentColor;
  final String sub;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.valueColor,
    required this.accentColor,
    this.sub = '',
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      borderColor: accentColor.withOpacity(0.15),
      child: Stack(
        children: [
          Positioned(
            top: -10, right: -10,
            child: Container(
              width: 60, height: 60,
              decoration: BoxDecoration(color: accentColor.withOpacity(0.08), shape: BoxShape.circle),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: kTextSec, fontSize: 12)),
              const SizedBox(height: 4),
              Text(value, style: TextStyle(color: valueColor, fontSize: 18, fontWeight: FontWeight.bold)),
              if (sub.isNotEmpty) Text(sub, style: const TextStyle(color: kTextMuted, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}

class BigStatCard extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final Color accentColor;

  const BigStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.accentColor,
    this.sub = '',
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      borderColor: accentColor.withOpacity(0.2),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: kTextSec, fontSize: 13)),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
          if (sub.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(sub, style: const TextStyle(color: kTextMuted, fontSize: 12)),
          ],
        ],
      ),
    );
  }
}
