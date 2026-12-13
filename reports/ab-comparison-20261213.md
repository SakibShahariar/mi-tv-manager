# Controlled A/B: default vs optimized — 2026-12-13

Same video across legs: "Island || Antarctica Expedition, Ep-02 ||
Carcass…" (Salahuddin Sumon, `youtube.com/watch?v=WjV23J3fWLg`,
34:02). OPT used manual 1080p; DEF used Auto and was user-confirmed at
1080p; the harness did not capture delivered-resolution telemetry. Same harness (`scripts/performance-benchmark.sh`),
3×60 s idle windows + one 300 s playback window per side, kernel
reboot + 15 min untouched settle before each idle series.

## Legs

- **OPT**: optimized state, rebooted 13:57, settled, idle opt1–3
  (uptime 17–19 min), playback optplay.
- **DEF**: reverted (5 packages re-enabled, transition 1.0, stock
  YouTube 7.28.301 restored via install-existing, clone/MicroG/
  Projectivy force-stopped for equivalence), rebooted 15:05, settled,
  idle def1–3 (uptime 17–20 min), playback defplay (stock, deep-linked
  same video). Deviations vs true factory default: 21 previously
  uninstalled apps stayed uninstalled both sides (idle-resident impact
  ~0; they were not running in the Dec 12 baseline either), clone/
  MicroG/Projectivy files remained installed but force-stopped
  (Projectivy still showed 13,255 kB PSS in DEF idle — boot-time
  resident stub), DEF playback was set to Auto and was user-confirmed playing at 1080p;
  the harness did not independently capture delivered-resolution telemetry.
  DEF window included a pre-roll ad.
- **OPTB**: optimized restored (5 re-disabled, transition 0.5, stock
  uninstalled), rebooted, settled, idle optb1–3 (uptime 17–19 min),
  playback optbplay (deep-linked same video, position 0).

## Idle results (mean, range, n=3)

| Metric | OPT | DEF | OPTB (restore check) |
|---|---|---|---|
| Total CPU % | 2.28 (1.99–2.73) | 2.80 (2.57–2.98) | 3.16 (2.08–4.98) |
| MemAvailable kB | 685,223 (683,088–687,064) | 613,599 (610,868–617,432) | 658,669 (627,284–676,236) |
| Swap used kB | 121,961 | 157,421 | 55,151 |
| Projectivy PSS kB | 31,301 | 13,255 (force-stopped stub) | ~31,000 |
| Google launcher PSS kB | absent | 36,177 | absent |
| tvrecommendations PSS kB | absent | 16,153 | absent |
| Clone PSS kB (idle) | 31,854 | absent (force-stopped) | not in top section* |

*optb idle clone PSS not captured in top-50 section for all windows.

## Playback results (300 s, same video)

| Metric | OPT (clone, 1080p) | DEF (stock, 1080p user-confirmed; Auto setting) | OPTB (clone, deeplink) |
|---|---|---|---|
| Total CPU % | 21.41 | 26.03 | 23.19 |
| App CPU % (1 core) | 27.11 | 33.40 | 28.50 |
| media.codec % | 21.04 | 29.37 | 30.01 |
| surfaceflinger % | 8.15 | 9.10 | 7.81 |
| MemAvailable kB | 552,296 | 458,548 | 472,656 |
| App PSS kB | 220,716 | 227,883 | 220,631 |
| Ads observed | **none** | **ad appeared** | **none** |
| Stalls | none reported | none reported | none reported |

Wi-Fi identical throughout (Sakib 5G ch36, −27/−28 dBm).

## Conclusions

- **Idle RAM: genuine improvement.** Optimized MemAvailable exceeds
  default by +45 to +72 MB across two independent optimized series
  (ranges don't overlap DEF). Mechanism is visible in PSS: Google
  launcher (36 MB) + recommendations (16 MB) resident in DEF, absent
  in OPT; Projectivy (31 MB) replaces them.
- **Idle CPU: no proven difference.** 2.28% vs 2.80% vs 3.16% across
  legs — within run-to-run/activity variance. The disabled services
  cost ~0% idle CPU, as measured on Dec 12 too.
- **Swap: directionally lower when optimized** (122/55 MB vs 157 MB),
  but swap-fill timing variance is large; treat as supporting, not
  primary, evidence.
- **Playback: equivalent performance.** Clone and stock total CPU are
  in the same range (21–26%); app/codec splits differ by run segment
  (ad preroll in DEF window, different start positions). No playback
  regression from patching. Ads: clone 0/4 runs, stock 1/1 — the
  functional difference is real, the perf difference is not measurable.
- **Storage:** DEF showed *more* /data available (1,749 MB) than OPT
  series 1 (1,615 MB) because stock's factory APK lives on /product
  while clone/MicroG/Projectivy data+caches live on /data and grow with
  use; OPTB recovered to 1,723 MB avg. Storage is lifecycle-dominated;
  not a clean A/B metric here.
- **Reversibility verified end-to-end:** OPT → DEF → OPTB transitions
  all took effect as expected (HOME launcher, disabled lists, stock
  install/uninstall, transition scale) with no data loss; OPTB idle
  MemAvailable (659 MB) sits between OPT (685 MB) and DEF (614 MB),
  consistent with restore-check expectations given swap variance.

## Remaining gaps

- DEF delivered resolution is user-confirmed 1080p; Auto was selected.
  The harness did not independently capture resolution telemetry. Video
  segments differ (DEF from 0:00 incl. ad, OPT from ~0:42, OPTB from 0).
- Single DEF playback run (n=1) vs OPT n=3+1 — playback A/B is
  indicative, not statistical proof. Idle A/B (n=3+3+3) is the strong part.
- Overnight stability, casting, BT audio, clone sign-in still open.
