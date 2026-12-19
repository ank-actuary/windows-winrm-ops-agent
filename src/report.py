"""Turn health.ps1 JSON into a markdown table with threshold flags."""
import json, sys
from pathlib import Path

def flags(h):
    f = []
    f += [f"disk {d['drive']} {d['free_pct']}% free" for d in h["disks"] if d["free_pct"] < 15]
    if h["mem_used_pct"] > 90: f.append(f"memory {h['mem_used_pct']}%")
    if h["pending_reboot"]: f.append("pending reboot")
    if h["uptime_days"] > 60: f.append(f"uptime {h['uptime_days']}d")
    f += [f"service {s} stopped" for s in h["stopped_auto_services"]]
    return f

def main(path):
    data = json.loads(Path(path).read_text())
    print("| Host | Mem % | Uptime d | Status |\n|---|---|---|---|")
    for h in data:
        fl = flags(h)
        print(f"| {h['host']} | {h['mem_used_pct']} | {h['uptime_days']} | {'OK' if not fl else '; '.join(fl)} |")

if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent / "data" / "health.sample.json")
