#!/bin/sh
# performance-benchmark.sh — read-only TV performance measurement harness.
#
# Usage (Fedora host, sh or fish both fine):
#   ./scripts/performance-benchmark.sh [adb-target] [window-seconds] [label]
#     adb-target    serial or ip:port (default: exactly one connected
#                   device; multiple devices require an explicit target;
#                   network targets get one `adb connect` attempt)
#     window-seconds  CPU sampling window (default 60, range 5..900)
#     label         short suffix for the output directory (default "idle")
#
# The measurement itself runs on the TV via `adb exec-out sh -c` (temp file,
# see transport note below) and is strictly read-only: it never installs,
# disables, clears or writes settings.
# Outputs (in reports/benchmark-<timestamp>-<label>/):
#   raw.json     machine-readable results (validated with python3)
#   summary.md   human-readable summary generated from raw.json
# Exit codes: 0 ok, 2 usage, 3 blocked (no device / exec failed)
set -eu

TARGET="${1:-}"
WINDOW="${2:-60}"
LABEL="${3:-idle}"

case "$WINDOW" in
  ''|*[!0-9]*) echo "usage: $0 [target] [window-seconds] [label]" >&2; exit 2 ;;
esac
if [ "$WINDOW" -lt 5 ] || [ "$WINDOW" -gt 900 ]; then
  echo "window must be 5..900 seconds" >&2; exit 2
fi

# --- ADB connectivity precheck (single attempt; never guess) ---
if [ -n "$TARGET" ]; then
  case "$TARGET" in
    *:*) adb connect "$TARGET" >/dev/null 2>&1 || true ;;
  esac
  if [ "$(adb -s "$TARGET" get-state 2>/dev/null || true)" != "device" ]; then
    echo "BLOCKED: requested ADB target '$TARGET' is not in device state." >&2
    exit 3
  fi
else
  # Count only fully-authorized devices. Offline/unauthorized entries do not
  # qualify. Refuse multiple devices instead of silently selecting the first.
  DEVICES=$(adb devices 2>/dev/null | awk 'NR > 1 && $2 == "device" {print $1}')
  DEVICE_COUNT=$(printf '%s\n' "$DEVICES" | awk 'NF {n++} END {print n+0}')
  if [ "$DEVICE_COUNT" -eq 0 ]; then
    echo "BLOCKED: no ADB device available. Wake the TV and retry, or pass its serial." >&2
    exit 3
  elif [ "$DEVICE_COUNT" -gt 1 ]; then
    echo "BLOCKED: $DEVICE_COUNT ADB devices are connected; pass an explicit serial." >&2
    printf '%s\n' "$DEVICES" >&2
    exit 3
  fi
  TARGET=$(printf '%s\n' "$DEVICES" | awk 'NF {print; exit}')
fi

TS=$(date +%Y%m%d-%H%M%S)
OUTDIR="reports/benchmark-$TS-$LABEL"
mkdir -p "$OUTDIR"
RAW="$OUTDIR/raw.json"
SUMMARY="$OUTDIR/summary.md"
echo "measuring target=$TARGET window=${WINDOW}s label=$LABEL -> $OUTDIR"

# --- Device-side measurement (POSIX sh, toybox/mksh compatible) ---
# NOTE: transport is `exec-out sh -c "$(cat file)" bench <window>` (proven on
# this TV's adbd). `exec-out sh -s` with a stdin heredoc hangs here (>20 min
# was observed twice despite a 5 s window), so the device script is written
# to a temp file host-side and passed as a -c argument instead.
TMPDEV="$OUTDIR/.device-benchmark.tmp.sh"
cat > "$TMPDEV" <<'DEVICE_EOS'
W="${1:-60}"
HZ=$(getconf CLK_TCK 2>/dev/null || echo 100)
case "$HZ" in ''|*[!0-9]*) HZ=100 ;; esac

