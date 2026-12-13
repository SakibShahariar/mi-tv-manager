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

## B. Current controlled baseline

**Collected 2026-12-13** (`controlled-baseline-20261213.md`): 3×60 s
`/proc/stat`-delta windows, no reboot (uptime ~17.8 h steady state),
Projectivy home foreground. Total CPU mean 3.81% (3.12–4.97),
MemAvailable mean 536,687 kB (range ±5 MB), swap used ~189 MB,
clone PSS 132.5 MB cached, Projectivy PSS 58.6 MB / CPU ~2.3%.
This is now the reliable reference for future changes — at matched
uptime/state only. It does not retroactively validate the Dec 12
fresh-boot snapshots (583–610 MB at 4–19 min uptime): the ~40–70 MB
gap is swap-fill/cache aging, demonstrated by the tight ranges here.

## C. Controlled A/B comparison

**Done 2026-12-13** (`ab-comparison-20261213.md`): default state was
temporarily restored (5 packages re-enabled, Google HOME, transition
1.0, stock 7.28.301 reinstalled, clone/MicroG/Projectivy
force-stopped), rebooted + 15-min settle, 3×60 s idle + 300 s playback
of the same video (WjV23J3fWLg) — then optimized state restored and
re-measured. Idle MemAvailable: DEF 613,599 kB vs OPT 685,223 /
OPTB 658,669 kB (**+45–72 MB optimized, ranges non-overlapping**).
Idle CPU: no proven difference (2.28 / 2.80 / 3.16%). Playback:
clone total CPU 21.4% (OPT) / 23.2% (OPTB) vs stock 26.0% (DEF) —
same range, no regression; ads: clone 0/4 runs, stock 1/1.
Caveats: stock quality was set to Auto but was user-confirmed playing
at 1080p; the harness did not independently capture delivered-resolution
telemetry. The DEF window included a pre-roll ad; stock playback n=1
vs multiple optimized runs. See the A/B report.

## Confirmed improvements (state-verified, not vibe-verified)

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
- Navigation/launch responsiveness: never timed (#19). Animations at
  0.5 may *feel* faster; no evidence quantifies it.
- Boot time: never measured.

## Regressions / costs

- Clone PSS while playing (207–220 MB) > stock's early sample (166 MB)
  — confounded by runtime/cache, but the clone+MicroG stack (220+42 MB
  PSS while playing, measured) is the heaviest resident cost on the TV.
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
Still open: phone casting (user skipped), Bluetooth audio (none
paired), overnight idle/ADB reachability (next-morning check),
clone sign-in via MicroG.
