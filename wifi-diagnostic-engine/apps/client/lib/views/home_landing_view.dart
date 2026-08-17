// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables
import 'package:flutter/material.dart';
import '../theme/aegis_theme.dart';
import '../components/status_orb.dart';
import '../components/aegis_buttons.dart';

class HomeLandingView extends StatelessWidget {
  final VoidCallback onSelectUserConsole;
  final VoidCallback onSelectNocConsole;
  final VoidCallback onSelectTrustCenter;

  const HomeLandingView({
    super.key,
    required this.onSelectUserConsole,
    required this.onSelectNocConsole,
    required this.onSelectTrustCenter,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Centered Hero Aegis Identity
                StatusOrb(color: AegisColors.accentPrimary, size: 20),
                const SizedBox(height: 20),
                const Text(
                  'AEGIS',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 48,
                    fontWeight: FontWeight.w600,
                    color: AegisColors.textPrimary,
                    letterSpacing: 2.0,
                    height: 1.0,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'ENTERPRISE NOC NETWORK INTELLIGENCE PLATFORM',
                  style: AegisTypography.eyebrow.copyWith(
                    fontSize: 11,
                    letterSpacing: 1.5,
                    color: AegisColors.accentPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 580),
                  child: const Text(
                    'Select an operational console to begin diagnostic monitoring, root cause isolation, or ISP incident correlation.',
                    textAlign: TextAlign.center,
                    style: AegisTypography.body,
                  ),
                ),
                const SizedBox(height: 40),

                // Console Entrance Cards (User Console & NOC Console)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // User Console Card
                    Expanded(
                      child: _buildEntranceCard(
                        tag: 'SUBSCRIBER PLATFORM',
                        title: 'User Console',
                        description: 'Real-time broadband telemetry, automated diagnostic runner, guided remediation, and support case history.',
                        icon: Icons.person_outline,
                        accentColor: AegisColors.accentPrimary,
                        buttonLabel: 'Enter User Console →',
                        onTap: onSelectUserConsole,
                      ),
                    ),
                    const SizedBox(width: 24),

                    // NOC Console Card
                    Expanded(
                      child: _buildEntranceCard(
                        tag: 'ISP OPERATIONAL CENTER',
                        title: 'NOC Console',
                        description: 'Multi-subscriber incident correlation, Aegis AI root cause analysis, node topology graphs, and ticket avoidance ROI.',
                        icon: Icons.admin_panel_settings_outlined,
                        accentColor: AegisColors.accentIndigo,
                        buttonLabel: 'Enter NOC Console →',
                        onTap: onSelectNocConsole,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Trust Center Link Footer
                InkWell(
                  onTap: onSelectTrustCenter,
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AegisColors.surfaceCard,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AegisColors.borderSubtle),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.shield_outlined, color: AegisColors.emerald, size: 15),
                        const SizedBox(width: 8),
                        Text(
                          'Aegis Trust Center & Demo Control Hub',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AegisColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_right, color: AegisColors.textMuted, size: 15),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEntranceCard({
    required String tag,
    required String title,
    required String description,
    required IconData icon,
    required Color accentColor,
    required String buttonLabel,
    required VoidCallback onTap,
  }) {
    return _HoverableEntranceCard(
      tag: tag,
      title: title,
      description: description,
      icon: icon,
      accentColor: accentColor,
      buttonLabel: buttonLabel,
      onTap: onTap,
    );
  }
}

class _HoverableEntranceCard extends StatefulWidget {
  final String tag;
  final String title;
  final String description;
  final IconData icon;
  final Color accentColor;
  final String buttonLabel;
  final VoidCallback onTap;

  const _HoverableEntranceCard({
    required this.tag,
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.buttonLabel,
    required this.onTap,
  });

  @override
  State<_HoverableEntranceCard> createState() => _HoverableEntranceCardState();
}

class _HoverableEntranceCardState extends State<_HoverableEntranceCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: const EdgeInsets.all(28),
          transform: Matrix4.translationValues(0, _isHovered ? -4 : 0, 0),
          decoration: BoxDecoration(
            color: _isHovered ? AegisColors.surfaceElevated : AegisColors.surfaceCard,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _isHovered ? widget.accentColor.withValues(alpha: 0.5) : AegisColors.borderSubtle,
              width: 1.5,
            ),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: widget.accentColor.withValues(alpha: 0.1),
                      blurRadius: 20,
                      spreadRadius: 2,
                    )
                  ]
                : [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: widget.accentColor.withValues(alpha: _isHovered ? 0.20 : 0.10),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                          color: widget.accentColor.withValues(alpha: _isHovered ? 0.40 : 0.25)),
                    ),
                    child: Icon(widget.icon, color: widget.accentColor, size: 20),
                  ),
                  const Spacer(),
                  // Soft Translucent Pill Tag
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: widget.accentColor.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: widget.accentColor.withValues(alpha: 0.20)),
                    ),
                    child: Text(
                      widget.tag,
                      style: TextStyle(
                        color: widget.accentColor,
                        fontFamily: 'JetBrains Mono',
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                widget.title,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AegisColors.textPrimary,
                  letterSpacing: -0.44,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.description,
                style: AegisTypography.body,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: AegisButton(
                  label: widget.buttonLabel,
                  variant: AegisButtonVariant.primary,
                  onPressed: widget.onTap,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
