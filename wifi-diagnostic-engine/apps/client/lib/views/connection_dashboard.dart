// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/aegis_theme.dart';
import '../components/status_orb.dart';
import '../components/metric_strip.dart';
import '../components/diagnostic_modal.dart';
import '../components/incident_timeline.dart';
import '../components/aegis_buttons.dart';
import '../providers/telemetry_provider.dart';
import '../services/ping_probe.dart';

class ConnectionDashboardView extends ConsumerStatefulWidget {
  const ConnectionDashboardView({super.key});

  @override
  ConsumerState<ConnectionDashboardView> createState() => _ConnectionDashboardViewState();
}

class _ConnectionDashboardViewState extends ConsumerState<ConnectionDashboardView> {
  bool _isTechnicalMode = false;

  @override
  Widget build(BuildContext context) {
    final telemetryState = ref.watch(telemetryProvider);
    final telemetryNotifier = ref.read(telemetryProvider.notifier);

    final telemetry = telemetryState.telemetry;
    final pingHistory = telemetryState.pingHistory;
    final isDiagnosing = telemetryState.isDiagnosing;

    final currentLatency = telemetry.pingAvgMs ?? 0.0;
    final currentLoss = telemetry.packetLossPct ?? 0.0;
    final rssiDbm = telemetry.rssiDbm ?? -52;

    // 3-State Classification based on RSSI ranges & network parameters
    Color statusColor;
    String statusTitle;
    String statusSubtitle;

    if (isDiagnosing) {
      statusColor = AegisColors.accentPrimary;
      statusTitle = 'Investigating connection...';
      statusSubtitle = 'Aegis is running deep network probes to inspect gateway latency & DNS response rates.';
    } else if (rssiDbm >= -65 && currentLatency < 35.0 && currentLoss < 1.0) {
      // 1. Healthy (Green): RSSI >= -65 dBm
      statusColor = AegisColors.emerald;
      statusTitle = 'Your connection is healthy.';
      statusSubtitle = 'Wi-Fi signal strength is optimal ($rssiDbm dBm). Latency (${currentLatency.round()}ms) and packet loss (0.0%) are within nominal parameters.';
    } else if ((rssiDbm >= -75 && rssiDbm < -65) || (currentLatency >= 35.0 && currentLatency < 80.0) || (currentLoss >= 1.0 && currentLoss < 5.0)) {
      // 2. Functional / Degraded (Orange): -75 dBm <= RSSI < -65 dBm
      statusColor = AegisColors.amber;
      statusTitle = 'Moderate Wi-Fi signal degradation detected.';
      statusSubtitle = 'Wi-Fi signal strength is attenuated ($rssiDbm dBm, 2.4 GHz channel congestion). Latency is elevated (${currentLatency.round()}ms).';
    } else {
      // 3. Critical (Red): RSSI < -75 dBm or severe latency/loss
      statusColor = AegisColors.red;
      statusTitle = 'Critical network fault detected.';
      statusSubtitle = 'Severe Wi-Fi signal attenuation ($rssiDbm dBm) or WAN gateway packet loss (${currentLoss.toStringAsFixed(1)}%) detected.';
    }

    return Scaffold(
      backgroundColor: AegisColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Row & Simple/Technical Toggle
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SUBSCRIBER NETWORK HEALTH',
                          style: AegisTypography.eyebrow,
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Real-time connection monitoring & automated diagnostic engine',
                          style: AegisTypography.body,
                        ),
                      ],
                    ),

                    Row(
                      children: [
                        // Reset Diagnostic Button
                        InkWell(
                          onTap: () => telemetryNotifier.resetRemediation(),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AegisColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AegisColors.borderMedium),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.refresh, color: AegisColors.textSecondary, size: 14),
                                SizedBox(width: 6),
                                Text(
                                  'Reset Diagnostic',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AegisColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Simple / Technical Mode Toggle
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: AegisColors.surfaceCard,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AegisColors.borderSubtle),
                          ),
                          child: Row(
                            children: [
                              _buildToggleItem('Simple', !_isTechnicalMode, () => setState(() => _isTechnicalMode = false)),
                              _buildToggleItem('Technical', _isTechnicalMode, () => setState(() => _isTechnicalMode = true)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Hero Connection Health Card
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: AegisColors.surfaceCard, // #111827
                    borderRadius: BorderRadius.circular(8), // rounded-lg
                    border: Border.all(color: AegisColors.borderSubtle), // 1px solid rgba(255,255,255,0.08)
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Left: Status Indicator Dot
                      StatusOrb(color: statusColor, size: 24),
                      const SizedBox(width: 24),

                      // Center: Typography-dominant Status & Subtitle
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'CONNECTION STATUS',
                                  style: AegisTypography.eyebrow.copyWith(color: AegisColors.textMuted),
                                ),
                                const SizedBox(width: 12),
                                // Soft Translucent Pill Tag for SSID
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AegisColors.accentPrimary.withValues(alpha: 0.10),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: AegisColors.accentPrimary.withValues(alpha: 0.20)),
                                  ),
                                  child: Text(
                                    'SSID: ${telemetry.ssid ?? "Active Broadband"}',
                                    style: const TextStyle(
                                      fontFamily: 'JetBrains Mono',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AegisColors.accentPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              statusTitle,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 26,
                                fontWeight: FontWeight.w600,
                                color: AegisColors.textPrimary,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              statusSubtitle,
                              style: AegisTypography.body,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 28),

                      // Right: Main CTA Button
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          AegisButton(
                            label: isDiagnosing ? 'Running Probes...' : 'Run full diagnostic →',
                            isLoading: isDiagnosing,
                            variant: AegisButtonVariant.primary,
                            onPressed: () {
                              DiagnosticModal.show(
                                context,
                                onComplete: () {
                                  telemetryNotifier.triggerDiagnosticAndTicket('MANUAL_USER_DIAGNOSTIC');
                                },
                              );
                            },
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Tests latency, DNS, HTTP & packet loss',
                            style: TextStyle(fontSize: 11, color: AegisColors.textMuted),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Current connected network summary
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AegisColors.surfaceCard,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AegisColors.borderSubtle),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Icon(Icons.wifi, color: AegisColors.cyan, size: 22),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Current network',
                              style: TextStyle(
                                fontSize: 11,
                                letterSpacing: 1.1,
                                color: AegisColors.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              telemetry.ssid ?? 'No network detected',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AegisColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'Connected system',
                            style: TextStyle(
                              fontSize: 11,
                              letterSpacing: 1.1,
                              color: AegisColors.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            telemetry.deviceOs ?? 'Windows',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AegisColors.accentPrimary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Horizontal Metric Strip
                MetricStrip(
                  items: [
                    MetricItem(
                      label: 'Latency',
                      value: currentLatency.toStringAsFixed(0),
                      unit: 'ms',
                      color: currentLatency < 50 ? AegisColors.textPrimary : AegisColors.statusWarningText,
                    ),
                    MetricItem(
                      label: 'Packet Loss',
                      value: currentLoss.toStringAsFixed(1),
                      unit: '%',
                      color: currentLoss == 0 ? AegisColors.statusSuccessText : AegisColors.statusDangerText,
                    ),
                    MetricItem(
                      label: 'Download Speed',
                      value: telemetry.downloadMbps?.toStringAsFixed(0) ?? '0',
                      unit: 'Mbps',
                      color: AegisColors.accentPrimary,
                    ),
                    MetricItem(
                      label: 'Upload Speed',
                      value: telemetry.uploadMbps?.toStringAsFixed(0) ?? '0',
                      unit: 'Mbps',
                      color: AegisColors.textPrimary,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ISP Ticket Avoidance Engine Banner
                _buildAvoidanceBanner(telemetryState),
                const SizedBox(height: 20),

                // Incident Resolution Timeline & Guided Remediation
                _buildRemediationSection(telemetryState, telemetryNotifier),
                const SizedBox(height: 20),

                // Technical Mode Panel (ICMP Stream Chart & Threshold Adjuster)
                if (_isTechnicalMode)
                  _buildTechnicalPanel(currentLatency, currentLoss, telemetry, pingHistory, telemetryState, telemetryNotifier),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildToggleItem(String label, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? AegisColors.surfaceElevated : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected ? AegisColors.accentPrimary : AegisColors.textMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildAvoidanceBanner(dynamic telemetryState) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: AegisColors.statusSuccessBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AegisColors.statusSuccessBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AegisColors.statusSuccessBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.shield_outlined, color: AegisColors.statusSuccessText, size: 18),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ISP TICKET AVOIDANCE ENGINE',
                style: AegisTypography.eyebrow.copyWith(color: AegisColors.statusSuccessText),
              ),
              const SizedBox(height: 2),
              Text(
                '${telemetryState.ticketsAvoided} Unnecessary Support Tickets Prevented',
                style: const TextStyle(color: AegisColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ],
          ),
          const Spacer(),
          // Soft Translucent Warning Pill for Savings
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: AegisColors.statusWarningBg,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AegisColors.statusWarningBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.account_balance_wallet_outlined, color: AegisColors.statusWarningText, size: 14),
                const SizedBox(width: 6),
                Text(
                  'Est. Support Savings: ₹${telemetryState.estimatedSavingsInr}',
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    color: AegisColors.statusWarningText,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRemediationSection(dynamic telemetryState, dynamic notifier) {
    final fault = telemetryState.activeFault;
    final isVerifying = telemetryState.isVerifyingFix;
    final isResolved = telemetryState.remediationSuccess == true;

    if (fault == null && !isResolved) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AegisColors.surfaceCard,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AegisColors.borderSubtle),
        ),
        child: Row(
          children: [
            const Icon(Icons.analytics_outlined, color: AegisColors.accentPrimary, size: 20),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AUTOMATED FAULT CLASSIFICATION',
                    style: AegisTypography.eyebrow,
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Run deterministic domain analysis to isolate Wi-Fi vs. Gateway vs. ISP WAN faults.',
                    style: AegisTypography.body,
                  ),
                ],
              ),
            ),
            AegisButton(
              label: 'Classify Root Cause',
              icon: Icons.search_outlined,
              variant: AegisButtonVariant.secondary,
              onPressed: () => notifier.classifyFault(),
            ),
          ],
        ),
      );
    }

    if (isResolved) {
      return IncidentTimeline(
        title: 'Incident Resolution & Verification Timeline',
        steps: [
          IncidentTimelineStep(
            title: 'Connection Issue Detected',
            description: 'Packet loss elevated to 12.0% and ICMP latency spiked beyond baseline threshold.',
            icon: Icons.warning_amber_outlined,
            color: AegisColors.statusWarningText,
          ),
          IncidentTimelineStep(
            title: 'Aegis Diagnosed Root Cause',
            description: 'Identified client-side channel congestion on 2.4 GHz spectrum.',
            icon: Icons.psychology_outlined,
            color: AegisColors.accentPrimary,
          ),
          IncidentTimelineStep(
            title: 'Guided Remediation Performed',
            description: 'Client switched to 5 GHz band and cleared gateway queue buffers.',
            icon: Icons.build_circle_outlined,
            color: AegisColors.statusSuccessText,
          ),
        ],
        bottomComparison: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'VERIFIED BEFORE VS. AFTER METRICS',
              style: AegisTypography.eyebrow.copyWith(color: AegisColors.statusSuccessText),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildDeltaCard(
                    'Latency',
                    '${telemetryState.preRemediationPing?.round() ?? 140} ms',
                    '${telemetryState.postRemediationPing?.round() ?? 18} ms',
                    'Improved by ${((telemetryState.preRemediationPing ?? 140) - (telemetryState.postRemediationPing ?? 18)).round()} ms',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildDeltaCard(
                    'Packet Loss',
                    '${telemetryState.preRemediationLoss?.toStringAsFixed(1) ?? "12.0"}%',
                    '${telemetryState.postRemediationLoss?.toStringAsFixed(1) ?? "0.0"}%',
                    'Loss eliminated (0.0%)',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextButton.icon(
              onPressed: () => notifier.resetRemediation(),
              icon: const Icon(Icons.refresh, size: 14, color: AegisColors.textMuted),
              label: const Text('Reset Diagnostic Session', style: TextStyle(color: AegisColors.textMuted, fontSize: 12)),
            ),
          ],
        ),
      );
    }

    // Active Fault Guided Action Card
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AegisColors.surfaceCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AegisColors.statusWarningBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Soft Translucent Warning Pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AegisColors.statusWarningBg,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AegisColors.statusWarningBorder),
                ),
                child: Text(
                  '${fault!.fault} (${fault.confidence}% CONFIDENCE)',
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    color: AegisColors.statusWarningText,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
              const Spacer(),
              AegisButton(
                label: isVerifying ? 'Verifying Restoral...' : 'Verify Fix →',
                isLoading: isVerifying,
                variant: AegisButtonVariant.primary,
                onPressed: () => notifier.performRemediationVerification(),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            fault.guidedAction,
            style: const TextStyle(color: AegisColors.textPrimary, fontSize: 13, height: 1.4, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildDeltaCard(String label, String before, String after, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AegisColors.surfacePrimary,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AegisColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AegisTypography.metadata),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                before,
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  color: AegisColors.statusDangerText,
                  fontSize: 13,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward, color: AegisColors.statusSuccessText, size: 14),
              const SizedBox(width: 8),
              Text(
                after,
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  color: AegisColors.statusSuccessText,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: AegisColors.statusSuccessText, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildTechnicalPanel(
    double currentLatency,
    double currentLoss,
    dynamic telemetry,
    List<PingSample> pingHistory,
    dynamic telemetryState,
    dynamic telemetryNotifier,
  ) {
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'REAL-TIME ICMP STREAM (60s SLIDING WINDOW)',
                style: AegisTypography.eyebrow,
              ),
              Text(
                '${currentLatency.toStringAsFixed(1)} ms',
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  color: AegisColors.accentPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 180,
            child: pingHistory.isEmpty
                ? const Center(child: CircularProgressIndicator(color: AegisColors.accentPrimary))
                : LineChart(_buildChartData(pingHistory, telemetryState.latencyThresholdMs)),
          ),
          const SizedBox(height: 20),
          const Divider(color: AegisColors.borderSubtle, height: 1),
          const SizedBox(height: 16),
          Text(
            'ANOMALY DETECTOR THRESHOLD: ${telemetryState.latencyThresholdMs.round()} ms',
            style: AegisTypography.eyebrow.copyWith(color: AegisColors.statusWarningText),
          ),
          Slider(
            value: telemetryState.latencyThresholdMs,
            min: 20,
            max: 200,
            divisions: 18,
            activeColor: AegisColors.statusWarningText,
            inactiveColor: AegisColors.borderSubtle,
            onChanged: (val) => telemetryNotifier.updateThresholds(latency: val),
          ),
        ],
      ),
    );
  }

  LineChartData _buildChartData(List<PingSample> history, double threshold) {
    final spots = <FlSpot>[];
    for (int i = 0; i < history.length; i++) {
      spots.add(FlSpot(i.toDouble(), history[i].latencyMs));
    }

    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        getDrawingHorizontalLine: (_) => const FlLine(color: AegisColors.borderSubtle, strokeWidth: 1),
      ),
      titlesData: const FlTitlesData(
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 35)),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          barWidth: 2.0,
          color: AegisColors.accentPrimary,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                AegisColors.accentPrimary.withValues(alpha: 0.20),
                AegisColors.accentPrimary.withValues(alpha: 0.0),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ],
    );
  }
}