PKGS="com.spocky.projengmenu com.google.android.youtube.tv.morphe app.revanced.android.gms com.google.android.gms com.google.android.tvlauncher com.google.android.tvrecommendations com.mitv.tvhome.atv com.mitv.tvhome.michannel com.google.android.youtube.tv com.xiaomi.mitv.updateservice com.google.android.katniss com.google.android.apps.mediashell com.android.systemui org.smarttube.stable"
# CPU/PSS tracking adds known sub-processes (pidof matches full cmdline)
CPU_PKGS="$PKGS com.google.android.gms.unstable app.revanced.android.gms:persistent com.google.android.katniss:search com.google.android.katniss:interactor media.codec surfaceflinger"
KEYPKGS="com.spocky.projengmenu com.google.android.youtube.tv.morphe com.google.android.tvlauncher com.google.android.tvrecommendations com.mitv.tvhome.atv com.google.android.youtube.tv"
ERRS=""

sanitize() { printf '%s' "$1" | tr -d '"\\'; }

# sum utime+stime ticks over pids matching package/process name $1 via pidof
# (fast C implementation; scanning every /proc cmdline per package took >20 min on this TV)
proc_ticks() {
  total=0
  for pid in $(pidof "$1" 2>/dev/null); do
    line=$(cat "/proc/$pid/stat" 2>/dev/null) || continue
    rest=${line#*) }
    [ "$rest" = "$line" ] && continue
    set -- $rest
    u=${12:-0}; s=${13:-0}
    case "$u" in ''|*[!0-9]*) u=0 ;; esac
    case "$s" in ''|*[!0-9]*) s=0 ;; esac
    total=$((total + u + s))
  done
  printf '%s' "$total"
}

sample_cpu() {
  set -- $(head -n 1 /proc/stat)
  # $1=cpu $2=user $3=nice $4=system $5=idle $6=iowait $7=irq $8=softirq $9=steal
  total=$(( ${2:-0} + ${3:-0} + ${4:-0} + ${5:-0} + ${6:-0} + ${7:-0} + ${8:-0} + ${9:-0} ))
  idle=$(( ${5:-0} + ${6:-0} ))
  printf '%s %s' "$total" "$idle"
}

# sample 1
set -- $(sample_cpu); T1=$1; I1=$2
BEFORE=""
for p in $CPU_PKGS; do BEFORE="$BEFORE $p=$(proc_ticks "$p")"; done

sleep "$W"

# sample 2
set -- $(sample_cpu); T2=$1; I2=$2
TD=$((T2 - T1)); ID=$((I2 - I1))
if [ "$TD" -gt 0 ]; then
  CPU_PCT=$(awk -v t="$TD" -v i="$ID" 'BEGIN{printf "%.2f", 100*(1-i/t)}')
else
  CPU_PCT="null"; ERRS="$ERRS cpu_delta_zero;"
fi

PROC_JSON=""
for p in $CPU_PKGS; do
  # retrieve before-value for this package from BEFORE list
  bv=0
  for kv in $BEFORE; do
    case "$kv" in "$p="*) bv=${kv#*=} ;; esac
  done
  av=$(proc_ticks "$p")
  pct=$(awk -v a="$av" -v b="$bv" -v hz="$HZ" -v w="$W" 'BEGIN{printf "%.2f", 100*((a-b)/hz)/w}')
  PROC_JSON="$PROC_JSON\"$p\": $pct, "
done
PROC_JSON=$(printf '%s' "$PROC_JSON" | sed 's/, $//')

# memory
mem_kb() { awk -v k="$1:" '$1==k {print $2}' /proc/meminfo; }
MEMTOTAL=$(mem_kb MemTotal); MEMAVAIL=$(mem_kb MemAvailable); MEMFREE=$(mem_kb MemFree)
BUFFERS=$(mem_kb Buffers); CACHED=$(mem_kb Cached); SWAPTOT=$(mem_kb SwapTotal); SWAPFREE=$(mem_kb SwapFree)
for v in "$MEMTOTAL" "$MEMAVAIL" "$MEMFREE" "$BUFFERS" "$CACHED" "$SWAPTOT" "$SWAPFREE"; do
  case "$v" in ''|*[!0-9]*) ERRS="$ERRS meminfo_missing_field;" ; break ;; esac
