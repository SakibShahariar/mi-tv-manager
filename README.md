# Mi TV Manager — Xiaomi Mi TV P1 32 performance optimization

Working project for tuning a Xiaomi Mi TV P1 32 (`L32M6-6AEU`, device codename
`volver` / `MiTV_MSSP2`) running Android 9 (API 28) on ARMv7 (`armeabi-v7a`),
with ~1.4 GB RAM and 4.1 GB `/data` (1.7 GB free at first baseline).

Goal: improve the **whole TV experience and performance**, while preserving
essential TV functions. YouTube is the primary streaming workload, but
Morphe-versus-stock playback is only a secondary app-level check. The current
configuration and safety constraints are documented in `AGENTS.md`.

## Layout

- `scripts/` — host/device scripts. `baseline_tv.sh` is a *device-side* `sh`
  script sent to the TV with `adb exec-out sh -c …`.
- `reports/` — timestamped diagnostic baselines (`baseline-<timestamp>.txt`).
- `backups/` — package/settings state captured **before every change**.
- `changes/` — `CHANGELOG.md`: every modification, exact command, measured
  before/after impact, and rollback command.

## Connecting to the TV (Fedora + fish)

The TV's IP can change after a restart (DHCP). **Discover it, don't hardcode.**
It was `192.168.0.107` originally and `192.168.0.102` after a reboot
(MAC `60:1d:9d:fa:ce:40`).

```fish
# find the TV on the LAN (its ADB port is 5555)
ping -c2 192.168.0.102
adb connect 192.168.0.102:5555
adb devices
```

Known quirk: the TV's Wi-Fi dozes aggressively when idle (see reports), so
`adb shell` connections often hang/time out. `exec-out` with a single
combined script works far more reliably. If the TV is unreachable, wake it
with the remote (open any app / play a video) and retry. A fresh
`adb disconnect` + `adb connect` before a long script also helps.

## Current measured results (2026-12-13)\n\nSee `reports/ab-comparison-20261213.md` for the controlled default-vs-optimized A/B. Across three 60-second idle windows per leg, optimized MemAvailable averaged 685,223 kB vs 613,599 kB default; the optimized restore-check averaged 658,669 kB. That is approximately 45–72 MB more available RAM. Idle CPU improvement was not established.\n\nPlayback total CPU was 21.41% (optimized clone), 26.03% (stock), and 23.19% (optimized restore check), but stock playback has only one sample, so treat performance as broadly equivalent rather than proven faster. Stock quality was set to Auto and the user confirmed 1080p playback; delivered resolution was not independently captured by the harness. Morphe was ad-free in recorded runs.\n\nThe benchmark uses `adb exec-out sh -c` (not `sh -s`). The harness requires exactly one connected device for automatic selection; specify a serial when more than one is connected.\n\n## Recapturing the baseline

```fish
set ts (date +%Y%m%d-%H%M%S)
adb -s 192.168.0.102:5555 exec-out sh -c (cat scripts/baseline_tv.sh) > reports/baseline-$ts.txt
cp reports/baseline-$ts.txt backups/packages-$ts.txt
```

(Replace the IP above with the currently discovered one.)

## Safety rules

No root, no bootloader unlocking, no flashing, no factory reset, no blind
debloat, no disabling Play Services / firmware updates / Bluetooth / audio /
tuner / SystemUI, no deleting app data as a shortcut, never uninstall the stock launcher. Stock YouTube is currently uninstalled
for user 0 at the user's request; do not restore or modify it without approval. Prefer one reversible change at a time
(`pm disable-user --user 0 <pkg>` + recorded restore) with before/after
measurements. Full rules in `AGENTS.md`.

## Controlled re-evaluation (2026-12-13)

The original before/after numbers were mostly single snapshots at
different uptimes/workloads — **treat them as preliminary** (see
`reports/evidence-quality-20261213.md` for per-measurement classes and
`reports/performance-comparison-20261213.md` for corrected conclusions).
State changes themselves (packages, settings, launcher) were verified
by read-back and are not in doubt; performance *magnitudes* are.

Standardized harness (read-only, `/proc/stat` window deltas, JSON + MD):

```fish
./scripts/performance-benchmark.sh 192.168.0.102:5555 60 idle1
```

Controlled default-vs-optimized A/B **completed 2026-12-13**: three
60-second idle windows per leg, plus one 300-second playback window per
leg; optimized state was restored and rechecked. See
`reports/ab-comparison-20261213.md` for the data and caveats. The separate
17.8-hour steady-state idle reference is in
`reports/controlled-baseline-20261213.md`. Responsiveness and boot checks
are recorded in `reports/responsiveness-20261213.md` and
`reports/boot-test-20261213.md`. Protocol: `reports/measurement-methodology.md`;
limits: `reports/benchmark-limitations.md`.
