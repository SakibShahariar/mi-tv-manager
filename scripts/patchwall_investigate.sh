echo "===== PROCESSES ====="
for p in com.mitv.tvhome.atv com.mitv.tvhome.michannel mitv.service; do
    pid=$(pidof $p)
    echo "--- $p pid=$pid"
    if [ -n "$pid" ]; then
        grep -E "VmRSS|VmSwap" /proc/$pid/status
        set -- $(cat /proc/$pid/stat)
        echo "cpu_ticks utime=${14} stime=${15}"
    fi
done
dumpsys meminfo 2>/dev/null | head -n 45 | grep -E "tvhome|michannel|mitv.service"

echo "===== TVHOME PACKAGE SUMMARY ====="
pm path com.mitv.tvhome.atv
dumpsys package com.mitv.tvhome.atv 2>/dev/null | grep -E "versionName=|pkgFlags=|User 0: ceData" | head -n 5

echo "===== TVHOME BOOT / PATCHWALL REFS IN OWN PACKAGE ====="
dumpsys package com.mitv.tvhome.atv 2>/dev/null | grep -i -E "BOOT_COMPLETED|PatchWallActivity|InitializeChannels" | head -n 15

echo "===== PATCHWALL REFS IN OTHER PACKAGES ====="
for p in mitv.service com.xiaomi.mitv.tvmanager com.android.tv.settings com.google.android.katniss; do
    echo "--- $p"
    dumpsys package $p 2>/dev/null | grep -i -m 8 "patchwall"
done

echo "===== MICHANNEL PACKAGE ====="
pm path com.mitv.tvhome.michannel
dumpsys package com.mitv.tvhome.michannel 2>/dev/null | grep -E "versionName=|pkgFlags=|User 0: ceData" | head -n 5

echo "===== MITV.SERVICE PACKAGE ====="
pm path mitv.service
dumpsys package mitv.service 2>/dev/null | grep -E "versionName=|pkgFlags=|User 0: ceData" | head -n 5
dumpsys package mitv.service 2>/dev/null | grep -i -m 10 -E "Service|Receiver" | head -n 10

echo "===== PATCHWALL TASK STATE ====="
dumpsys activity activities 2>/dev/null | grep -B1 -A3 "PatchWall" | head -n 30

echo "===== TVHOME CONTENT PROVIDERS ====="
dumpsys package com.mitv.tvhome.atv 2>/dev/null | grep -A1 "Registered ContentProviders" | head -n 5
dumpsys package com.mitv.tvhome.atv 2>/dev/null | grep -E "Provider\{" | head -n 12
