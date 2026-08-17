class TelemetryData {
  final int? rssiDbm;
  final int? snrDb;
  final int? channel;
  final String? bssid;
  final String? ssid;
  final double? pingAvgMs;
  final double? packetLossPct;
  final String? bufferbloatGrade;
  final List<String>? tracerouteHops;
  final double? downloadMbps;
  final double? uploadMbps;
  final String? gatewayIp;
  final List<String>? dnsServers;
  final double? dnsLookupTimeMs;
  final double? httpProbeSuccessRatePct;
  final String? frequencyBand;
  final String? deviceOs;
  final String? deviceModel;
  final List<String>? networkEvents;

  TelemetryData({
    this.rssiDbm,
    this.snrDb,
    this.channel,
    this.bssid,
    this.ssid,
    this.pingAvgMs,
    this.packetLossPct,
    this.bufferbloatGrade,
    this.tracerouteHops,
    this.downloadMbps,
    this.uploadMbps,
    this.gatewayIp,
    this.dnsServers,
    this.dnsLookupTimeMs,
    this.httpProbeSuccessRatePct,
    this.frequencyBand,
    this.deviceOs,
    this.deviceModel,
    this.networkEvents,
  });

  factory TelemetryData.fromJson(Map<String, dynamic> json) {
    return TelemetryData(
      rssiDbm: json['rssi_dbm'] as int?,
      snrDb: json['snr_db'] as int?,
      channel: json['channel'] as int?,
      bssid: json['bssid'] as String?,
      ssid: json['ssid'] as String?,
      pingAvgMs: (json['ping_avg_ms'] as num?)?.toDouble(),
      packetLossPct: (json['packet_loss_pct'] as num?)?.toDouble(),
      bufferbloatGrade: json['bufferbloat_grade'] as String?,
      tracerouteHops: (json['traceroute_hops'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
      downloadMbps: (json['download_mbps'] as num?)?.toDouble(),
      uploadMbps: (json['upload_mbps'] as num?)?.toDouble(),
      gatewayIp: json['gateway_ip'] as String?,
      dnsServers: (json['dns_servers'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
      dnsLookupTimeMs: (json['dns_lookup_time_ms'] as num?)?.toDouble(),
      httpProbeSuccessRatePct: (json['http_probe_success_rate_pct'] as num?)?.toDouble(),
      frequencyBand: json['frequency_band'] as String?,
      deviceOs: json['device_os'] as String?,
      deviceModel: json['device_model'] as String?,
      networkEvents: (json['network_events'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rssi_dbm': rssiDbm,
      'snr_db': snrDb,
      'channel': channel,
      'bssid': bssid,
      'ssid': ssid,
      'ping_avg_ms': pingAvgMs,
      'packet_loss_pct': packetLossPct,
      'bufferbloat_grade': bufferbloatGrade,
      'traceroute_hops': tracerouteHops,
      'download_mbps': downloadMbps,
      'upload_mbps': uploadMbps,
      'gateway_ip': gatewayIp,
      'dns_servers': dnsServers,
      'dns_lookup_time_ms': dnsLookupTimeMs,
      'http_probe_success_rate_pct': httpProbeSuccessRatePct,
      'frequency_band': frequencyBand,
      'device_os': deviceOs,
      'device_model': deviceModel,
      'network_events': networkEvents,
    };
  }

  TelemetryData copyWith({
    int? rssiDbm,
    int? snrDb,
    int? channel,
    String? bssid,
    String? ssid,
    double? pingAvgMs,
    double? packetLossPct,
    String? bufferbloatGrade,
    List<String>? tracerouteHops,
    double? downloadMbps,
    double? uploadMbps,
    String? gatewayIp,
    List<String>? dnsServers,
    double? dnsLookupTimeMs,
    double? httpProbeSuccessRatePct,
    String? frequencyBand,
    String? deviceOs,
    String? deviceModel,
    List<String>? networkEvents,
  }) {
    return TelemetryData(
      rssiDbm: rssiDbm ?? this.rssiDbm,
      snrDb: snrDb ?? this.snrDb,
      channel: channel ?? this.channel,
      bssid: bssid ?? this.bssid,
      ssid: ssid ?? this.ssid,
      pingAvgMs: pingAvgMs ?? this.pingAvgMs,
      packetLossPct: packetLossPct ?? this.packetLossPct,
      bufferbloatGrade: bufferbloatGrade ?? this.bufferbloatGrade,
      tracerouteHops: tracerouteHops ?? this.tracerouteHops,
      downloadMbps: downloadMbps ?? this.downloadMbps,
      uploadMbps: uploadMbps ?? this.uploadMbps,
      gatewayIp: gatewayIp ?? this.gatewayIp,
      dnsServers: dnsServers ?? this.dnsServers,
      dnsLookupTimeMs: dnsLookupTimeMs ?? this.dnsLookupTimeMs,
      httpProbeSuccessRatePct: httpProbeSuccessRatePct ?? this.httpProbeSuccessRatePct,
      frequencyBand: frequencyBand ?? this.frequencyBand,
      deviceOs: deviceOs ?? this.deviceOs,
      deviceModel: deviceModel ?? this.deviceModel,
      networkEvents: networkEvents ?? this.networkEvents,
    );
  }
}

class DiagnosticData {
  final double? latencyJitterMs;
  final double? dnsResolutionMs;
  final String? interfaceName;
  final double? gatewayPingMs;
  final String? publicIp;
  final String? additionalNotes;

  DiagnosticData({
    this.latencyJitterMs,
    this.dnsResolutionMs,
    this.interfaceName,
    this.gatewayPingMs,
    this.publicIp,
    this.additionalNotes,
  });

  factory DiagnosticData.fromJson(Map<String, dynamic> json) {
    return DiagnosticData(
      latencyJitterMs: (json['latency_jitter_ms'] as num?)?.toDouble(),
      dnsResolutionMs: (json['dns_resolution_ms'] as num?)?.toDouble(),
      interfaceName: json['interface_name'] as String?,
      gatewayPingMs: (json['gateway_ping_ms'] as num?)?.toDouble(),
      publicIp: json['public_ip'] as String?,
      additionalNotes: json['additional_notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latency_jitter_ms': latencyJitterMs,
      'dns_resolution_ms': dnsResolutionMs,
      'interface_name': interfaceName,
      'gateway_ping_ms': gatewayPingMs,
      'public_ip': publicIp,
      'additional_notes': additionalNotes,
    };
  }
}
