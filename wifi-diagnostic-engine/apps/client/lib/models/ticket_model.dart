import 'telemetry_model.dart';

class TicketCreateRequest {
  final String clientId;
  final String triggerReason;
  final TelemetryData telemetry;
  final DiagnosticData? diagnostics;

  TicketCreateRequest({
    required this.clientId,
    required this.triggerReason,
    required this.telemetry,
    this.diagnostics,
  });

  Map<String, dynamic> toJson() {
    return {
      'client_id': clientId,
      'trigger_reason': triggerReason,
      'telemetry': telemetry.toJson(),
      'diagnostics': diagnostics?.toJson(),
    };
  }
}

class TicketModel {
  final int id;
  final String clientId;
  final String timestamp;
  final String triggerReason;
  final TelemetryData telemetry;
  final DiagnosticData? diagnostics;
  final String severity;
  final String rootCauseCategory;
  final String summary;
  final String suggestedAction;
  final String status;
  final String? crmReferenceId;
  final String crmSyncStatus;
  final String? fingerprint;
  final int recurringCount;
  final String? networkEventId;

  TicketModel({
    required this.id,
    required this.clientId,
    required this.timestamp,
    required this.triggerReason,
    required this.telemetry,
    this.diagnostics,
    required this.severity,
    required this.rootCauseCategory,
    required this.summary,
    required this.suggestedAction,
    required this.status,
    this.crmReferenceId,
    this.crmSyncStatus = 'NOT_SYNCED',
    this.fingerprint,
    this.recurringCount = 1,
    this.networkEventId,
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    return TicketModel(
      id: json['id'] as int,
      clientId: json['client_id'] as String,
      timestamp: json['timestamp'] as String,
      triggerReason: json['trigger_reason'] as String,
      telemetry: TelemetryData.fromJson(json['telemetry'] as Map<String, dynamic>),
      diagnostics: json['diagnostics'] != null
          ? DiagnosticData.fromJson(json['diagnostics'] as Map<String, dynamic>)
          : null,
      severity: json['severity'] as String,
      rootCauseCategory: json['root_cause_category'] as String,
      summary: json['summary'] as String,
      suggestedAction: json['suggested_action'] as String,
      status: json['status'] as String? ?? 'OPEN',
      crmReferenceId: json['crm_reference_id'] as String?,
      crmSyncStatus: json['crm_sync_status'] as String? ?? 'NOT_SYNCED',
      fingerprint: json['fingerprint'] as String?,
      recurringCount: json['recurring_count'] as int? ?? 1,
      networkEventId: json['network_event_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client_id': clientId,
      'timestamp': timestamp,
      'trigger_reason': triggerReason,
      'telemetry': telemetry.toJson(),
      'diagnostics': diagnostics?.toJson(),
      'severity': severity,
      'root_cause_category': rootCauseCategory,
      'summary': summary,
      'suggested_action': suggestedAction,
      'status': status,
      'crm_reference_id': crmReferenceId,
      'crm_sync_status': crmSyncStatus,
      'fingerprint': fingerprint,
      'recurring_count': recurringCount,
      'network_event_id': networkEventId,
    };
  }
}
