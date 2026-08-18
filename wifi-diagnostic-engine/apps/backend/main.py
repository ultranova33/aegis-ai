from fastapi import FastAPI, WebSocket, WebSocketDisconnect, HTTPException, status, Body
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import StreamingResponse
from contextlib import asynccontextmanager
from typing import List, Dict, Any
from pydantic import BaseModel

from config import settings
from models import TicketCreateRequest, TicketResponse, FaultClassifyRequest
from services.db import init_db, create_ticket, get_all_tickets, get_ticket_by_id, update_ticket_status, get_avoidance_stats, record_ticket_avoidance
from services.ai_engine import analyze_telemetry
from services.fault_classifier import classify_fault
from services.websocket_manager import manager

class TicketUpdateRequest(BaseModel):
    ticket_id: int
    status: str

@asynccontextmanager
async def lifespan(app: FastAPI):
    init_db()
    print(f"[Backend Startup] SQLite DB initialized at {settings.DB_PATH}")
    yield

app = FastAPI(
    title="PS-S03: Wi-Fi Diagnostic & ISP Ticketing Engine",
    version="1.0.0",
    lifespan=lifespan
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
def root():
    return {
        "status": "online",
        "service": "Automated Wi-Fi Diagnostic & ISP Ticketing Engine",
        "port": settings.PORT
    }

@app.post("/api/v1/tickets/create", response_model=TicketResponse, status_code=status.HTTP_201_CREATED)
async def handle_create_ticket(payload: TicketCreateRequest):
    telemetry_dict = payload.telemetry.model_dump()
    diagnostics_dict = payload.diagnostics.model_dump() if payload.diagnostics else None

    # 1. Run Groq AI Engine Analysis
    ai_result = await analyze_telemetry(
        trigger_reason=payload.trigger_reason,
        telemetry=telemetry_dict,
        diagnostics=diagnostics_dict
    )

    # 2. Store ticket in SQLite Database
    created_ticket = create_ticket(
        client_id=payload.client_id,
        trigger_reason=payload.trigger_reason,
        telemetry=telemetry_dict,
        diagnostics=diagnostics_dict,
        ai_analysis=ai_result
    )

    # 3. Broadcast to all active WebSocket clients
    await manager.broadcast({
        "event": "TICKET_CREATED",
        "ticket": created_ticket
    })

    return created_ticket

@app.get("/api/v1/tickets/list", response_model=List[TicketResponse])
def handle_list_tickets():
    return get_all_tickets()

@app.post("/api/v1/tickets/update", response_model=TicketResponse)
async def handle_update_ticket(payload: TicketUpdateRequest):
    updated = update_ticket_status(payload.ticket_id, payload.status)
    if not updated:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Ticket not found"
        )
    
    # Broadcast ticket update to all active WebSocket clients
    await manager.broadcast({
        "event": "TICKET_UPDATED",
        "ticket": updated
    })

    # If ticket resolved or closed, record ticket avoidance metric and broadcast
    if payload.status.upper() in ["RESOLVED", "CLOSED"]:
        stats = record_ticket_avoidance()
        await manager.broadcast({
            "event": "AVOIDANCE_UPDATED",
            "stats": stats
        })
    
    return updated

@app.post("/api/v1/fault/classify")
def handle_classify_fault(payload: FaultClassifyRequest):
    telemetry_dict = payload.telemetry.model_dump()
    diagnostics_dict = payload.diagnostics.model_dump() if payload.diagnostics else None
    return classify_fault(telemetry_dict, diagnostics_dict)

@app.get("/api/v1/metrics/avoidance")
def handle_get_avoidance():
    return get_avoidance_stats()

@app.post("/api/v1/metrics/avoidance/record")
async def handle_record_avoidance():
    stats = record_ticket_avoidance()
    await manager.broadcast({
        "event": "AVOIDANCE_UPDATED",
        "stats": stats
    })
    return stats

@app.get("/api/v1/speedtest/download")
def speedtest_download(size: int = 5 * 1024 * 1024):
    def chunk_generator():
        chunk_size = 64 * 1024
        bytes_sent = 0
        dummy_chunk = b"\x00" * chunk_size
        while bytes_sent < size:
            to_send = min(chunk_size, size - bytes_sent)
            yield dummy_chunk[:to_send]
            bytes_sent += to_send
            
    return StreamingResponse(
        chunk_generator(),
        media_type="application/octet-stream"
    )

@app.post("/api/v1/speedtest/upload")
async def speedtest_upload(payload: bytes = Body(...)):
    return {"status": "ok", "bytes_received": len(payload)}

@app.websocket("/ws/tickets")
async def websocket_tickets_endpoint(websocket: WebSocket):
    await manager.connect(websocket)
    try:
        while True:
            _ = await websocket.receive_text()
    except WebSocketDisconnect:
        manager.disconnect(websocket)
    except Exception as e:
        print(f"[WebSocket Exception]: {e}")
        manager.disconnect(websocket)

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=settings.PORT, reload=True)

