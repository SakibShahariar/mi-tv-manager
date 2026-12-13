# Performance comparison — honest re-evaluation (2026-12-13)

Detail: `evidence-quality-20261213.md`. Method for any future numbers:
`measurement-methodology.md`. This report deliberately does **not**
claim the controlled baseline or playback runs happened — both are
blocked pending a wake-TV user session (see sibling reports).

## A. Historical baseline (2026-12-12, preliminary evidence)

Single-snapshot / mixed-method numbers at 19 min uptime, Google HOME,
stock YouTube 7.28.301 installed (force-stopped), transitions at 1.0:
MemAvailable 572,388 kB (1 sample, Settings foreground), swap 93% used,
dumpsys-window idle top process 1.6%, playback (stock, unknown video)
51% CPU / 166 MB PSS, storage 1.7 GB free, 109 packages.
Limitations: evidence-quality #1–#10, #19. Treat as a snapshot of a
dirty, mid-diagnostics system — not a controlled reference.

## B. Controlled steady-state reference

A separate three-window idle reference was collected at approximately
17.8 h uptime in `controlled-baseline-20261213.md`: total CPU mean
3.81% (3.12–4.97), MemAvailable mean 536,687 kB (range ±5 MB), and
swap used about 189 MB. This is useful only when comparing measurements
at a similar uptime and state; it is not the default-vs-optimized A/B.

## C. Controlled A/B comparison

**Completed 2026-12-13** (`ab-comparison-20261213.md`): default state
was temporarily restored, rebooted and settled, measured with three
60-second idle windows and one 300-second stock playback window; the
optimized state was then restored and measured again.

| Metric | Optimized (OPT) | Default (DEF) | Optimized restore (OPTB) |
|---|---:|---:|---:|
| Idle MemAvailable mean | 685,223 kB | 613,599 kB | 658,669 kB |
| Idle total CPU mean | 2.28% | 2.80% | 3.16% |
| Playback total CPU | 21.41% | 26.03% | 23.19% |
| Playback app PSS | 220,716 kB | 227,883 kB | 220,631 kB |

Idle RAM is the strongest measured result: optimized runs had
approximately **45–72 MB more MemAvailable** than DEF, with non-overlapping
sample ranges. Idle CPU does not establish a reliable difference.
Playback CPU is in the same broad range, but stock playback has n=1
versus multiple optimized runs; do not call the clone faster based on
these figures.

Stock playback quality was set to Auto, and the user confirmed the
video was playing at 1080p. The harness did not independently capture
delivered-resolution telemetry. The stock run included a pre-roll ad;
Morphe was ad-free in the recorded optimized runs. This is a functional
difference, not proof of a playback-performance advantage.

## Confirmed improvements (state-verified and measured)



- Transition animation scale 1.0 → 0.5 — read-back verified.
- 21 packages removed (3 user apps + 18 defaults), each `pm uninstall`
  Success + empty `pm path`; freed /data measured at change time
  (+118 MB, +26 MB, +7 MB batches). Rollback paths recorded.
- 5 packages disabled (analytics, Google launcher, recommendations,
  tvhome, michannel) — verified in `pm list packages -d` and by process
  absence after reboot; Projectivy HOME verified after reboot.
- Launcher stack: Google launcher process *eliminated* (disabled), not
  merely shrunk — its ~32–39 MB PSS and wakeups are gone by construction.
- Morphe clone: ad-free playback user-verified (functional, not perf).
- Wi-Fi idle reachability over 13 min: 249/250 pings (functional).

## Unproven improvements (plausible, not measured comparably)

- Idle MemAvailable increase (572→583–610 MB): single snapshots at
  19 min vs 4–6 min uptime; swap/cache confounds fully cover the delta.
- Idle CPU decrease: no matched windows; both eras measured ~0% for the
  candidates — there was little idle CPU to reclaim.
- Warm responsiveness was measured (see `responsiveness-20261213.md`):
  HOME return median 1,566 ms by host-timed ADB (includes up to 0.4 s
  polling granularity and transport overhead); Settings warm-launch median
  306 ms. Projectivy/Morphe 0 ms TotalTime values were already-running
  tasks brought forward, not cold launches.
- Boot-to-ADB measured at approximately 17.3 s (`boot-test-20261213.md`).

## Regressions / costs

- Playback PSS in the controlled A/B: clone 220,716 kB vs stock
  227,883 kB (one snapshot per playback leg; not a reliable memory win).
  Morphe+MicroG remains a substantial resident stack; compare only at
  matched runtime and foreground state.
- /data free space *down* despite removals: 1.7 GB → 1.5–1.6 GB
  (clone 72 MB + MicroG 43 MB + Projectivy 11 MB installed).
- TV still goes fully offline in deep overnight idle (observed next-day);
  the 13-min Wi-Fi test does not cover this.
- Phone (TECNO CK7n) cannot hear the router's 5 GHz low band (ch36) and
  stays on 2.4 GHz — pre-existing hardware limitation, not a regression
  caused by the makeover; router DFS channels are refused by its driver
  (both ch52 and ch100 stored-but-not-applied, documented 2026-12-12).

## Answer to the core question

**Did the makeover genuinely improve performance, or did methodology
inflate it?** Both, in different places:
- *Real, verifiable:* less resident launcher-stack bloat (a whole
  process eliminated), 21 fewer packages, halved transition animation,
  ad-free playback, lighter package/settings surface. These are state
  facts, not measurements.
- *Inflated/unproven:* any numeric RAM/CPU "improvement" percentage from
  2026-12-12. The deltas sit inside the uptime/cache/workload variance
  of the methods used. Controlled idle now measures 3.8% total CPU and
  537 MB MemAvailable at 17.8 h uptime (vs 572 MB at 19 min historically)
  — the difference is aging/swap-fill, not regression or improvement.
  Remaining gains are RAM residency (~10–30 MB PSS class) and
  responsiveness feel — the latter still unquantified (no timings).

## Remaining acceptance tests (from Phase 6, none silently passed)

Done 2026-12-13 (`boot-test-20261213.md`): boot→ADB 17.3 s, HOME→
Projectivy (adb-measured ~1.7 s, cf. 1.57 s median responsiveness),
Wi-Fi reconnect ch36, BT remote auto-reconnect, clone launch,
volume ✓, input switching ✓ (user-verified).
Verified 2026-12-13: HDMI/input switching and volume/audio control;
Bluetooth remote reconnection. Still open: phone casting (user skipped),
Bluetooth audio device test, overnight idle/ADB reachability, and clone
account sign-in via MicroG.
