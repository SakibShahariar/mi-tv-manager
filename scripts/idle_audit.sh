input keyevent 3
sleep 20
echo "===== TIME / UPTIME ====="
date; uptime
echo -n "resumed: "
dumpsys activity activities 2>/dev/null | grep -m1 mResumedActivity

echo "===== MEMORY ====="
grep -E "MemTotal|MemAvailable|SwapTotal|SwapFree" /proc/meminfo

echo "===== PSS RANKED (top 40) ====="
dumpsys meminfo 2>/dev/null | head -n 45

echo "===== TOP (sample 2) ====="
top -b -n 2 -d 5 -m 20 | tail -n 24

echo "===== SCREENSAVER ====="
echo -n "components="; settings get secure screensaver_components
echo -n "enabled="; settings get secure screensaver_enabled

echo "===== PROCESS COUNT ====="
ps -A 2>/dev/null | wc -l
ps -A 2>/dev/null | grep -E "prism|filemanager|mediashell|backdrop|skystream|vlc|sendfiles|smarttube" | head -n 20
