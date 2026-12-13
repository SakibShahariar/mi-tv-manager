# Agent instructions — Mi TV Manager

Read this file and `README.md` before touching the TV. Keep all findings in
`reports/` and every change in `changes/CHANGELOG.md` so future sessions
don't repeat diagnostics.

## Device

- Xiaomi Mi TV P1 32, model `L32M6-6AEU` (ADB product model `MiTV_MSSP2`,
  device `volver`), Android 9 / API 28, ARMv7 (`armeabi-v7a,armeabi` only).
- ~1.4 GB RAM, 4.1 GB `/data` (1.7 GB free at first baseline), 200 MB swap.
- Default HOME: `com.google.android.tvlauncher/.MainActivity`.
  Xiaomi launcher `com.mitv.tvhome.atv` is also installed — do **not** assume
  it's unused just because Google's launcher is default.
- TV IP changes across reboots (was `.107`, then `.102`). Discover/verify it
  each session; MAC `60:1d:9d:fa:ce:40`, SSID `Sakib 5g`, RSSI about −31 dBm.

## Known behaviour

- With YouTube playing: ~51% CPU. SmartTube playing: `media.codec` ~40%,
  SmartTube ~28.5%, ~270 MB PSS. Both video apps stopped: ~350% idle CPU,
  ~572 MB RAM available. `system_server` is the busiest idle process (~19%).
- TV Wi-Fi dozes hard when idle: ARP can go silent, `adb shell` hangs, ping
  latency 200–1270 ms when waking. Prefer one combined
  `adb exec-out sh -c '<script>'` run; wake the TV with the remote when ADB
  can't reach it. `wifi_suspend_optimizations_enabled` was set to `0` and
  `wifi_sleep_policy` is `2`; screen timeout is 10 min (600000 ms).
- `/proc/loadavg` is permission-denied for shell; `/proc/pressure/cpu`
  doesn't exist; `dumpsys thermalservice` returns nothing. All normal here.

## Plan

1. **Baseline** — timestamped report in `reports/` + package-state backup in
   `backups/` before any modification.
2. **Safe tuning** — one reversible change at a time, measured before/after
   (animations first: transition 1.0 → 0.5). Ask the user before disabling
   anything or anything needing confirmation. Never bulk-disable.
3. **Launcher** — investigate Google launcher/recommendations cost; evaluate
   Projectivy (`com.spocky.projengmenu`) as a *tested alternative* before
   switching defaults; keep stock launcher installed/recoverable.
4. **Verify** — CPU/RAM/storage before/after; remote input; audio, Wi-Fi,
   Bluetooth, live TV, HDMI, casting. Revert regressions.
5. **YouTube Morphe (later, not yet)** — inspect YouTube/WebView versions,
   MicroG requirements, ARMv7 and Android TV patch compatibility
   (https://github.com/ajstrick81/morphe-androidtv-patches), keep official
   YouTube, separate install/rollback plan.

## Hard safety rules

No root · no bootloader unlock · no flashing · no factory reset · no blind
debloating · never disable Play Services, firmware updates, Bluetooth,
audio, tuner, input, SystemUI or drawing components · no deleting app data
as a shortcut · no aggressive background limits · no hidden kernel changes
without demonstrated need · never uninstall stock launcher or official
YouTube. Prefer `pm disable-user --user 0 <pkg>` for a *verified* candidate
only, recording the exact command and its restore command in
`changes/CHANGELOG.md`.

## Working style

Inspect before modifying. Work continuously through the plan; keep
findings/decisions documented in this project. Host is Fedora with **fish**
as the shell — write host-side instructions in fish syntax. Device scripts
are POSIX `sh` sent via `adb exec-out`.
