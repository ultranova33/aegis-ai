import 'package:flutter/material.dart';
import '../theme/aegis_theme.dart';

class IncidentTimelineStep {
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  IncidentTimelineStep({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });
}

class IncidentTimeline extends StatelessWidget {
  final String title;
  final List<IncidentTimelineStep> steps;
  final Widget? bottomComparison;

  const IncidentTimeline({
    super.key,
    required this.title,
    required this.steps,
    this.bottomComparison,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AegisColors.surfaceCard, // #111827
        borderRadius: BorderRadius.circular(8), // rounded-lg 8px
        border: Border.all(color: AegisColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AegisColors.cyanGlow,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.alt_route, color: AegisColors.accentPrimary, size: 16),
              ),
              const SizedBox(width: 10),
              Text(
                title.toUpperCase(),
                style: AegisTypography.eyebrow,
              ),
            ],
          ),
          const SizedBox(height: 18),
          ...steps.asMap().entries.map((entry) {
            final idx = entry.key;
            final step = entry.value;
            final isLast = idx == steps.length - 1;

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: step.color.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                        border: Border.all(color: step.color.withValues(alpha: 0.4), width: 1.0),
                      ),
                      child: Icon(step.icon, color: step.color, size: 14),
                    ),
                    if (!isLast)
                      Container(
                        width: 1.5,
                        height: 32,
                        color: AegisColors.borderSubtle,
                      ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AegisColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          step.description,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AegisColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
          if (bottomComparison != null) ...[
            const Divider(color: AegisColors.borderSubtle, height: 24),
            bottomComparison!,
          ],
        ],
      ),
    );
  }
}
