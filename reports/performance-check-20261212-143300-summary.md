# Performance check — 2026-12-12 14:33 (during clone playback)

Raw: `performance-check-20261212-143300.out`
(uptime 42 min, resumed = patched YouTube clone playing video)

## Playback (clone) vs earlier baselines

| Metric | Stock YouTube (baseline) | SmartTube (baseline) | Clone now |
|---|---|---|---|
| App CPU (dumpsys window) | 51% | 28.5% (+codec 40%) | 46% (38 user + 7.9 kernel) |
| media.codec | ~0% in window | 40% | 16% window / 27% instant |
| App PSS | 166 MB | 270 MB | 207 MB |
| MemAvailable | ~438 MB (YT playing) | 438 MB | 465 MB |

Clone playback CPU is in line with stock (46% vs 51% window) — no
regression. PSS higher than stock's early sample but below SmartTube;
longer runtime/cache growth contributes.

## Background / system now

- Projectivy (cached, clone in foreground): 36,635 kB PSS — was
  31,713 kB at idle home measure.
- tvrecommendations: 16,297 kB PSS (still running).
- mitv.tvhome/PatchWall: 22,133 kB PSS (still system-started).
- Animations all 0.5×, screen_off 600000 ms confirmed.
- Packages: 101 total, 9 user (-3 removed +Projectivy/Clone/MicroG),
  disabled = tvlauncher + analytics only. Stock YouTube: uninstalled,
  no process. Clone pid 8304.
- Storage: /data 1.6 GB available (60% used) vs 1.7 GB baseline —
  clone (72 MB) + MicroG (43 MB) installed offsets removals.
- SwapFree back down to 11,252 kB after 42 min uptime (swap fills
  over time regardless of changes; MemAvailable is the fair metric).

Idle-home comparison (vs baseline MemAvailable 572,388 kB) pending a
2-minute untouched home-screen measurement.

## Second check same session (user skipped idle wait)

Clone still foreground/playing: MemAvailable 456,144 kB, clone PSS
219,954 kB, top instant clone CPU spiked to 140% in one 5 s sample
(97% idle that sample) — momentary playback variance, not idle.
Earlier same-day idle-home measure on Projectivy (6 min uptime):
MemAvailable 610,036 kB, 367% idle, Projectivy ~0% CPU.
