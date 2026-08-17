import 'package:flutter/material.dart';
import '../theme/aegis_theme.dart';

class NetworkCorrelationNode extends StatelessWidget {
  final String networkEventId;
  final List<Map<String, String>> ticketsAndUsers;

  const NetworkCorrelationNode({
    super.key,
    required this.networkEventId,
    required this.ticketsAndUsers,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AegisColors.surfaceCard, // #111827
        borderRadius: BorderRadius.circular(8), // rounded-lg
        border: Border.all(color: AegisColors.borderSubtle),
      ),
      child: Column(
        children: [
          // Top Event Node Soft Translucent Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AegisColors.accentIndigo.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AegisColors.accentIndigo.withValues(alpha: 0.25)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.hub_outlined, color: AegisColors.accentIndigo, size: 14),
                const SizedBox(width: 8),
                Text(
                  'NETWORK EVENT #$networkEventId',
                  style: const TextStyle(
                    color: AegisColors.accentIndigo,
                    fontFamily: 'JetBrains Mono',
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Connecting Stem Line
          Container(width: 1.5, height: 16, color: AegisColors.borderMedium),
          Container(height: 1.5, width: 200, color: AegisColors.borderMedium),

          const SizedBox(height: 12),

          // Branching Ticket & User Nodes
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ticketsAndUsers.map((item) {
              return Column(
                children: [
                  Container(width: 1.5, height: 10, color: AegisColors.borderMedium),
                  // Soft Translucent Blue Pill for Ticket
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AegisColors.accentPrimary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AegisColors.accentPrimary.withValues(alpha: 0.25)),
                    ),
                    child: Text(
                      item['ticket'] ?? 'TK-000',
                      style: const TextStyle(
                        color: AegisColors.accentPrimary,
                        fontFamily: 'JetBrains Mono',
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  Container(width: 1.5, height: 8, color: AegisColors.borderMedium),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AegisColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AegisColors.borderSubtle),
                    ),
                    child: Text(
                      item['user'] ?? 'Subscriber',
                      style: const TextStyle(
                        color: AegisColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
