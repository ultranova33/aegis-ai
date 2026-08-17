from typing import Dict, Any, Optional, List

def classify_fault(telemetry: Dict[str, Any], diagnostics: Optional[Dict[str, Any]] = None) -> Dict[str, Any]:
    rssi = telemetry.get("rssi_dbm") or -68
    snr = telemetry.get("snr_db") or 28
    ping = telemetry.get("ping_avg_ms") or 20.0
    loss = telemetry.get("packet_loss_pct") or 0.0
    dns_ms = telemetry.get("dns_lookup_time_ms") or 25.0
    bufferbloat = (telemetry.get("bufferbloat_grade") or "A").upper()
    freq_band = telemetry.get("frequency_band") or "5 GHz"
    
    if diagnostics:
        if diagnostics.get("dns_resolution_ms"):
            dns_ms = diagnostics["dns_resolution_ms"]

    evidence: List[str] = []
    
    # 1. Local Wi-Fi RF Degradation
    if rssi < -72 or snr < 20 or loss > 4.0:
        evidence.append(f"Weak signal (RSSI: {rssi} dBm, target >= -65 dBm)")
        evidence.append(f"Signal-to-Noise Ratio: {snr} dB (target >= 25 dB)")
        if loss > 0:
            evidence.append(f"Packet loss detected: {loss}%")
        
        return {
            "fault": "LOCAL_WIFI",
            "confidence": 92,
            "can_remediate_locally": True,
            "evidence": evidence,
            "guided_action": "Move closer to your Wi-Fi router or switch your device from 2.4 GHz to the 5 GHz Wi-Fi band.",
            "action_button": "Switch to 5 GHz / Move Closer"
        }
        
    # 2. DNS Resolver Degradation
    if dns_ms > 150.0:
        evidence.append(f"DNS Resolution Latency: {dns_ms:.1f} ms (normal < 45 ms)")
        evidence.append("Local Gateway reachable, but domain lookup stalled")
        
        return {
            "fault": "DNS",
            "confidence": 88,
            "can_remediate_locally": True,
            "evidence": evidence,
            "guided_action": "Flush your local DNS resolver cache or switch your primary DNS server to 8.8.8.8 (Google DNS).",
            "action_button": "Flush Local DNS Cache"
        }
        
    # 3. Bufferbloat / Queue Congestion
    if bufferbloat in ["D", "F"]:
        evidence.append(f"Bufferbloat Grade: {bufferbloat} (High latency under load)")
        evidence.append(f"Loaded ping latency spiked over baseline ({ping:.1f} ms)")
        
        return {
            "fault": "BUFFERBLOAT",
            "confidence": 90,
            "can_remediate_locally": True,
            "evidence": evidence,
            "guided_action": "Enable Smart Queue Management (SQM) on your router or restrict active background uploads.",
            "action_button": "Apply SQM / Pause Uploads"
        }

    # 4. WAN / ISP Link Degradation
    if ping > 120.0 or loss > 8.0:
        evidence.append(f"High WAN Latency: {ping:.1f} ms")
        evidence.append(f"ISP Backhaul Loss: {loss}%")
        evidence.append("Local Wi-Fi signal & DNS resolution are healthy")
        
        return {
            "fault": "WAN",
            "confidence": 95,
            "can_remediate_locally": False,
            "evidence": evidence,
            "guided_action": "ISP optical node or backhaul degradation detected. Automatic ISP ticket creation required.",
            "action_button": "Escalate to ISP NOC"
        }

    # 5. Fallback Default
    evidence.append("General connection anomaly detected beyond local network boundary")
    return {
        "fault": "INTERNET_REACHABILITY",
        "confidence": 80,
        "can_remediate_locally": False,
        "evidence": evidence,
        "guided_action": "External gateway unreachable. Escalate incident to ISP.",
        "action_button": "File ISP Support Ticket"
    }
