# Controlled current-state baseline — 2026-12-13

## Status: BLOCKED — TV unreachable

- Single reachability check at start of session: `ping 192.168.0.102`
  → 0/2 received; `adb devices` → empty. Per plan Phase 3 ("if asleep or
  unreachable, stop and report; do not repeatedly send commands"), no
  further connection attempts were made and no reboot was performed
  (reboot requires explicit approval for this test).
- Harness blocked-path verified instead: `scripts/performance-benchmark.sh`
  exits 3 with `BLOCKED: no ADB device available` and creates no output —
  exactly the required behaviour. Harness syntax, embedded device script
  (`sh -n`), summary generator (sample JSON → Markdown), and JSON
  validation logic were all tested offline. **No live numbers exist in
  this report; nothing below is a measurement.**

## To run this baseline (needs user session)

1. Wake TV with remote, open Projectivy home, confirm it responds.
2. Approve (or skip) a reboot. If rebooting: after ADB returns and HOME
   is Projectivy, leave the TV **untouched for 15 minutes**.
3. Ensure no video is playing and Wi-Fi state is the normal one
   (Sakib 5G, ch36 locked — current router config).
4. Run three 60 s windows:

   ```fish
   ./scripts/performance-benchmark.sh 192.168.0.102:5555 60 idle1
   ./scripts/performance-benchmark.sh 192.168.0.102:5555 60 idle2
   ./scripts/performance-benchmark.sh 192.168.0.102:5555 60 idle3
   ```

   (Replace IP with the discovered one — reservation should make it
   `.102` whenever the TV renews its lease; verify by MAC
   `60:1d:9d:fa:ce:40` if unsure.)
5. Record per window: total CPU%, per-process CPU%, MemAvailable,
   Swap used, PSS of Projectivy / Morphe clone / MicroG-RE /
   system_server / GMS / katniss, /data available, Wi-Fi SSID/freq/RSSI.
   Report mean/min/max — never a single sample.

## Expected configuration to record against

Projectivy default HOME (Google launcher disabled, not uninstalled),
Morphe clone 7.31.300 + MicroG-RE 7.6.1 installed, stock YouTube
uninstalled (user 0), animations 0.5/0.5/0.5, screen-off 10 min,
tvrecommendations + PatchWall stack + analytics disabled. Any deviation
found at measurement time must be recorded, not "fixed" first.
