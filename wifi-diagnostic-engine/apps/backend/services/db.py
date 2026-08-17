import sqlite3
import json
from datetime import datetime, timezone
from typing import List, Dict, Any, Optional
from config import settings
import random

def get_connection():
    conn = sqlite3.connect(settings.DB_PATH)
    conn.row_factory = sqlite3.Row
    return conn

def init_db():
    with get_connection() as conn:
        cursor = conn.cursor()
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS tickets (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                client_id TEXT NOT NULL,
                timestamp TEXT NOT NULL,
                trigger_reason TEXT NOT NULL,
                telemetry_json TEXT NOT NULL,
                diagnostics_json TEXT,
                severity TEXT NOT NULL,
                root_cause_category TEXT NOT NULL,
                summary TEXT NOT NULL,
                suggested_action TEXT NOT NULL,
                status TEXT NOT NULL DEFAULT 'OPEN',
                crm_reference_id TEXT,
                crm_sync_status TEXT NOT NULL DEFAULT 'NOT_SYNCED'
            )
        """)
        conn.commit()
        
        # Ensure older tables get upgraded gracefully
        try:
            cursor.execute("ALTER TABLE tickets ADD COLUMN crm_reference_id TEXT")
            conn.commit()
        except sqlite3.OperationalError:
            pass
            
        try:
            cursor.execute("ALTER TABLE tickets ADD COLUMN crm_sync_status TEXT DEFAULT 'NOT_SYNCED'")
            conn.commit()
        except sqlite3.OperationalError:
            pass

        try:
            cursor.execute("ALTER TABLE tickets ADD COLUMN fingerprint TEXT")
            conn.commit()
        except sqlite3.OperationalError:
            pass

        try:
            cursor.execute("ALTER TABLE tickets ADD COLUMN recurring_count INTEGER DEFAULT 1")
            conn.commit()
        except sqlite3.OperationalError:
            pass

        try:
            cursor.execute("ALTER TABLE tickets ADD COLUMN network_event_id TEXT")
            conn.commit()
        except sqlite3.OperationalError:
            pass

        # Create avoidance_stats table
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS avoidance_stats (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                tickets_avoided INTEGER DEFAULT 0,
                remediation_attempts INTEGER DEFAULT 0,
                estimated_savings_inr INTEGER DEFAULT 0
            )
        """)
        cursor.execute("SELECT COUNT(*) FROM avoidance_stats")
        if cursor.fetchone()[0] == 0:
            cursor.execute("INSERT INTO avoidance_stats (tickets_avoided, remediation_attempts, estimated_savings_inr) VALUES (0, 0, 0)")
        conn.commit()

def record_ticket_avoidance():
    with get_connection() as conn:
        cursor = conn.cursor()
        cursor.execute("""
            UPDATE avoidance_stats
            SET tickets_avoided = tickets_avoided + 1,
                remediation_attempts = remediation_attempts + 1,
                estimated_savings_inr = estimated_savings_inr + 300
            WHERE id = 1
        """)
        conn.commit()
        return get_avoidance_stats()

def get_avoidance_stats() -> Dict[str, int]:
    with get_connection() as conn:
        cursor = conn.cursor()
        cursor.execute("SELECT tickets_avoided, remediation_attempts, estimated_savings_inr FROM avoidance_stats WHERE id = 1")
        row = cursor.fetchone()
        if row:
            return {
                "tickets_avoided": row["tickets_avoided"],
                "remediation_attempts": row["remediation_attempts"],
                "estimated_savings_inr": row["estimated_savings_inr"]
            }
        return {"tickets_avoided": 0, "remediation_attempts": 0, "estimated_savings_inr": 0}

