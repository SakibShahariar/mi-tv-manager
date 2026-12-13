# Responsiveness timings — 2026-12-13

Warm-state only (no force-stops, no reboots, no cold-launch claims).
Methods: `am start -W` TotalTime/WaitTime from Projectivy home;
HOME latency by host-timed ADB `input keyevent 3` + polling
`dumpsys activity` resumed activity every 0.4 s (resolution ±0.4 s,
includes ADB round-trip overhead — treat as upper bound).

## Warm launches (from home, 3 runs each)

| Target | TotalTime values | Median | Notes |
|---|---|---|---|
| Projectivy | 0 / 0 / 0 ms (WaitTime 5–7 ms) | 0 ms | Already foreground; brings existing task forward — not a cold start |
| Settings (`.MainSettings`) | 521 / 306 / 128 ms (WaitTime 537/324/128) | 306 ms | First run includes process/cache warm-up; decreasing trend |
| Morphe clone | 0 / 0 / 0 ms (WaitTime 101–118 ms) | 0 ms | Existing task brought to front ("Activity not started… brought to the front"). Explicit component launch is denied (activity not exported) — intent launch used |

## HOME return latency (Morphe foreground → Projectivy)

5 trials: 1566, 1630, 1584, 1557, 1560 ms → **median 1566 ms**.
Includes ADB dispatch + 0.4 s polling granularity + dumpsys exec time,
so true on-TV transition is somewhat faster (likely ~0.8–1.2 s).
Remarkably consistent range (±40 ms around median after first trial).

## Not measured (by design)

- Cold launches (would need force-stop/reboot — state changes not
  approved for this re-evaluation; force-stop of Morphe was not done).
- Drawer open / in-launcher navigation timing (UI-internal; no ADB
  metric on this build — would need user stopwatch, subjective).
- Boot-to-HOME time (needs approved reboot, Phase 6 checklist).
