import json
from typing import Dict, Any, Optional
from groq import AsyncGroq
from config import settings

SYSTEM_PROMPT = """You are an expert Network Operations Center (NOC) and Wi-Fi Diagnostic AI Engineer.
Analyze the provided network telemetry (including background DNS latency, HTTP success rates, wireless bands, device specifications, and OS network events) and diagnostic metrics to determine the exact root cause of connection degradation or failure.

Respond STRICTLY in valid JSON with the following format and no external markdown:
{
  "severity": "CRITICAL" | "HIGH" | "MEDIUM" | "LOW",
  "root_cause_category": "Short Category Name (e.g. WI-FI CONGESTION, ISP OUTAGE, BUFFERBLOAT, SIGNAL ATTENUATION, DNS FAILURE, HTTP PROBE FAILURE)",
  "summary": "Max 2 sentences summarizing the precise root cause, referencing specific hardware/metrics if applicable.",
  "suggested_action": "Actionable step for the user, router configuration, or ISP network engineer."
}
"""

async def analyze_telemetry(trigger_reason: str, telemetry: Dict[str, Any], diagnostics: Optional[Dict[str, Any]] = None) -> Dict[str, Any]:
    if not settings.GROQ_API_KEY:
        return _heuristic_fallback(trigger_reason, telemetry)

    try:
        client = AsyncGroq(api_key=settings.GROQ_API_KEY)
        payload_str = json.dumps({
            "trigger_reason": trigger_reason,
            "telemetry": telemetry,
            "diagnostics": diagnostics or {}
        })

        response = await client.chat.completions.create(
            messages=[
                {"role": "system", "content": SYSTEM_PROMPT},
                {"role": "user", "content": payload_str}
            ],
            model=settings.MODEL_NAME,
            temperature=0.1,
            response_format={"type": "json_object"}
        )

        content = response.choices[0].message.content
        parsed = json.loads(content)
        
        return {
            "severity": parsed.get("severity", "MEDIUM").upper(),
            "root_cause_category": parsed.get("root_cause_category", "NETWORK_DEGRADATION").upper(),
            "summary": parsed.get("summary", "Telemetry analysis completed."),
            "suggested_action": parsed.get("suggested_action", "Check gateway settings and ISP link.")
        }
    except Exception as exc:
        print(f"[Groq AI Engine Error]: {exc}")
        return _heuristic_fallback(trigger_reason, telemetry)

def _heuristic_fallback(trigger_reason: str, telemetry: Dict[str, Any]) -> Dict[str, Any]:
    rssi = telemetry.get("rssi_dbm", -70)
    packet_loss = telemetry.get("packet_loss_pct", 0)
    ping = telemetry.get("ping_avg_ms", 30)
    bufferbloat = telemetry.get("bufferbloat_grade", "A")
    dns_time = telemetry.get("dns_lookup_time_ms", 50)
    http_rate = telemetry.get("http_probe_success_rate_pct", 100)
    band = telemetry.get("frequency_band", "5 GHz")

    if packet_loss > 15 or ping > 200:
        return {
            "severity": "CRITICAL",
            "root_cause_category": "ISP OUTAGE / SEVERE LOSS",
            "summary": f"High packet loss ({packet_loss}%) and latency ({ping}ms) detected.",
            "suggested_action": "Contact ISP NOC to verify local node status and upstream link."
        }
    elif http_rate < 50:
        return {
            "severity": "CRITICAL",
            "root_cause_category": "HTTP PROBE FAILURE",
            "summary": f"Severe HTTP connectivity failure detected (Success Rate: {http_rate}%). Gateway or upstream firewall may be dropping traffic.",
            "suggested_action": "Inspect router WAN interface, default routes, or check for captive portal login."
        }
    elif dns_time > 250:
        return {
            "severity": "HIGH",
            "root_cause_category": "DNS RESOLUTION FAILURE",
            "summary": f"DNS lookup is extremely slow ({dns_time}ms) or failing, causing high browsing latency.",
            "suggested_action": "Configure alternative DNS servers like Cloudflare (1.1.1.1) or Google DNS (8.8.8.8) in router settings."
        }
    elif rssi < -80:
        band_advice = " Switch to the 2.4GHz band for better range." if band == "5 GHz" else ""
        return {
            "severity": "HIGH",
            "root_cause_category": "SIGNAL ATTENUATION",
            "summary": f"Very weak Wi-Fi signal strength ({rssi} dBm) on {band} band causing packet instability.",
            "suggested_action": f"Move closer to access point.{band_advice}"
        }
    elif bufferbloat in ["D", "F"]:
        return {
            "severity": "MEDIUM",
            "root_cause_category": "BUFFERBLOAT",
            "summary": f"Bufferbloat grade {bufferbloat} indicates queue saturation under load.",
            "suggested_action": "Enable SQM (Smart Queue Management) on the router."
        }
    else:
        return {
            "severity": "LOW",
            "root_cause_category": "GENERAL DEGRADATION",
            "summary": f"Trigger reason '{trigger_reason}' evaluated with minor metrics drift.",
            "suggested_action": "Monitor network stability over next 15 minutes."
        }
