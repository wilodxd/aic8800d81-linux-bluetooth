#!/bin/bash
# Patches the radxa-pkg/aic8800 aic_btusb driver to register as a normal
# Linux hci0 Bluetooth device (BlueZ) instead of the Android-only
# /dev/aicbt_dev character device it ships with by default.
#
# Usage: bash apply-bluez-patch.sh /path/to/aic8800/src/USB/driver_fw/drivers/aic_btusb/aic_btusb.h
set -e

TARGET="${1:?Usage: apply-bluez-patch.sh /path/to/aic_btusb.h}"

if ! grep -q '#define CONFIG_BLUEDROID        1 /\* bleuz 0, bluedroid 1, lbh 2 \*/' "$TARGET"; then
    echo "Pattern not found — the driver source may have changed upstream."
    echo "Open $TARGET manually and change the FIRST"
    echo '  #define CONFIG_BLUEDROID        1 /* bleuz 0, bluedroid 1, lbh 2 */'
    echo "(the one inside '#ifdef CONFIG_PLATFORM_UBUNTU') to:"
    echo '  #define CONFIG_BLUEDROID        0 /* bleuz 0, bluedroid 1, lbh 2 */'
    exit 1
fi

# Only patch the first occurrence (the CONFIG_PLATFORM_UBUNTU branch)
sed -i '0,/#define CONFIG_BLUEDROID        1 \/\* bleuz 0, bluedroid 1, lbh 2 \*\//s//#define CONFIG_BLUEDROID        0 \/* bleuz 0, bluedroid 1, lbh 2 *\//' "$TARGET"

echo "Patched. CONFIG_BLUEDROID is now 0 (BlueZ mode) in $TARGET"
