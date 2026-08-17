import 'package:flutter/material.dart';
import '../theme/aegis_theme.dart';

class MetricItem {
  final String label;
  final String value;
  final String unit;
  final Color? color;

  MetricItem({
    required this.label,
    required this.value,
    required this.unit,
    this.color,
  });
}

class MetricStrip extends StatelessWidget {
  final List<MetricItem> items;

  const MetricStrip({
    super.key,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AegisColors.surfaceCard, // #111827
        borderRadius: BorderRadius.circular(8), // rounded-lg
        border: Border.all(color: AegisColors.borderSubtle), // 1px solid rgba(255, 255, 255, 0.08)
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: items.asMap().entries.map((entry) {
          final idx = entry.key;
          final item = entry.value;
          final isLast = idx == items.length - 1;

          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.label.toUpperCase(),
                        style: const TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AegisColors.textMuted,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            item.value,
                            style: TextStyle(
                              fontFamily: 'JetBrains Mono', // Monospace font strictly applied to telemetry
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              color: item.color ?? AegisColors.textPrimary,
                              letterSpacing: -0.5,
                            ),
                          ),
                          if (item.unit.isNotEmpty) ...[
                            const SizedBox(width: 4),
                            Text(
                              item.unit,
                              style: const TextStyle(
                                fontFamily: 'JetBrains Mono',
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AegisColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  Container(
                    height: 32,
                    width: 1,
                    color: AegisColors.borderSubtle,
                    margin: const EdgeInsets.symmetric(horizontal: 14),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

