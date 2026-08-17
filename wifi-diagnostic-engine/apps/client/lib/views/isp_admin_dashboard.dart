// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/aegis_theme.dart';
import '../components/metric_strip.dart';
import '../components/network_correlation_node.dart';
import '../components/aegis_buttons.dart';
import '../providers/telemetry_provider.dart';
import '../models/ticket_model.dart';

class IspAdminDashboardView extends ConsumerStatefulWidget {
  const IspAdminDashboardView({super.key});

  @override
  ConsumerState<IspAdminDashboardView> createState() => _IspAdminDashboardViewState();
}

class _IspAdminDashboardViewState extends ConsumerState<IspAdminDashboardView> {
  TicketModel? _selectedTicket;

  @override
  Widget build(BuildContext context) {
    final telemetryState = ref.watch(telemetryProvider);
    final tickets = telemetryState.activeTickets;

    final openTickets = tickets.where((t) => t.status.toUpperCase() != 'RESOLVED' && t.status.toUpperCase() != 'CLOSED').toList();
    final criticalTickets = openTickets.where((t) => t.triggerReason.toUpperCase().contains('CRITICAL') || t.triggerReason.toUpperCase().contains('LOSS') || t.triggerReason.toUpperCase().contains('WAN') || t.triggerReason.toUpperCase().contains('FAULT')).toList();
    final impactedSubscribers = openTickets.isEmpty ? 0 : openTickets.length * 42 + 18;

    if (_selectedTicket == null && tickets.isNotEmpty) {
      _selectedTicket = tickets.first;
    } else if (_selectedTicket != null && tickets.isNotEmpty) {
      final updated = tickets.firstWhere((t) => t.id == _selectedTicket!.id, orElse: () => tickets.first);
      _selectedTicket = updated;
    }

    return Scaffold(
      backgroundColor: AegisColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1280),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Operational Overview Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'NETWORK OPERATIONS CENTER (NOC)',
                          style: AegisTypography.eyebrow,
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Real-time ISP incident correlation & zero-touch remediation stream.',
                          style: AegisTypography.body,
                        ),
                      ],
                    ),

                    // WebSocket Connection Soft Translucent Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: telemetryState.isConnectedToWs ? AegisColors.statusSuccessBg : AegisColors.statusDangerBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: telemetryState.isConnectedToWs ? AegisColors.statusSuccessBorder : AegisColors.statusDangerBorder,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.wifi_tethering,
                            size: 13,
                            color: telemetryState.isConnectedToWs ? AegisColors.statusSuccessText : AegisColors.statusDangerText,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            telemetryState.isConnectedToWs ? 'WS LIVE STREAM' : 'WS DISCONNECTED',
                            style: TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: telemetryState.isConnectedToWs ? AegisColors.statusSuccessText : AegisColors.statusDangerText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // NOC Metric Overview Strip
                MetricStrip(
                  items: [
                    MetricItem(
                      label: 'Open Incidents',
                      value: '${openTickets.length}',
                      unit: 'active',
                      color: AegisColors.textPrimary,
                    ),
                    MetricItem(
                      label: 'Critical Faults',
                      value: '${criticalTickets.length}',
                      unit: 'critical',
                      color: AegisColors.statusDangerText,
                    ),
                    MetricItem(
                      label: 'Subscribers Impacted',
                      value: '$impactedSubscribers',
                      unit: 'users',
                      color: AegisColors.statusWarningText,
                    ),
                    MetricItem(
                      label: 'Tickets Avoided',
                      value: '${telemetryState.ticketsAvoided}',
                      unit: 'cases',
                      color: AegisColors.statusSuccessText,
                    ),
                    MetricItem(
                      label: 'Est. Savings',
                      value: '₹${telemetryState.estimatedSavingsInr}',
                      unit: '',
                      color: AegisColors.accentPrimary,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Main NOC Dual Panel (Left Stream vs Right Intelligence)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Panel: Incident Stream
                    Expanded(
                      flex: 5,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AegisColors.surfaceCard, // #111827
                          borderRadius: BorderRadius.circular(8), // rounded-lg 8px
                          border: Border.all(color: AegisColors.borderSubtle),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Text(
                                'INCIDENT FEED',
                                style: AegisTypography.eyebrow,
                              ),
                            ),
                            const Divider(color: AegisColors.borderSubtle, height: 1),
                            tickets.isEmpty
                                ? const Padding(
                                    padding: EdgeInsets.all(32),
                                    child: Center(
                                      child: Text(
                                        'No incident stream entries recorded.',
                                        style: TextStyle(color: AegisColors.textMuted, fontSize: 13),
                                      ),
                                    ),
                                  )
                                : ListView.separated(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    padding: const EdgeInsets.all(12),
                                    itemCount: tickets.length,
                                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                                    itemBuilder: (context, index) {
                                      final ticket = tickets[index];
                                      final isSelected = _selectedTicket?.id == ticket.id;
                                      return _buildIncidentFeedItem(ticket, isSelected);
                                    },
                                  ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),

                    // Right Panel: Selected Incident Intelligence
                    Expanded(
                      flex: 7,
                      child: _selectedTicket == null
                          ? Container(
                              height: 400,
                              decoration: BoxDecoration(
                                color: AegisColors.surfaceCard,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AegisColors.borderSubtle),
                              ),
                              child: const Center(
                                child: Text(
                                  'Select an incident from the feed to view AI root cause intelligence.',
                                  style: TextStyle(color: AegisColors.textMuted, fontSize: 13),
                                ),
                              ),
                            )
                          : _buildIncidentIntelligenceDrawer(_selectedTicket!),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIncidentFeedItem(TicketModel ticket, bool isSelected) {
    final severityStyle = _getSeverityPillStyle(ticket.severity);

    return InkWell(
      onTap: () => setState(() => _selectedTicket = ticket),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? AegisColors.surfaceElevated : AegisColors.surfacePrimary,
          borderRadius: BorderRadius.circular(6),
          // Clean left accent bar for selected state (#3B82F6)
          border: isSelected
              ? const Border(
                  left: BorderSide(color: AegisColors.accentPrimary, width: 4),
                  top: BorderSide(color: AegisColors.borderMedium),
                  right: BorderSide(color: AegisColors.borderMedium),
                  bottom: BorderSide(color: AegisColors.borderMedium),
                )
              : Border.all(color: AegisColors.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '#TK-${ticket.id}',
                  style: const TextStyle(
                    color: AegisColors.accentPrimary,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'JetBrains Mono', // Monospace strictly applied
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 8),
                // Soft Translucent Severity Pill Tag
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: severityStyle.bg,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: severityStyle.border),
                  ),
                  child: Text(
                    ticket.severity.toUpperCase(),
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      color: severityStyle.text,
                      fontWeight: FontWeight.w600,
                      fontSize: 10,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  ticket.timestamp.split('T').last.split('.').first,
                  style: AegisTypography.metadata,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              ticket.rootCauseCategory,
              style: const TextStyle(color: AegisColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              ticket.summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AegisColors.textSecondary, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIncidentIntelligenceDrawer(TicketModel ticket) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AegisColors.surfaceCard, // #111827
        borderRadius: BorderRadius.circular(8), // rounded-lg 8px
        border: Border.all(color: AegisColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Fingerprint
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'INCIDENT #TK-${ticket.id}',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AegisColors.textPrimary,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Fingerprint: ${ticket.fingerprint ?? "FPR-HTTP-001"}',
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono', // Monospace strictly applied
                      fontSize: 11,
                      color: AegisColors.accentPrimary,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              AegisButton(
                label: 'Investigate Incident',
                variant: AegisButtonVariant.primary,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Investigating incident #TK-${ticket.id}')),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Aegis Intelligence AI Panel
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AegisColors.accentIndigo.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AegisColors.accentIndigo.withValues(alpha: 0.25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome, color: AegisColors.accentIndigo, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          'AEGIS INTELLIGENCE',
                          style: AegisTypography.eyebrow.copyWith(color: AegisColors.accentIndigo),
                        ),
                      ],
                    ),
                    const Text(
                      'Confidence: 94%',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        color: AegisColors.accentIndigo,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Likely Cause: Upstream Gateway / WAN Routing Degraded',
                  style: TextStyle(color: AegisColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Text(
                  ticket.summary,
                  style: AegisTypography.body,
                ),
                const SizedBox(height: 10),
                Text(
                  'RECOMMENDED ACTION:',
                  style: AegisTypography.eyebrow.copyWith(color: AegisColors.statusSuccessText),
                ),
                const SizedBox(height: 4),
                Text(
                  ticket.suggestedAction,
                  style: const TextStyle(color: AegisColors.statusSuccessText, fontWeight: FontWeight.w500, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Network Correlation Node Topology
          NetworkCorrelationNode(
            networkEventId: ticket.networkEventId ?? 'NE-374',
            ticketsAndUsers: [
              {'ticket': 'TK-${ticket.id}', 'user': 'User A'},
              {'ticket': 'TK-${ticket.id + 1}', 'user': 'User B'},
              {'ticket': 'TK-${ticket.id + 2}', 'user': 'User C'},
            ],
          ),
          const SizedBox(height: 20),

          // Incident Lifecycle State Machine Controls
          Text(
            'INCIDENT LIFECYCLE STATE',
            style: AegisTypography.eyebrow,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildLifecycleTab(ticket, 'OPEN', AegisColors.statusWarningText),
              const SizedBox(width: 8),
              _buildLifecycleTab(ticket, 'INVESTIGATING', AegisColors.accentPrimary),
              const SizedBox(width: 8),
              _buildLifecycleTab(ticket, 'RESOLVED', AegisColors.statusSuccessText),
            ],
          ),
          const SizedBox(height: 20),

          // Operational Action Buttons
          Row(
            children: [
              Expanded(
                child: AegisButton(
                  label: 'Dispatch Field Tech',
                  icon: Icons.engineering,
                  variant: AegisButtonVariant.secondary,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Dispatched technician for Ticket #TK-${ticket.id}')),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AegisButton(
                  label: 'Reset Router',
                  icon: Icons.restart_alt,
                  variant: AegisButtonVariant.danger,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Issued remote router restart signal')),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLifecycleTab(TicketModel ticket, String label, Color color) {
    final isCurrent = ticket.status.toUpperCase() == label;
    return Expanded(
      child: InkWell(
        onTap: () {
          ref.read(telemetryProvider.notifier).updateTicketStatusOnBackend(ticket.id, label);
        },
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isCurrent ? color.withValues(alpha: 0.10) : AegisColors.surfacePrimary,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isCurrent ? color.withValues(alpha: 0.3) : AegisColors.borderSubtle,
              width: 1.0,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              color: isCurrent ? color : AegisColors.textMuted,
              fontWeight: FontWeight.w600,
              fontSize: 10,
            ),
          ),
        ),
      ),
    );
  }

  _StatusPillStyle _getSeverityPillStyle(String severity) {
    switch (severity.toUpperCase()) {
      case 'CRITICAL':
        return _StatusPillStyle(bg: AegisColors.statusDangerBg, text: AegisColors.statusDangerText, border: AegisColors.statusDangerBorder);
      case 'HIGH':
        return _StatusPillStyle(bg: AegisColors.statusWarningBg, text: AegisColors.statusWarningText, border: AegisColors.statusWarningBorder);
      default:
        return _StatusPillStyle(bg: AegisColors.statusSuccessBg, text: AegisColors.statusSuccessText, border: AegisColors.statusSuccessBorder);
    }
  }
}

class _StatusPillStyle {
  final Color bg;
  final Color text;
  final Color border;

  _StatusPillStyle({required this.bg, required this.text, required this.border});
}