done
SWAPUSED=$(( ${SWAPTOT:-0} - ${SWAPFREE:-0} ))

# storage
set -- $(df -k /data 2>/dev/null | tail -n 1)
DTOT=${2:-0}; DUSED=${3:-0}; DAVAIL=${4:-0}
DPCT=$(awk -v u="$DUSED" -v t="$DTOT" 'BEGIN{if(t>0) printf "%.1f", 100*u/t; else print "null"}')

# PSS (first meminfo section only)
PSS_JSON=""
MEMDUMP=$(dumpsys meminfo 2>/dev/null | head -n 50)
for p in $CPU_PKGS; do
  line=$(printf '%s\n' "$MEMDUMP" | grep -F "$p " | grep -m1 -E "^ +[0-9,]+K:" || true)
  if [ -n "$line" ]; then
    kb=$(printf '%s' "$line" | awk '{print $1}' | tr -d ',K:')
    PSS_JSON="$PSS_JSON\"$p\": $kb, "
  fi
done
PSS_JSON=$(printf '%s' "$PSS_JSON" | sed 's/, $//')

# wifi (sanitized, no credentials involved)
WINFO=$(dumpsys wifi 2>/dev/null | grep -m1 "mWifiInfo" || true)
WSSID=$(printf '%s' "$WINFO" | awk -F'SSID: "' '{print $2}' | cut -d'"' -f1 | head -c 80 | tr -d '"\\')
if [ -z "$WSSID" ]; then
  WSSID=$(printf '%s' "$WINFO" | sed -n 's/.*SSID: \([A-Za-z0-9 _-]*\),.*/\1/p' | head -c 80)
fi
WFREQ=$(printf '%s' "$WINFO" | sed -n 's/.*Frequency: \([0-9-]*\).*/\1/p')
WRSSI=$(printf '%s' "$WINFO" | sed -n 's/.*RSSI: \([0-9-]*\).*/\1/p')
WLINK=$(printf '%s' "$WINFO" | sed -n 's/.*Link speed: \([0-9-]*\)Mbps.*/\1/p')
[ -n "$WSSID" ] || ERRS="$ERRS wifi_info_unavailable;"
case "$WFREQ" in ''|*[!0-9-]*) WFREQ=null ;; esac
case "$WRSSI" in ''|*[!0-9-]*) WRSSI=null ;; esac
case "$WLINK" in ''|*[!0-9-]*) WLINK=null ;; esac

# settings (read-only gets)
ANIM_W=$(settings get global window_animation_scale 2>/dev/null)
ANIM_T=$(settings get global transition_animation_scale 2>/dev/null)
ANIM_A=$(settings get global animator_duration_scale 2>/dev/null)
SCREEN_MS=$(settings get system screen_off_timeout 2>/dev/null)
for v in "$ANIM_W" "$ANIM_T" "$ANIM_A"; do case "$v" in ''|null) ERRS="$ERRS animation_scale_missing;" ; break ;; esac; done

# loadavg is permission-denied for shell on this build (known limitation)
head -c 0 /proc/loadavg 2>/dev/null || ERRS="$ERRS loadavg_permission_denied;"
THERM_LINES=$(dumpsys thermalservice 2>/dev/null | wc -l)
[ "$THERM_LINES" -gt 0 ] || ERRS="$ERRS thermalservice_dump_empty;"

# packages: installed + disabled list membership + enabled state (key pkgs)
DISABLED_LIST=$(pm list packages -d 2>/dev/null)
PKG_JSON=""
for p in $PKGS; do
  path=$(pm path "$p" 2>/dev/null | head -n 1)
  if [ -n "$path" ]; then inst=true; else inst=false; fi
  if printf '%s\n' "$DISABLED_LIST" | grep -qx "package:$p"; then dis=true; else dis=false; fi
  en="null"
  if [ "$inst" = "true" ]; then
    case " $KEYPKGS " in *" $p "*)
      en=$(dumpsys package "$p" 2>/dev/null | grep -m1 "User 0: ceData" | sed -n 's/.*enabled=\([0-9]*\).*/\1/p')
      [ -n "$en" ] || en="null"
      ;;
    esac
  fi
  PKG_JSON="$PKG_JSON\"$p\": {\"installed\": $inst, \"disabled_user0\": $dis, \"enabled\": $en}, "
