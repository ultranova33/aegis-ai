import subprocess
import httpx
import asyncio
import time
import re

async def get_wifi_status():
    status = {
        "ssid": "Unknown",
        "signal_dbm": -100,
        "channel": 1,
        "band": "Unknown"
    }
    try:
        # Run netsh command for Windows
        result = subprocess.run(["netsh", "wlan", "show", "interfaces"], capture_output=True, text=True, check=True)
        output = result.stdout

        ssid_match = re.search(r"^\s*SSID\s*:\s*(.*)$", output, re.MULTILINE)
        if ssid_match:
            status["ssid"] = ssid_match.group(1).strip()
            
        signal_match = re.search(r"^\s*Signal\s*:\s*(\d+)%", output, re.MULTILINE)
        if signal_match:
            signal_percent = int(signal_match.group(1))
            # Approximate conversion from signal % to dBm
            status["signal_dbm"] = (signal_percent / 2) - 100

        channel_match = re.search(r"^\s*Channel\s*:\s*(\d+)", output, re.MULTILINE)
        if channel_match:
            status["channel"] = int(channel_match.group(1))
            
        # Basic heuristic for band
        status["band"] = "5 GHz" if status["channel"] > 14 else "2.4 GHz"

    except Exception as e:
        print(f"Error getting wifi status: {e}")

    return status

async def measure_latency(target="http://1.1.1.1", count=10):
    latencies = []
    dropped = 0
    
    async with httpx.AsyncClient(timeout=2.0) as client:
        for _ in range(count):
            start = time.perf_counter()
            try:
                await client.head(target)
                rtt = (time.perf_counter() - start) * 1000
                latencies.append(rtt)
            except Exception:
                dropped += 1
                
    if latencies:
        mean_latency = sum(latencies) / len(latencies)
    else:
        mean_latency = 999.0
        
    packet_loss = (dropped / count) * 100
    return mean_latency, packet_loss

async def measure_throughput_and_bufferbloat():
    download_url = "https://speed.cloudflare.com/__down?bytes=25000000"
    upload_url = "https://speed.cloudflare.com/__up"
    
    unloaded_latency, _ = await measure_latency(count=5)
    
    is_testing = True
    loaded_latencies = []
    
    async def ping_loop():
        async with httpx.AsyncClient(timeout=2.0) as client:
            while is_testing:
                start = time.perf_counter()
                try:
                    await client.head("http://1.1.1.1")
                    rtt = (time.perf_counter() - start) * 1000
                    loaded_latencies.append(rtt)
                except Exception:
                    pass
                await asyncio.sleep(0.5)

    ping_task = asyncio.create_task(ping_loop())
    
    download_mbps = 0.0
    upload_mbps = 0.0
    
    async with httpx.AsyncClient(timeout=30.0) as client:
        # Download
        start = time.perf_counter()
        try:
            resp = await client.get(download_url)
            duration = time.perf_counter() - start
            bytes_dl = len(resp.content)
            download_mbps = (bytes_dl * 8 / 1_000_000) / duration
        except Exception as e:
            print(f"Download test failed: {e}")
            
        # Upload
        payload = b"0" * (5 * 1024 * 1024)
        start = time.perf_counter()
        try:
            resp = await client.post(upload_url, content=payload)
            duration = time.perf_counter() - start
            upload_mbps = (len(payload) * 8 / 1_000_000) / duration
        except Exception as e:
            print(f"Upload test failed: {e}")
            
    is_testing = False
    await ping_task
    
    loaded_latency = sum(loaded_latencies) / len(loaded_latencies) if loaded_latencies else unloaded_latency
    
    delta = loaded_latency - unloaded_latency
    if delta <= 15:
        grade = "A+"
    elif delta <= 40:
        grade = "B"
    elif delta <= 100:
        grade = "C"
    else:
        grade = "F"
        
    return {
        "download_mbps": round(download_mbps, 1),
        "upload_mbps": round(upload_mbps, 1),
        "unloaded_rtt_ms": round(unloaded_latency, 1),
        "loaded_rtt_ms": round(loaded_latency, 1),
        "bufferbloat_grade": grade
    }

async def run_full_diagnostic():
    wifi_task = get_wifi_status()
    latency_task = measure_latency()
    throughput_task = measure_throughput_and_bufferbloat()
    
    wifi_res, (lat_ms, loss_pct), throughput_res = await asyncio.gather(
        wifi_task, latency_task, throughput_task
    )
    
    return {
        "ssid": wifi_res["ssid"],
        "signal_dbm": wifi_res["signal_dbm"],
        "channel": wifi_res["channel"],
        "band": wifi_res["band"],
        "latency_ms": round(lat_ms, 1),
        "packet_loss_pct": round(loss_pct, 1),
        "download_mbps": throughput_res["download_mbps"],
        "upload_mbps": throughput_res["upload_mbps"],
        "bufferbloat_grade": throughput_res["bufferbloat_grade"],
        "unloaded_rtt_ms": throughput_res["unloaded_rtt_ms"],
        "loaded_rtt_ms": throughput_res["loaded_rtt_ms"]
    }
