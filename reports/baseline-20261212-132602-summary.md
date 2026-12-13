# Baseline — 2026-12-12 13:26 (TV time +06)

Raw capture: `baseline-20261212-132602.txt` (779 lines).
Package/settings backup: `../backups/packages-20261212-132602.txt`.
Script used: `../scripts/baseline_tv.sh` via
`adb -s 192.168.0.102:5555 exec-out sh -c …` (IP discovered this session;
TV was `.107` before a reboot, `.102` after).

## Device identity

- `ro.product.model=MiTV-MSSP2` (retail model L32M6-6AEU), device/board `volver`,
  platform/hardware `m5621`, hardware version `v52s`
- Android 9 (release `9`, SDK 28), build `PI`, incremental `6305`
- Fingerprint: `Xiaomi/volver/volver:9/PI/6305:user/release-keys`
- ABI: `armeabi-v7a,armeabi` (armeabi-v7a only — no arm64)
- Kernel: `Linux 4.9.118+ #2 SMP PREEMPT Tue Apr 20 2021 armv7l`
- Uptime at capture: 19 min (TV restarted earlier today)

## Memory / storage / CPU (idle, video apps stopped)

- RAM: MemTotal 1,449,632 kB; MemAvailable 572,388 kB; MemFree only 110,240 kB
  (rest is cache). Swap: 204,796 kB total, only 14,564 kB free (~93% used).
- Storage: `/data` 4.1 GB total, 2.2 GB used, **1.7 GB available (57%)**.
- `dumpsys cpuinfo` 5-min window (13:17–13:22, idle): `system_server` top at
  just 1.6%; everything else ≤1.2%. TV was essentially idle.
- Note: `uptime`/`dumpsys cpuinfo` still print load ~106 on this kernel even
  at near-zero CPU% — treat that load number as unreliable here.
  `/proc/loadavg` is permission-denied for shell (expected).

## Animations / timeouts

- Window 0.5 · **Transition 1.0** · Animator 0.5
- `screen_off_timeout=600000` (10 min), `wifi_sleep_policy=2`,
  `wifi_suspend_optimizations_enabled=0`

## Launcher / key packages

- Default HOME (priority 2, isDefault): `com.google.android.tvlauncher/.MainActivity`
  (tvlauncher 7.7.15-968255986-f). Resumed activity at capture: TV Settings.
- Xiaomi launcher `com.mitv.tvhome.atv` 4.21.151 — also installed/enabled.
- `com.google.android.tvrecommendations` 7.4.0 — installed/enabled.
- `com.xiaomi.mitv.updateservice` 2.21.33, `com.miui.tv.analytics` 1.33.40,
  `com.xiaomi.mitv.tvmanager` 1.2.95 — all installed, not stopped/suspended.
  (Per-package `enabled=0` in dumpsys = ENABLED_STATE_DEFAULT, i.e. enabled.)
- YouTube TV: **7.28.301** (vc 728301320, minSdk 24, targetSdk 36),
  currently `stopped=true` (force-stopped earlier today for diagnostics).
- WebView: **138.0.7204.179** (user-updated copy in `/data/app`).

## Packages

- Total installed: 109. User apps (9): tvbrowser, SmartTube, filemanager,
  TCL browser, Prism Music, SkyStream, VLC, AerialViews, SendFilesToTV.
- Disabled: only `com.google.android.videos`. Enabled list: 108 packages.
- Full lists + all global/system/secure settings are in the raw baseline.

## Proposed first safe optimization (not yet applied)

Set transition animation to match the other two scales:

```sh
settings put global transition_animation_scale 0.5
```

Rationale: planned in the optimization doc; transition is the only scale
still at 1.0; zero risk (reversible, no package touched). Rollback:
`settings put global transition_animation_scale 1.0`.
After applying: re-read animation settings, recapture meminfo/top, and have
the user eyeball home-screen navigation speed.
