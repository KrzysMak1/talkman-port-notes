#!/usr/bin/env python3
"""Connect the saved Lumia network via normal Settings UI, then test real HTTPS."""
from pathlib import Path
import argparse
import datetime
import json
import re
import subprocess
import time
import xml.etree.ElementTree as ET

parser = argparse.ArgumentParser()
parser.add_argument("label")
parser.add_argument("band", choices=["24", "5"])
args = parser.parse_args()
root = Path(__file__).resolve().parent
private = root / "private"
ssid = json.loads((private / "ap-before.json").read_text())["ssid"]
client = "<SERIAL>"

def adb(command, timeout=30):
    result = subprocess.run(["adb", "-s", client, "shell", command],
                            capture_output=True, text=True, timeout=timeout)
    if result.returncode:
        raise RuntimeError(result.stderr or result.stdout)
    return result.stdout

def associated(status):
    return ssid in status and "COMPLETED" in status

def tap(node):
    values = list(map(int, re.findall(r"\d+", node.attrib["bounds"])))
    adb(f"input tap {(values[0]+values[2])//2} {(values[1]+values[3])//2}")

def ui():
    adb("uiautomator dump /data/local/tmp/hotspot-client-ui.xml")
    content = adb("cat /data/local/tmp/hotspot-client-ui.xml")
    (private / f"{args.label}-client-ui.xml").write_text(content)
    return ET.fromstring(content)

status = adb("cmd wifi status")
if not associated(status):
    adb("input keyevent KEYCODE_WAKEUP; am start -a android.settings.WIFI_SETTINGS")
    for attempt in range(4):
        nodes = ui()
        candidates = [node for node in nodes.iter("node")
                      if ssid in (node.get("text", "") + " " + node.get("content-desc", ""))
                      and node.get("clickable") == "true"]
        if candidates:
            tap(candidates[0])
            break
        time.sleep(1)
    else:
        raise RuntimeError("Hotspot row not visible; inspect screen/lock before further actions")
    time.sleep(1)
    status = adb("cmd wifi status")
    if not associated(status):
        nodes = ui()
        buttons = [node for node in nodes.iter("node")
                   if node.get("text") in ("Połącz", "Connect") and node.get("enabled") == "true"]
        if buttons:
            tap(buttons[0])

for attempt in range(25):
    status = adb("cmd wifi status")
    if associated(status):
        break
    time.sleep(1)
else:
    raise RuntimeError("Client did not associate with Lumia hotspot")
(private / f"{args.label}-client-status.txt").write_text(status)
frequency = int(re.search(r"Frequency: (\d+)MHz", status).group(1))
assert (2400 <= frequency < 2500) if args.band == "24" else (5000 <= frequency < 6000)
mobile = adb('dumpsys telephony.registry | grep -E "mUserMobileDataState=|mDataConnectionState="')
(private / f"{args.label}-client-data-state.txt").write_text(mobile)
states = re.findall(r"mUserMobileDataState= (\w+)", mobile)
assert states and all(state == "false" for state in states), "Client mobile data must be disabled"
output = adb("CLASSPATH=/data/local/tmp/hotspot-tool.jar app_process /system/bin HotspotTool probe", timeout=40)
network = json.loads(output)
(private / f"{args.label}-client-internet.json").write_text(output)
assert network["wifi"] and not network["cellular"]
codes = [item.get("status") for item in network["requests"]]
assert codes == [204, 200], codes
proof = {"utc": datetime.datetime.now(datetime.timezone.utc).isoformat(),
         "client": client, "band": args.band, "frequency_MHz": frequency,
         "hotspot_SSID_verified": True, "mobile_data_disabled": True,
         "transport_wifi": network["wifi"], "transport_cellular": network["cellular"],
         "validated": network["validated"], "HTTPS_statuses": codes, "result": "PASS"}
(root / f"{args.label}-result.json").write_text(json.dumps(proof, indent=2) + "\n")
print(json.dumps(proof, indent=2))