done
PKG_JSON=$(printf '%s' "$PKG_JSON" | sed 's/, $//')

TS_DEV=$(date '+%Y-%m-%dT%H:%M:%S%z' 2>/dev/null | tr -d '\n')
UPTIME_SEC=$(cut -d' ' -f1 /proc/uptime 2>/dev/null | cut -d. -f1)
MODEL=$(sanitize "$(getprop ro.product.model)")
RETAIL=$(sanitize "$(getprop ro.product.device)")
REL=$(sanitize "$(getprop ro.build.version.release)")
SDK=$(getprop ro.build.version.sdk)
FP=$(sanitize "$(getprop ro.build.fingerprint)")
KERNEL=$(sanitize "$(uname -r)")

printf '{\n'
printf '  "schema": "mi-tv-benchmark/1",\n'
printf '  "timestamp_device": "%s",\n  "uptime_sec": %s,\n' "$TS_DEV" "${UPTIME_SEC:-null}"
printf '  "window_sec": %s,\n  "user_hz": %s,\n' "$W" "$HZ"
printf '  "device": {"model": "%s", "device": "%s", "android_release": "%s", "sdk": "%s", "fingerprint": "%s", "kernel": "%s"},\n' "$MODEL" "$RETAIL" "$REL" "$SDK" "$FP" "$KERNEL"
printf '  "cpu": {"total_pct": %s, "per_process_pct": {%s}},\n' "$CPU_PCT" "$PROC_JSON"
printf '  "memory_kb": {"total": %s, "available": %s, "free": %s, "buffers": %s, "cached": %s, "swap_total": %s, "swap_free": %s, "swap_used": %s},\n' "${MEMTOTAL:-null}" "${MEMAVAIL:-null}" "${MEMFREE:-null}" "${BUFFERS:-null}" "${CACHED:-null}" "${SWAPTOT:-null}" "${SWAPFREE:-null}" "$SWAPUSED"
printf '  "storage": {"data_total_kb": %s, "data_used_kb": %s, "data_avail_kb": %s, "data_used_pct": %s},\n' "$DTOT" "$DUSED" "$DAVAIL" "$DPCT"
printf '  "pss_kb": {%s},\n' "$PSS_JSON"
printf '  "wifi": {"ssid": "%s", "frequency_mhz": %s, "rssi_dbm": %s, "link_speed_mbps": %s},\n' "$WSSID" "$WFREQ" "$WRSSI" "$WLINK"
printf '  "animations": {"window_scale": "%s", "transition_scale": "%s", "animator_scale": "%s", "screen_off_timeout_ms": "%s"},\n' "$ANIM_W" "$ANIM_T" "$ANIM_A" "$SCREEN_MS"
printf '  "packages": {%s},\n' "$PKG_JSON"
ERR_CLEAN=$(printf '%s' "$ERRS" | sed 's/ /_/g; s/^_*//; s/;_/;/g; s/;$//; s/;/", "/g')
if [ -n "$ERR_CLEAN" ]; then
  printf '  "errors": ["%s"]\n' "$ERR_CLEAN"
else
  printf '  "errors": []\n'
fi
printf '}\n'
DEVICE_EOS
sed "s/^W=.*/W=$WINDOW/" "$TMPDEV" > "$TMPDEV.2"
adb -s "$TARGET" exec-out sh -c "$(cat "$TMPDEV.2") benchmark" > "$RAW"
rm -f "$TMPDEV" "$TMPDEV.2"

if [ ! -s "$RAW" ]; then
  echo "BLOCKED: empty result from device (see $RAW)" >&2
  exit 3
fi

# --- validate JSON and build Markdown summary ---
if command -v python3 >/dev/null 2>&1; then
  python3 - "$RAW" "$SUMMARY" <<'PYEOF'