def generate_fingerprint(root_cause_category: str, trigger_reason: str) -> str:
    cat = (root_cause_category or "").upper()
    trig = (trigger_reason or "").upper()
    if any(k in cat for k in ["WI-FI", "SIGNAL", "RF", "ATTENUATION"]) or "WIFI" in trig:
        return "FPR-WIFI-RF-001"
    elif any(k in cat for k in ["WAN", "ISP", "OUTAGE", "LOSS"]) or "LOSS" in trig or "LATENCY" in trig:
        return "FPR-WAN-OUTAGE-002"
    elif "DNS" in cat or "DNS" in trig:
        return "FPR-DNS-LATENCY-003"
    elif "BUFFERBLOAT" in cat or "BUFFERBLOAT" in trig:
        return "FPR-BUFFERBLOAT-004"
    elif "HTTP" in cat or "HTTP" in trig:
        return "FPR-HTTP-PROBE-005"
    return "FPR-GENERIC-DEGRADATION-000"

def create_ticket(
    client_id: str,
    trigger_reason: str,
    telemetry: Dict[str, Any],
    diagnostics: Optional[Dict[str, Any]],
    ai_analysis: Dict[str, Any]
) -> Dict[str, Any]:
    timestamp = datetime.now(timezone.utc).isoformat()
    telemetry_json = json.dumps(telemetry)
    diagnostics_json = json.dumps(diagnostics) if diagnostics else None

    severity = ai_analysis.get("severity", "MEDIUM")
    root_cause_category = ai_analysis.get("root_cause_category", "UNKNOWN")
    summary = ai_analysis.get("summary", "Automated telemetry alert generated.")
    suggested_action = ai_analysis.get("suggested_action", "Investigate local router and ISP connection.")
    status = "OPEN"
    
    # Mocking Ticketing CRM Sync (ServiceNow / Zendesk API integration)
    crm_reference_id = f"SNOW-INC-{random.randint(100000, 999999)}"
    crm_sync_status = "SYNCED"

    # Deterministic fingerprint generation
    fingerprint = generate_fingerprint(root_cause_category, trigger_reason)

    with get_connection() as conn:
        cursor = conn.cursor()

        # 1. Calculate recurring incident count for this specific client & fingerprint
        try:
            cursor.execute(
                "SELECT COUNT(*) FROM tickets WHERE client_id = ? AND fingerprint = ?",
                (client_id, fingerprint)
            )
            existing_client_count = cursor.fetchone()[0]
        except Exception:
            existing_client_count = 0
        recurring_count = existing_client_count + 1

        # 2. Correlate Network Event Group (identical fingerprint across subscribers)
        network_event_id = None
        try:
            cursor.execute(
                "SELECT network_event_id FROM tickets WHERE fingerprint = ? AND network_event_id IS NOT NULL ORDER BY id DESC LIMIT 1",
                (fingerprint,)
            )
            row_event = cursor.fetchone()
            if row_event and row_event["network_event_id"]:
                network_event_id = row_event["network_event_id"]
            else:
                cursor.execute(
                    "SELECT COUNT(*) FROM tickets WHERE fingerprint = ?",
                    (fingerprint,)
                )
                total_fp = cursor.fetchone()[0]
                if total_fp >= 1:
                    network_event_id = f"NE-{random.randint(100, 999)}"
                    cursor.execute(
                        "UPDATE tickets SET network_event_id = ? WHERE fingerprint = ? AND network_event_id IS NULL",
                        (network_event_id, fingerprint)
                    )
        except Exception:
            network_event_id = None

        cursor.execute("""
            INSERT INTO tickets (
                client_id, timestamp, trigger_reason, telemetry_json,
                diagnostics_json, severity, root_cause_category, summary,
                suggested_action, status, crm_reference_id, crm_sync_status,
                fingerprint, recurring_count, network_event_id
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """, (
            client_id, timestamp, trigger_reason, telemetry_json,
            diagnostics_json, severity, root_cause_category, summary,
            suggested_action, status, crm_reference_id, crm_sync_status,
            fingerprint, recurring_count, network_event_id
        ))
        ticket_id = cursor.lastrowid
        conn.commit()

    return {
        "id": ticket_id,
        "client_id": client_id,
        "timestamp": timestamp,
        "trigger_reason": trigger_reason,
        "telemetry": telemetry,
        "diagnostics": diagnostics,
        "severity": severity,
        "root_cause_category": root_cause_category,
        "summary": summary,
        "suggested_action": suggested_action,
        "status": status,
        "crm_reference_id": crm_reference_id,
        "crm_sync_status": crm_sync_status,
        "fingerprint": fingerprint,
        "recurring_count": recurring_count,
        "network_event_id": network_event_id
    }

