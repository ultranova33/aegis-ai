from pydantic import BaseModel, Field
from typing import Optional, List, Dict, Any

class TelemetryData(BaseModel):
    rssi_dbm: Optional[int] = Field(None, description="Signal strength in dBm")
    snr_db: Optional[int] = Field(None, description="Signal-to-Noise ratio in dB")
    channel: Optional[int] = Field(None, description="Wi-Fi channel")
    bssid: Optional[str] = Field(None, description="AP MAC address")
    ssid: Optional[str] = Field(None, description="Wi-Fi network name")
    ping_avg_ms: Optional[float] = Field(None, description="Average ping in milliseconds")
    packet_loss_pct: Optional[float] = Field(None, description="Packet loss percentage")
    bufferbloat_grade: Optional[str] = Field(None, description="Bufferbloat grade (A+, A, B, C, D, F)")
    traceroute_hops: Optional[List[str]] = Field(default_factory=list, description="List of traceroute hop IPs/latencies")
    download_mbps: Optional[float] = Field(None, description="Download speed in Mbps")
    upload_mbps: Optional[float] = Field(None, description="Upload speed in Mbps")
    gateway_ip: Optional[str] = Field(None, description="Default Gateway IP")
    dns_servers: Optional[List[str]] = Field(default_factory=list, description="Configured DNS servers")
    dns_lookup_time_ms: Optional[float] = Field(None, description="Background DNS resolution time in ms")
    http_probe_success_rate_pct: Optional[float] = Field(None, description="Background HTTP probe success rate percentage")
    frequency_band: Optional[str] = Field(None, description="Frequency band (e.g., 2.4 GHz, 5 GHz)")
    device_os: Optional[str] = Field(None, description="Device Operating System")
    device_model: Optional[str] = Field(None, description="Device Hardware Model")
    network_events: Optional[List[str]] = Field(default_factory=list, description="Recent OS network connectivity events")

class DiagnosticData(BaseModel):
    latency_jitter_ms: Optional[float] = Field(None, description="Jitter in milliseconds")
    dns_resolution_ms: Optional[float] = Field(None, description="DNS lookup time in milliseconds")
    interface_name: Optional[str] = Field(None, description="Network Interface Name")
    gateway_ping_ms: Optional[float] = Field(None, description="Gateway response time in ms")
    public_ip: Optional[str] = Field(None, description="Public IP address")
    additional_notes: Optional[str] = Field(None, description="Additional diagnostic context")

class TicketCreateRequest(BaseModel):
    client_id: str = Field(..., description="Unique client identifier")
    trigger_reason: str = Field(..., description="Reason for ticket creation (e.g., HIGH_PACKET_LOSS)")
    telemetry: TelemetryData
    diagnostics: Optional[DiagnosticData] = None

class FaultClassifyRequest(BaseModel):
    telemetry: TelemetryData
    diagnostics: Optional[DiagnosticData] = None


class AIAnalysisResult(BaseModel):
    severity: str = Field(..., description="CRITICAL | HIGH | MEDIUM | LOW")
    root_cause_category: str = Field(..., description="Category of the root cause")
    summary: str = Field(..., description="Max 2 sentence executive summary")
    suggested_action: str = Field(..., description="Recommended action for client or ISP")

class TicketResponse(BaseModel):
    id: int
    client_id: str
    timestamp: str
    trigger_reason: str
    telemetry: TelemetryData
    diagnostics: Optional[DiagnosticData] = None
    severity: str
    root_cause_category: str
    summary: str
    suggested_action: str
    status: str = "OPEN"
    crm_reference_id: Optional[str] = Field(None, description="ServiceNow/Zendesk Ticket ID")
    crm_sync_status: Optional[str] = Field("NOT_SYNCED", description="Ticketing CRM sync status (SYNCED, NOT_SYNCED)")
    fingerprint: Optional[str] = Field(None, description="Deterministic incident fingerprint code")
    recurring_count: Optional[int] = Field(1, description="Number of recurring occurrences")
    network_event_id: Optional[str] = Field(None, description="Correlated Network Event Group ID (e.g. NE-842)")