import json, sys
raw, out = sys.argv[1], sys.argv[2]
d = json.load(open(raw))
def g(*keys, default="unavailable"):
    cur = d
    for k in keys:
        if not isinstance(cur, dict) or k not in cur: return default
        cur = cur[k]
    return cur
L = []
L.append(f"# Benchmark — {g('timestamp_device')}")
L.append("")
L.append(f"- Window: {g('window_sec')} s · Uptime: {g('uptime_sec')} s · USER_HZ: {g('user_hz')}")
dev = d.get("device", {})
L.append(f"- Device: {dev.get('model','?')} / {dev.get('device','?')} · Android {dev.get('android_release','?')} (SDK {dev.get('sdk','?')})")
L.append(f"- Fingerprint: `{dev.get('fingerprint','?')}` · Kernel: {dev.get('kernel','?')}")
L.append("")
L.append("## CPU (window delta, /proc/stat)")
L.append(f"- Total CPU: **{g('cpu','total_pct')}%**")
L.append("")
L.append("| Process | CPU % |")
L.append("|---|---|")
for k, v in sorted((d.get("cpu", {}).get("per_process_pct", {}) or {}).items(), key=lambda kv: -(kv[1] if isinstance(kv[1], (int, float)) else -1)):
    L.append(f"| {k} | {v} |")
L.append("")
mem = d.get("memory_kb", {})
L.append("## Memory (kB)")
L.append(f"- Available: **{mem.get('available','unavailable')}** · Free: {mem.get('free','unavailable')} · Cached: {mem.get('cached','unavailable')} · Buffers: {mem.get('buffers','unavailable')}")
L.append(f"- Swap used: {mem.get('swap_used','unavailable')} / {mem.get('swap_total','unavailable')} kB")
L.append("")
st = d.get("storage", {})
L.append("## Storage")
L.append(f"- /data available: **{st.get('data_avail_kb','unavailable')} kB** of {st.get('data_total_kb','unavailable')} kB ({st.get('data_used_pct','unavailable')}% used)")
L.append("")
L.append("## PSS (kB, top section of dumpsys meminfo)")
L.append("")
L.append("| Process | PSS kB |")
L.append("|---|---|")
for k, v in sorted((d.get("pss_kb", {}) or {}).items(), key=lambda kv: -(kv[1] if isinstance(kv[1], (int, float)) else -1)):
    L.append(f"| {k} | {v} |")
L.append("")
w = d.get("wifi", {})
L.append("## Wi-Fi")
L.append(f"- SSID: {w.get('ssid','unavailable')} · Freq: {w.get('frequency_mhz','unavailable')} MHz · RSSI: {w.get('rssi_dbm','unavailable')} dBm · Link: {w.get('link_speed_mbps','unavailable')} Mbps")
L.append("")
a = d.get("animations", {})
L.append("## Animations / display timeouts")
L.append(f"- Window {a.get('window_scale','unavailable')} · Transition {a.get('transition_scale','unavailable')} · Animator {a.get('animator_scale','unavailable')} · Screen-off {a.get('screen_off_timeout_ms','unavailable')} ms")
L.append("")
L.append("## Packages (tracked)")
L.append("")
L.append("| Package | Installed | Disabled (user 0) | enabled= |")
L.append("|---|---|---|---|")
for k, v in (d.get("packages", {}) or {}).items():
    if isinstance(v, dict):
        L.append(f"| {k} | {v.get('installed')} | {v.get('disabled_user0')} | {v.get('enabled')} |")
L.append("")
errs = [e for e in (d.get("errors") or []) if e]
L.append("## Errors / unavailable metrics")
if errs:
    for e in errs: L.append(f"- {e}")
else:
    L.append("- none")
L.append("")
open(out, "w").write("\n".join(L) + "\n")
print(f"wrote {out}")
PYEOF
else
  echo "python3 not found: raw JSON kept, summary not generated" >&2
fi

echo "raw:    $RAW"
echo "summary: $SUMMARY"
