#!/bin/bash
# Sends the vendor SCSI mode-switch command to an AIC8800 dongle stuck in
# fake CD-ROM mode (1111:1111), so it re-enumerates as a69c:8d81 (WiFi/BT mode).
#
# Command source: https://github.com/olamellberg/AIC8800D80
#
# Usage: sudo bash aic8800-modeswitch.sh
set -e

SG=""
for s in /sys/class/scsi_generic/sg*; do
    model=$(cat "$s/device/model" 2>/dev/null || true)
    if echo "$model" | grep -qi "WIFI\|LGX"; then
        SG="/dev/$(basename "$s")"
    fi
done

if [ -z "$SG" ]; then
    echo "ERROR: dongle not found as a mass-storage device."
    echo "Unplug and replug the dongle, then re-run this script."
    exit 1
fi

echo "Dongle found at $SG, sending mode-switch command..."
sg_raw "$SG" fd 00 00 00 00 00 00 00 00 00 00 00 00 00 00 f2

sleep 4
echo "Done. Checking new USB ID:"
lsusb | grep -i "a69c" || echo "Not yet visible — give it a few more seconds and check 'lsusb' again."
