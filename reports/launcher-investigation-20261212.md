# Launcher investigation — 2026-12-12 (Phase 3)

Raw capture: `launcher-investigate-20261212.out`.
Script: `../scripts/launcher_investigate.sh`. No changes made.

## HOME resolution

Only two HOME activities exist:

- `com.google.android.tvlauncher/.MainActivity` — priority 2, isDefault=true
- `com.android.tv.settings/.system.FallbackHome` — priority −1000

Xiaomi's tvhome is **not** a HOME candidate: `PatchWallActivity` is a
LAUNCHER-category activity. The system (`launchedFromPackage=android`)
launches PatchWall at boot (task 198, home stack); it has been inactive
~27 min at capture but its process stays resident: PSS ~49 MB,
swapPSS ~28 MB, RSS ~100 MB, since-boot CPU 7.5+1.7 s. It also bundles
Firebase, a global-search provider, data-store providers, and an active
GMS MeasurementBroker connection. `LARGE_HEAP` + `PRIVILEGED` flags.

Conclusion: the "second launcher" cost is PatchWall being system-started
and kept cached — not HOME competition. Whether it still starts if the
HOME activity changes is an empirical Phase 3 test.

## Current launcher-stack cost (PSS, from full meminfo captures today)

- Google tvlauncher ~39 MB + tvrecommendations ~17 MB ≈ **56 MB PSS**
  (tvrecommendations also holds the notification-listener service)
- Xiaomi tvhome/PatchWall ~31–50 MB PSS on top of that

## Switching mechanics on Android 9 (API 28)

- No `role` service (roles arrived in API 29): `cmd role` → "Can't find service"
- `cmd package set-home-activity [--user USER_ID] TARGET-COMPONENT` **exists**
  on this build → switch and rollback are both one command:
  - Switch: `cmd package set-home-activity com.spocky.projengmenu/<activity>`
  - Rollback: `cmd package set-home-activity com.google.android.tvlauncher/.MainActivity`
- No accessibility services currently enabled (Projectivy may want its
  accessibility service for some features — verify at install-test time).

## Projectivy evaluation plan (next step, needs user approval to install)

1. Download Projectivy APK (Play ID `com.spocky.projengmenu`; prefer the
   official GitHub release APK), verify with `aapt dump badging`:
   minSdk ≤ 28 and an `armeabi-v7a`/universal split (TV is ARMv7-only).
2. `adb install` it **without** changing the default HOME.
3. Smoke-test: launch its activity manually, check it renders, measure
   PSS/CPU vs current ~56 MB stack.
4. Only then ask user before `set-home-activity`, and re-measure
   (including whether PatchWall still auto-starts).
5. Rollback is `set-home-activity` back to Google launcher (kept installed).
