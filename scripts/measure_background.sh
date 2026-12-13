for p in com.google.android.tvrecommendations com.miui.tv.analytics com.xiaomi.mitv.updateservice com.xiaomi.mitv.tvmanager:centralservice com.google.android.tvlauncher com.mitv.tvhome.atv; do
    echo "--- $p ---"
    pid=$(pidof $p)
    echo "pid=$pid"
    if [ -n "$pid" ]; then
        set -- $(cat /proc/$pid/stat)
        echo "cpu_ticks utime=${14} stime=${15} total_sec=$((${14}/100 + ${15}/100))"
        grep -E "VmRSS|VmSwap" /proc/$pid/status
        dumpsys meminfo $pid 2>/dev/null | grep -E "TOTAL PSS|TOTAL RSS" | head -n 4
    else
        echo "process not running"
    fi
done

echo "===== CPUINFO WINDOW ====="
dumpsys cpuinfo 2>/dev/null | head -n 35

echo "===== LAUNCHER DEPENDENCY REFS: recommendations ====="
dumpsys package com.google.android.tvlauncher 2>/dev/null | grep -i -m 15 recommendation
dumpsys package com.mitv.tvhome.atv 2>/dev/null | grep -i -m 10 recommendation

echo "===== RECOMMENDATIONS: notification listener / services ====="
dumpsys package com.google.android.tvrecommendations 2>/dev/null | grep -E "NotificationListenerService|WatchNext|TvContract|android.media.tv" | head -n 15
