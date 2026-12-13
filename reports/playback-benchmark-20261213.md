# Playback benchmark — 2026-12-13

## Run 1 (5-minute measurement, user-requested shortened protocol)

Raw: `benchmark-20261213-124629-playback1/raw.json` + `summary.md`.
Window 12:46:29 +300 s, Morphe clone foreground/playing (verified
resumed + media_session PLAYING before start), no remote input during
the window (remote was Bluetooth-disconnected at the time).

Deviations from the full Phase 4 protocol (stated plainly):
- **5 min total measured, no separate 5-min warm-up** — user requested
  "Do 5 min" in-session. Playback had already been running briefly
  before the window (unknown exact duration).
- **Video title and chosen quality were not recorded** — user did not
  supply them. Runs 2–3 must use the same video; record the title then.
- Duration repeats (runs 2–3) not yet done.

### Results (300 s window, `/proc/stat` + tick deltas)

| Metric | Playback run 1 | Controlled idle (mean of 3) |
|---|---|---|
| Total CPU (% of 4 cores) | **20.74%** (~0.83 core) | 3.81% |
| Clone CPU (% of 1 core) | 28.59% | 0.97% (cached) |
| MemAvailable | 459,336 kB | 536,687 kB (Δ −77 MB) |
| Clone PSS | 210,968 kB | 132,509 kB cached |
| Swap used | 176,716 kB | 189,260 kB |
| /data available | 1,628,788 kB | 1,636,477 kB |
| Wi-Fi | Sakib 5G 5180 MHz, −27 dBm, 390 Mbps | identical |

Untracked remainder (~0.5 core: media.codec, surfaceflinger,
system_server, kernel) — the harness tracked list for run 1 did not
include media.codec/surfaceflinger; fixed for future runs (added to
CPU_PKGS, plus disabled-list matching bugfix in packages section:
tvhome incorrectly reported enabled=false in run 1 — it is disabled,
enabled=3).

### User observation (same window)

**No ads appeared; playback smooth, no buffering/stalls reported.**

### Interpretation guardrails

- Per-process CPU% in the harness is % of *one* core; total CPU% is
  % of *all four* cores. Don't add them naively.
- Historical stock/SmartTube windows used different videos, unknown
  resolutions, and `dumpsys cpuinfo` windows — this run does not create
  a valid stock-vs-clone A/B. Stock comparison remains **unavailable**
  (stock uninstalled for user 0; restoring needs explicit approval).
- Playback cost vs idle is the solid finding: +~17 points of total CPU
  (≈0.68 core) and −77 MB MemAvailable while playing, Wi-Fi/link and
  storage stable, errors limited to known loadavg/thermal gaps.

## Runs 2–3 (same 5-min format, user restarted the same video)

Run 2 (`benchmark-20261213-130200-playback2`, video position ~9:25 at
start — same video continued): total CPU 26.03%, clone 33.67%,
media.codec 30.55%, surfaceflinger 8.73% (of 1 core each),
MemAvailable 451,052 kB, clone PSS 230,038 kB, swap used 189,276 kB.
User observed: **no ads, smooth**.

Run 3 (`benchmark-20261213-133200-playback3`, video restarted from
position 0): total CPU 21.62%, clone 33.12%, media.codec 20.65%,
surfaceflinger 8.66%, MemAvailable 441,908 kB, clone PSS 231,960 kB,
swap used 204,796/204,796 kB (full at snapshot). User observed:
**no ads, smooth**.

### Aggregate (n=3, 300 s windows; codec/surfaceflinger n=2 — added to harness after run 1)

| Metric | Mean | Range |
|---|---|---|
| Total CPU % (of 4 cores) | 22.80 | 20.74–26.03 |
| Clone CPU % (of 1 core) | 31.79 | 28.59–33.67 |
| media.codec % (of 1 core) | 25.60 | 20.65–30.55 |
| surfaceflinger % (of 1 core) | 8.70 | 8.66–8.73 |
| MemAvailable kB | 450,765 | 441,908–459,336 |
| Clone PSS kB | 224,322 | 210,968–231,960 |
| Swap used kB | 190,263 | 176,716–204,796 |
| /data available kB | 1,628,663 | ±100 kB |

vs controlled idle (mean): total CPU 3.81% → playback +19 pts;
MemAvailable 536,687 → 450,765 kB (−86 MB); clone PSS 132,509 cached
→ 224,322 kB playing. Wi-Fi identical all runs (5180 MHz, −27 dBm,
390 Mbps). Video title/quality still unrecorded (user did not supply;
same video across runs 2–3 by restart, run 1 was the same session's
earlier playback) — repeatability across *different* videos unproven.

## Pending

- Stock A/B: only with explicit approval to restore stock temporarily.
  Historical stock numbers remain partially comparable only.
- Full-protocol variant (5-min warm-up + 15-min windows) not run;
  the 5-min format above is the accepted repeatable unit.
