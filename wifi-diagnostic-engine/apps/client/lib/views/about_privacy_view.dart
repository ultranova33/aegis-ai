// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/aegis_theme.dart';
import '../components/aegis_buttons.dart';
import '../providers/telemetry_provider.dart';

class AboutPrivacyView extends ConsumerWidget {
  final VoidCallback? onNavigateToDashboard;

  const AboutPrivacyView({
    super.key,
    this.onNavigateToDashboard,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final telemetryNotifier = ref.read(telemetryProvider.notifier);

    return Scaffold(
      backgroundColor: AegisColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AEGIS TRUST CENTER & DEMO CONTROL',
                          style: AegisTypography.eyebrow,
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Architecture details, privacy guarantees, and fault simulation controls.',
                          style: AegisTypography.body,
                        ),
                      ],
                    ),
                    // Soft Translucent Green Pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AegisColors.statusSuccessBg,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AegisColors.statusSuccessBorder),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.shield_outlined, color: AegisColors.statusSuccessText, size: 14),
                          SizedBox(width: 6),
                          Text(
                            'ZERO PII TELEMETRY GUARANTEE',
                            style: TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AegisColors.statusSuccessText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Interactive Demo Control Panel (Simulation Injector)
                Container(
                  padding: const EdgeInsets.all(24),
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
                              color: AegisColors.accentIndigo.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(Icons.bolt, color: AegisColors.accentIndigo, size: 18),
                          ),
                          const SizedBox(width: 12),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'FAULTS SIMULATION HUB',
                                style: AegisTypography.eyebrow,
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Inject real-time telemetry anomalies to test Aegis root cause diagnosis.',
                                style: AegisTypography.body,
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          AegisButton(
                            label: 'Simulate Normal State',
                            icon: Icons.check_circle_outline,
                            variant: AegisButtonVariant.primary,
                            onPressed: () {
                              telemetryNotifier.simulateHealthyConnection();
                              _notifyAndNavigate(context, 'Healthy Baseline (Green, RSSI -52 dBm)');
                            },
                          ),
                          AegisButton(
                            label: 'Inject Packet Loss (12%)',
                            icon: Icons.warning_amber_outlined,
                            variant: AegisButtonVariant.secondary,
                            onPressed: () {
                              telemetryNotifier.simulateFunctionalConnection();
                              _notifyAndNavigate(context, 'Packet Loss & Signal Attenuation (Orange, RSSI -70 dBm)');
                            },
                          ),
                          AegisButton(
                            label: 'Inject Latency Spike (180ms)',
                            icon: Icons.speed,
                            variant: AegisButtonVariant.secondary,
                            onPressed: () {
                              telemetryNotifier.simulateCriticalConnection();
                              _notifyAndNavigate(context, 'Severe Latency Spike (Red, RSSI -82 dBm)');
                            },
                          ),
                          AegisButton(
                            label: 'Inject Critical Fault',
                            icon: Icons.error_outline,
                            variant: AegisButtonVariant.danger,
                            onPressed: () {
                              telemetryNotifier.simulateCriticalConnection();
                              _notifyAndNavigate(context, 'Critical Network Fault & Incident Ticket (#TK-NEW)');
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Architecture Grid Cards (3 Columns)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildInfoCard(
                        title: 'DETERMINISTIC DIAGNOSTICS',
                        icon: Icons.auto_awesome,
                        accentColor: AegisColors.accentPrimary,
                        items: const [
                          'Probes ICMP latency & jitter via sliding window',
                          'Isolates Wi-Fi signal attenuation vs. WAN gateway loss',
                          'Eliminates trial-and-error subscriber troubleshooting',
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _buildInfoCard(
                        title: 'PRIVACY & SECURITY FIRST',
                        icon: Icons.lock_outline,
                        accentColor: AegisColors.statusSuccessText,
                        items: const [
                          'No payload inspection or browsing history logging',
                          'Local telemetry aggregation before ISP dispatch',
                          'AES-256 encrypted WebSocket diagnostic transport',
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _buildInfoCard(
                        title: 'ZERO-TOUCH REMEDIATION',
                        icon: Icons.build_circle_outlined,
                        accentColor: AegisColors.accentIndigo,
                        items: const [
                          'Automated Wi-Fi channel optimization guidance',
                          'Direct ServiceNow & Jira CRM ticket escalation',
                          'Estimated ₹450 support cost saved per ticket avoided',
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // System Information Details Card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AegisColors.surfaceCard,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AegisColors.borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PLATFORM ENGINE METADATA',
                        style: AegisTypography.eyebrow,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildMetadataItem('Aegis Client Version', 'v2.4.0-enterprise'),
                          _buildMetadataItem('Diagnostic Engine', 'Dart 3.7 Native / Riverpod 2.6'),
                          _buildMetadataItem('Telemetry Protocol', 'ICMP Socket / HTTP Probes'),
                          _buildMetadataItem('Build Environment', 'Enterprise NOC Slate'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required Color accentColor,
    required List<String> items,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AegisColors.surfaceCard,
        borderRadius: BorderRadius.circular(8),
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
                  color: accentColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: accentColor, size: 16),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: AegisTypography.eyebrow.copyWith(fontSize: 10),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: TextStyle(color: AegisColors.textMuted, fontSize: 13)),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(color: AegisColors.textSecondary, fontSize: 12, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AegisColors.textMuted,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono', // Monospace strictly applied
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AegisColors.textPrimary,
          ),
        ),
      ],
    );
  }

  void _notifyAndNavigate(BuildContext context, String description) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AegisColors.surfaceElevated,
        content: Row(
          children: [
            const Icon(Icons.bolt, color: AegisColors.accentPrimary, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'SIMULATION INJECTED: $description',
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 11,
                  color: AegisColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 3),
      ),
    );
    if (onNavigateToDashboard != null) {
      onNavigateToDashboard!();
    }
  }
}
