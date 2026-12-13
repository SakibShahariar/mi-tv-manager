echo "===== TIME / UPTIME ====="
date; uptime
echo -n "resumed: "
dumpsys activity activities 2>/dev/null | grep -m1 mResumedActivity

echo "===== MEMORY ====="
grep -E "MemTotal|MemFree|MemAvailable|SwapTotal|SwapFree|Cached" /proc/meminfo

echo "===== STORAGE ====="
df -h /data

echo "===== ANIMATIONS ====="
echo "window=$(settings get global window_animation_scale) transition=$(settings get global transition_animation_scale) animator=$(settings get global animator_duration_scale) screen_off_ms=$(settings get system screen_off_timeout)"

echo "===== PSS KEY PROCESSES ====="
dumpsys meminfo 2>/dev/null | head -n 45 | grep -E "projengmenu|youtube|tvrecommendations|tvhome|smarttube|netflix|system \(|surfaceflinger" | head -n 15

echo "===== TOP PROCESSES (sample 2 of 2, 5s apart) ====="
top -b -n 2 -d 5 -m 15 | tail -n 19

echo "===== CPUINFO WINDOW ====="
dumpsys cpuinfo 2>/dev/null | head -n 20

echo "===== PACKAGES ====="
echo -n "total="; pm list packages | wc -l
echo -n "user="; pm list packages -3 | wc -l
echo "disabled:"; pm list packages -d
echo -n "clone pid="; pidof com.google.android.youtube.tv.morphe
echo -n "stock youtube pid="; pidof com.google.android.youtube.tv
echo "(empty pid = not running)"
