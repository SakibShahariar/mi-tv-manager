echo "===== TIMESTAMP (TV) ====="
date
uptime

echo "===== DEVICE IDENTITY ====="
echo -n "ro.product.model="; getprop ro.product.model
echo -n "ro.product.device="; getprop ro.product.device
echo -n "ro.product.brand="; getprop ro.product.brand
echo -n "ro.product.manufacturer="; getprop ro.product.manufacturer
getprop | grep -i -E "model|board|hardware" | head -n 20
echo -n "ro.build.id="; getprop ro.build.id
echo -n "ro.build.display.id="; getprop ro.build.display.id
echo -n "ro.build.version.release="; getprop ro.build.version.release
echo -n "ro.build.version.sdk="; getprop ro.build.version.sdk
echo -n "ro.build.version.incremental="; getprop ro.build.version.incremental
echo -n "ro.build.fingerprint="; getprop ro.build.fingerprint
echo -n "ro.product.cpu.abilist="; getprop ro.product.cpu.abilist
echo -n "ro.product.cpu.abi="; getprop ro.product.cpu.abi
uname -a

echo "===== MEMORY ====="
cat /proc/meminfo | head -n 20

echo "===== STORAGE ====="
df -h
df -h /data

echo "===== CPU / LOAD ====="
cat /proc/loadavg 2>&1
dumpsys cpuinfo 2>/dev/null | head -n 25
top -b -n 1 -m 15

echo "===== ANIMATION SETTINGS ====="
echo "Window: $(settings get global window_animation_scale)"
echo "Transition: $(settings get global transition_animation_scale)"
echo "Animator: $(settings get global animator_duration_scale)"
echo -n "screen_off_timeout(ms)="; settings get system screen_off_timeout
echo -n "wifi_sleep_policy="; settings get global wifi_sleep_policy
echo -n "wifi_suspend_optimizations_enabled="; settings get global wifi_suspend_optimizations_enabled

echo "===== DEFAULT HOME ACTIVITY ====="
cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME
dumpsys activity activities 2>/dev/null | grep -E "mResumedActivity|topResumedActivity"

echo "===== KEY PACKAGE DETAILS ====="
for p in com.google.android.tvlauncher com.mitv.tvhome.atv com.google.android.tvrecommendations com.xiaomi.mitv.updateservice com.miui.tv.analytics com.xiaomi.mitv.tvmanager com.google.android.youtube.tv com.google.android.webview; do
    echo "--- $p ---"
    pm path "$p"
    dumpsys package "$p" 2>/dev/null | grep -E "versionName=|versionCode=|enabled=|User 0: ceData" | head -n 8
done

echo "===== ALL PACKAGES ====="
pm list packages

echo "===== USER (3P) PACKAGES ====="
pm list packages -3

echo "===== DISABLED PACKAGES (-d) ====="
pm list packages -d

echo "===== ENABLED PACKAGES (-e) ====="
pm list packages -e

echo "===== SETTINGS: GLOBAL ====="
settings list global

echo "===== SETTINGS: SYSTEM ====="
settings list system

echo "===== SETTINGS: SECURE ====="
settings list secure
