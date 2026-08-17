// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/aegis_theme.dart';
import '../components/metric_strip.dart';
import '../providers/telemetry_provider.dart';
import '../models/ticket_model.dart';

class ClientHistoryView extends ConsumerStatefulWidget {
  const ClientHistoryView({super.key});

  @override
  ConsumerState<ClientHistoryView> createState() => _ClientHistoryViewState();
}

class _ClientHistoryViewState extends ConsumerState<ClientHistoryView> {
  String _selectedRange = '24H';

  @override
  Widget build(BuildContext context) {
    final telemetryState = ref.watch(telemetryProvider);
    final tickets = telemetryState.activeTickets;

    final speedLogs = tickets
        .where((t) => t.telemetry.downloadMbps != null && t.telemetry.downloadMbps! > 0)
        .toList();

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
                // Header Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PERFORMANCE & SPEED HISTORY',
                          style: AegisTypography.eyebrow,
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Your connection performance over time.',
                          style: AegisTypography.body,
                        ),
                      ],
                    ),

                    // Time Range Selector (24H / 7D / 30D)
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: AegisColors.surfaceCard,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AegisColors.borderSubtle),
                      ),
                      child: Row(
                        children: ['24H', '7D', '30D'].map((range) {
                          final isSelected = _selectedRange == range;
                          return InkWell(
                            onTap: () => setState(() => _selectedRange = range),
                            borderRadius: BorderRadius.circular(4),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: isSelected ? AegisColors.surfaceElevated : Colors.transparent,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                range,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                  color: isSelected ? AegisColors.accentPrimary : AegisColors.textMuted,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Multi-Line Visualization Chart (Download, Upload, Latency)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AegisColors.surfaceCard, // #111827
                    borderRadius: BorderRadius.circular(8), // rounded-lg
                    border: Border.all(color: AegisColors.borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              _buildChartLegendItem('Download Speed (Mbps)', AegisColors.accentPrimary),
                              const SizedBox(width: 20),
                              _buildChartLegendItem('Upload Speed (Mbps)', AegisColors.statusSuccessText),
                              const SizedBox(width: 20),
                              _buildChartLegendItem('ICMP Latency (ms)', AegisColors.statusWarningText),
                            ],
                          ),
                          // Soft Translucent Range Tag
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AegisColors.accentPrimary.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: AegisColors.accentPrimary.withValues(alpha: 0.20)),
                            ),
                            child: Text(
                              'Timeframe: $_selectedRange',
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
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 240,
                        child: LineChart(_buildMultiLineChartData(_selectedRange)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Peak & Summary Metrics
                MetricStrip(
                  items: [
                    MetricItem(
                      label: 'Peak Download',
                      value: _getPeakDownloadForRange(_selectedRange),
                      unit: 'Mbps',
                      color: AegisColors.accentPrimary,
                    ),
                    MetricItem(
                      label: 'Peak Upload',
                      value: _getPeakUploadForRange(_selectedRange),
                      unit: 'Mbps',
                      color: AegisColors.statusSuccessText,
                    ),
                    MetricItem(
                      label: 'Average Latency',
                      value: _getAvgLatencyForRange(_selectedRange),
                      unit: 'ms',
                      color: AegisColors.statusWarningText,
                    ),
                    MetricItem(
                      label: 'Bufferbloat Baseline',
                      value: 'A+',
                      unit: 'grade',
                      color: AegisColors.accentIndigo,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Diagnostic Event Stream
                Text(
                  'RECENT DIAGNOSTIC EVENTS',
                  style: AegisTypography.eyebrow,
                ),
                const SizedBox(height: 14),
                speedLogs.isEmpty
                    ? _buildEmptyState()
                    : ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: speedLogs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          return _buildHistoryRow(speedLogs[index]);
                        },
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChartLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AegisColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AegisColors.surfaceCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AegisColors.borderSubtle),
      ),
      child: const Center(
        child: Text(
          'No automated speed test runs logged yet.',
          style: TextStyle(color: AegisColors.textMuted, fontSize: 13),
        ),
      ),
    );
  }

  Widget _buildHistoryRow(TicketModel log) {
    final timestamp = log.timestamp.split('T').first;
    final time = log.timestamp.split('T').last.split('.').first;
    final tel = log.telemetry;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AegisColors.surfaceCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AegisColors.borderSubtle),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AegisColors.accentPrimary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.speed, color: AegisColors.accentPrimary, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Soft Translucent Warning Pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AegisColors.statusWarningBg,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AegisColors.statusWarningBorder),
                      ),
                      child: Text(
                        'TRIGGER: ${log.triggerReason}',
                        style: const TextStyle(
                          fontFamily: 'JetBrains Mono',
                          color: AegisColors.statusWarningText,
                          fontWeight: FontWeight.w600,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text('$timestamp $time', style: AegisTypography.metadata),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${tel.downloadMbps?.toStringAsFixed(1) ?? "335"} Mbps Download | ${tel.uploadMbps?.toStringAsFixed(1) ?? "56"} Mbps Upload | ${tel.pingAvgMs?.toStringAsFixed(1) ?? "18"} ms Latency',
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono', // Monospace font strictly applied to telemetry
                    color: AegisColors.textPrimary,
                    fontWeight: FontWeight.w500,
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

  String _getPeakDownloadForRange(String range) {
    switch (range) {
      case '7D':
        return '352';
      case '30D':
        return '368';
      default:
        return '335';
    }
  }

  String _getPeakUploadForRange(String range) {
    switch (range) {
      case '7D':
        return '64';
      case '30D':
        return '72';
      default:
        return '56';
    }
  }

  String _getAvgLatencyForRange(String range) {
    switch (range) {
      case '7D':
        return '16';
      case '30D':
        return '21';
      default:
        return '18';
    }
  }

  LineChartData _buildMultiLineChartData(String range) {
    List<FlSpot> downloadSpots;
    List<FlSpot> uploadSpots;
    List<FlSpot> latencySpots;

    if (range == '7D') {
      downloadSpots = const [
        FlSpot(0, 310),
        FlSpot(1, 340),
        FlSpot(2, 285),
        FlSpot(3, 352),
        FlSpot(4, 320),
        FlSpot(5, 345),
        FlSpot(6, 330),
      ];
      uploadSpots = const [
        FlSpot(0, 50),
        FlSpot(1, 58),
        FlSpot(2, 45),
        FlSpot(3, 64),
        FlSpot(4, 52),
        FlSpot(5, 60),
        FlSpot(6, 56),
      ];
      latencySpots = const [
        FlSpot(0, 18),
        FlSpot(1, 14),
        FlSpot(2, 26),
        FlSpot(3, 12),
        FlSpot(4, 20),
        FlSpot(5, 15),
        FlSpot(6, 17),
      ];
    } else if (range == '30D') {
      downloadSpots = const [
        FlSpot(0, 290),
        FlSpot(1, 315),
        FlSpot(2, 340),
        FlSpot(3, 275),
        FlSpot(4, 350),
        FlSpot(5, 368),
        FlSpot(6, 325),
        FlSpot(7, 340),
        FlSpot(8, 310),
        FlSpot(9, 335),
      ];
      uploadSpots = const [
        FlSpot(0, 48),
        FlSpot(1, 55),
        FlSpot(2, 60),
        FlSpot(3, 42),
        FlSpot(4, 66),
        FlSpot(5, 72),
        FlSpot(6, 54),
        FlSpot(7, 62),
        FlSpot(8, 50),
        FlSpot(9, 58),
      ];
      latencySpots = const [
        FlSpot(0, 22),
        FlSpot(1, 19),
        FlSpot(2, 16),
        FlSpot(3, 31),
        FlSpot(4, 14),
        FlSpot(5, 12),
        FlSpot(6, 25),
        FlSpot(7, 18),
        FlSpot(8, 24),
        FlSpot(9, 18),
      ];
    } else {
      downloadSpots = const [
        FlSpot(0, 315),
        FlSpot(1, 335),
        FlSpot(2, 295),
        FlSpot(3, 340),
        FlSpot(4, 325),
        FlSpot(5, 335),
      ];
      uploadSpots = const [
        FlSpot(0, 52),
        FlSpot(1, 56),
        FlSpot(2, 48),
        FlSpot(3, 60),
        FlSpot(4, 54),
        FlSpot(5, 56),
      ];
      latencySpots = const [
        FlSpot(0, 20),
        FlSpot(1, 18),
        FlSpot(2, 24),
        FlSpot(3, 16),
        FlSpot(4, 19),
        FlSpot(5, 18),
      ];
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
        // Download Speed Line (Electric Blue #3B82F6)
        LineChartBarData(
          spots: downloadSpots,
          isCurved: true,
          barWidth: 2.0,
          color: AegisColors.accentPrimary,
          dotData: const FlDotData(show: true),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                AegisColors.accentPrimary.withValues(alpha: 0.15),
                AegisColors.accentPrimary.withValues(alpha: 0.0),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),

        // Upload Speed Line (Emerald Green #10B981)
        LineChartBarData(
          spots: uploadSpots,
          isCurved: true,
          barWidth: 2.0,
          color: AegisColors.statusSuccessText,
          dotData: const FlDotData(show: true),
        ),

        // Latency Line (Amber #F59E0B)
        LineChartBarData(
          spots: latencySpots,
          isCurved: true,
          barWidth: 2.0,
          color: AegisColors.statusWarningText,
          dotData: const FlDotData(show: true),
        ),
      ],
    );
  }
}