def update_ticket_status(ticket_id: int, new_status: str) -> Optional[Dict[str, Any]]:
    with get_connection() as conn:
        cursor = conn.cursor()
        cursor.execute(
            "UPDATE tickets SET status = ? WHERE id = ?",
            (new_status, ticket_id)
        )
        conn.commit()
    return get_ticket_by_id(ticket_id)

def get_all_tickets() -> List[Dict[str, Any]]:
    with get_connection() as conn:
        cursor = conn.cursor()
        cursor.execute("SELECT * FROM tickets ORDER BY id DESC")
        rows = cursor.fetchall()
        
        tickets = []
        for row in rows:
            keys = row.keys()
            tickets.append({
                "id": row["id"],
                "client_id": row["client_id"],
                "timestamp": row["timestamp"],
                "trigger_reason": row["trigger_reason"],
                "telemetry": json.loads(row["telemetry_json"]) if row["telemetry_json"] else {},
                "diagnostics": json.loads(row["diagnostics_json"]) if row["diagnostics_json"] else None,
                "severity": row["severity"],
                "root_cause_category": row["root_cause_category"],
                "summary": row["summary"],
                "suggested_action": row["suggested_action"],
                "status": row["status"],
                "crm_reference_id": row["crm_reference_id"] if "crm_reference_id" in keys else None,
                "crm_sync_status": row["crm_sync_status"] if "crm_sync_status" in keys else "NOT_SYNCED",
                "fingerprint": row["fingerprint"] if "fingerprint" in keys and row["fingerprint"] else "FPR-GENERIC-DEGRADATION-000",
                "recurring_count": row["recurring_count"] if "recurring_count" in keys and row["recurring_count"] else 1,
                "network_event_id": row["network_event_id"] if "network_event_id" in keys else None
            })
        return tickets

def get_ticket_by_id(ticket_id: int) -> Optional[Dict[str, Any]]:
    with get_connection() as conn:
        cursor = conn.cursor()
        cursor.execute("SELECT * FROM tickets WHERE id = ?", (ticket_id,))
        row = cursor.fetchone()
        if not row:
            return None
        keys = row.keys()
        return {
            "id": row["id"],
            "client_id": row["client_id"],
            "timestamp": row["timestamp"],
            "trigger_reason": row["trigger_reason"],
            "telemetry": json.loads(row["telemetry_json"]) if row["telemetry_json"] else {},
            "diagnostics": json.loads(row["diagnostics_json"]) if row["diagnostics_json"] else None,
            "severity": row["severity"],
            "root_cause_category": row["root_cause_category"],
            "summary": row["summary"],
            "suggested_action": row["suggested_action"],
            "status": row["status"],
            "crm_reference_id": row["crm_reference_id"] if "crm_reference_id" in keys else None,
            "crm_sync_status": row["crm_sync_status"] if "crm_sync_status" in keys else "NOT_SYNCED",
            "fingerprint": row["fingerprint"] if "fingerprint" in keys and row["fingerprint"] else "FPR-GENERIC-DEGRADATION-000",
            "recurring_count": row["recurring_count"] if "recurring_count" in keys and row["recurring_count"] else 1,
            "network_event_id": row["network_event_id"] if "network_event_id" in keys else None
        }
