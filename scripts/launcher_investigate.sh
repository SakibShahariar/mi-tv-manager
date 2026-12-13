echo "===== ALL HOME ACTIVITIES ====="
cmd package query-activities --brief -a android.intent.action.MAIN -c android.intent.category.HOME

echo "===== HOME ROLE HOLDERS ====="
cmd role get-role-holders android.app.role.HOME 2>&1

echo "===== PROJECTIVY INSTALLED? ====="
echo -n "path="; pm path com.spocky.projengmenu; echo "(empty=not installed)"

echo "===== LAUNCHER PROCESSES ====="
for p in com.google.android.tvlauncher com.mitv.tvhome.atv com.google.android.tvrecommendations; do
    pid=$(pidof $p)
    echo "--- $p pid=$pid"
    if [ -n "$pid" ]; then
        grep -E "VmRSS|VmSwap" /proc/$pid/status
        set -- $(cat /proc/$pid/stat)
        echo "cpu_ticks utime=${14} stime=${15}"
    fi
done

echo "===== TVHOME PROCESS RECORD ====="
dumpsys activity processes 2>/dev/null | grep -A 12 "com.mitv.tvhome.atv" | head -n 40

echo "===== TVHOME TOP ACTIVITIES IN ITS PROCESS ====="
dumpsys activity activities 2>/dev/null | grep -B2 -A2 "mitv.tvhome" | head -n 40

echo "===== TVHOME PACKAGE FLAGS ====="
dumpsys package com.mitv.tvhome.atv 2>/dev/null | grep -E "flags=|pkgFlags=|privateFlags=|persistent|enabled=" | head -n 10
echo "--- tvlauncher flags ---"
dumpsys package com.google.android.tvlauncher 2>/dev/null | grep -E "flags=|pkgFlags=|persistent" | head -n 6

echo "===== ACCESSIBILITY SERVICES ENABLED ====="
echo -n "enabled_accessibility_services="; settings get secure enabled_accessibility_services
echo -n "accessibility_enabled="; settings get secure accessibility_enabled

echo "===== SCREENSAVER / DAYDREAM ====="
echo -n "screensaver_components="; settings get secure screensaver_components
echo -n "screensaver_enabled="; settings get secure screensaver_enabled
echo -n "dream_over_charging="; settings get secure dream_over_charging
echo -n "dream_over_battery="; settings get secure dream_over_battery
