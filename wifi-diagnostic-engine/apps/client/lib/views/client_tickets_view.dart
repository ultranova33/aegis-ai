import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/aegis_theme.dart';
import '../providers/telemetry_provider.dart';
import '../models/ticket_model.dart';

class ClientTicketsView extends ConsumerStatefulWidget {
  const ClientTicketsView({super.key});

  @override
  ConsumerState<ClientTicketsView> createState() => _ClientTicketsViewState();
}

class _ClientTicketsViewState extends ConsumerState<ClientTicketsView> {
  TicketModel? _selectedTicket;

  @override
  Widget build(BuildContext context) {
    final telemetryState = ref.watch(telemetryProvider);
    final tickets = telemetryState.activeTickets;

    return Scaffold(
      backgroundColor: AegisColors.background,
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SUPPORT & ISP CASES',
                      style: AegisTypography.eyebrow,
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Issues detected by Aegis and escalated to your ISP.',
                      style: AegisTypography.body,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // List vs Detail split layout
                Expanded(
                  child: tickets.isEmpty
                      ? _buildEmptyState()
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Left List Stream
                            Expanded(
                              flex: 5,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AegisColors.surfaceCard, // #111827
                                  borderRadius: BorderRadius.circular(8), // 8px rounded-lg
                                  border: Border.all(color: AegisColors.borderSubtle),
                                ),
                                child: ListView.separated(
                                  padding: const EdgeInsets.all(14),
                                  itemCount: tickets.length,
                                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                                  itemBuilder: (context, index) {
                                    final ticket = tickets[index];
                                    final isSelected = _selectedTicket?.id == ticket.id;
                                    return _buildTicketRow(ticket, isSelected);
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(width: 20),

                            // Right Detail View Drawer
                            Expanded(
                              flex: 6,
                              child: _selectedTicket == null
                                  ? Container(
                                      decoration: BoxDecoration(
                                        color: AegisColors.surfaceCard,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: AegisColors.borderSubtle),
                                      ),
                                      child: const Center(
                                        child: Text(
                                          'Select a support ticket to view resolution status & CRM sync.',
                                          style: TextStyle(color: AegisColors.textMuted, fontSize: 13),
                                        ),
                                      ),
                                    )
                                  : _buildTicketDetailDrawer(_selectedTicket!),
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

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AegisColors.surfaceCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AegisColors.borderSubtle),
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shield_outlined, color: AegisColors.statusSuccessText, size: 36),
            SizedBox(height: 14),
            Text(
              'No Support Tickets Required',
              style: TextStyle(color: AegisColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 15),
            ),
            SizedBox(height: 6),
            Text(
              'Aegis is continuously monitoring your broadband parameters.',
              style: TextStyle(color: AegisColors.textMuted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketRow(TicketModel ticket, bool isSelected) {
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
                // Soft Translucent Severity Pill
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
                if (ticket.recurringCount > 1) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AegisColors.statusDangerBg,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AegisColors.statusDangerBorder),
                    ),
                    child: Text(
                      'RECURRING ×${ticket.recurringCount}',
                      style: const TextStyle(
                        fontFamily: 'JetBrains Mono',
                        color: AegisColors.statusDangerText,
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                Text(
                  ticket.timestamp.split('T').last.split('.').first,
                  style: AegisTypography.metadata,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              ticket.rootCauseCategory,
              style: const TextStyle(color: AegisColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              ticket.summary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AegisColors.textSecondary, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketDetailDrawer(TicketModel ticket) {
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
              Text(
                'TICKET DETAILS #TK-${ticket.id}',
                style: AegisTypography.eyebrow,
              ),
              const Spacer(),
              // Soft Translucent Blue Pill Tag for Status
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AegisColors.accentPrimary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AegisColors.accentPrimary.withValues(alpha: 0.20)),
                ),
                child: Text(
                  ticket.status.toUpperCase(),
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    color: AegisColors.accentPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            ticket.rootCauseCategory,
            style: AegisTypography.cardTitle,
          ),
          const SizedBox(height: 6),
          Text(
            ticket.summary,
            style: AegisTypography.body,
          ),
          const SizedBox(height: 18),

          // Recommended Action Box
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AegisColors.statusSuccessBg,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AegisColors.statusSuccessBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.lightbulb_outline, color: AegisColors.statusSuccessText, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    ticket.suggestedAction,
                    style: const TextStyle(color: AegisColors.statusSuccessText, fontWeight: FontWeight.w500, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // CRM Gateway Info
          Row(
            children: [
              const Icon(Icons.cloud_done_outlined, color: AegisColors.accentPrimary, size: 16),
              const SizedBox(width: 8),
              const Text('CRM Gateway Sync:', style: TextStyle(color: AegisColors.textSecondary, fontSize: 12)),
              const SizedBox(width: 8),
              Text(
                ticket.crmSyncStatus == 'SYNCED' ? 'ServiceNow Synced' : 'Pending Sync',
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  color: AegisColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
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
