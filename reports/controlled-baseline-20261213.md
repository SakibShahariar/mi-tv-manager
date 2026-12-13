# Controlled current-state baseline — 2026-12-13

## Status: COLLECTED (3 × 60 s idle windows), with documented deviations

Raw data: `benchmark-20261213-122347-idle1/`, `...-122500-idle2/`,
`...-122613-idle3/` (each `raw.json` + `summary.md`, harness-validated).
Earlier same-day dirs `...-114954-idle1` (killed, harness hang),
`...-122007-smoke` and `...-122222-smoke` (pre-fix JSON bugs) are
debugging artifacts — do not use their contents.

### Conditions (deviations from ideal protocol, stated plainly)

- **No reboot was performed** (not approved for this test). Uptime at
  measurement: ~17.8 h (64284–64430 s) — long-uptime steady state, not
  fresh-boot. This is arguably the more realistic reference, but it is
  **not** comparable to the 19-min-uptime historical baseline.
- TV woke ~11:47 (user remote), was found in Settings, then standardized
  by ADB: `WAKEUP` + `HOME` at ~12:23, Projectivy resumed confirmed.
  Settle before window 1 was ~1 min, not 15 min. Windows 2–3 are cleaner.
- No video playing (Projectivy home foreground throughout; verified
  resumed activity before windows). Remote was Bluetooth-disconnected
  during the session, so no stray input could disturb the windows.
- Wi-Fi: `Sakib 5G`, 5180 MHz (ch36 locked), RSSI −27 dBm, link
  390–433 Mbps in all windows. Screen still on (10-min timeout not
  reached during windows).

### Results (n=3, 60 s windows, mean / min / max)

| Metric | Mean | Min | Max |
|---|---|---|---|
| Total CPU % (/proc/stat delta) | 3.81 | 3.12 | 4.97 |
| Projectivy CPU % | 2.28 | 1.03 | 2.93 |
| Morphe clone CPU % (cached) | 0.97 | 0.02 | 1.93 |
| GMS CPU % | 0.53 | 0.08 | 0.93 |
| katniss:interactor CPU % | 0.82 | 0.00 | 2.47 |
| updateservice CPU % | 0.31 | 0.03 | 0.70 |
| MemAvailable kB | 536,687 | 531,568 | 540,084 |
| MemFree kB | 116,844 | 108,640 | 122,568 |
| Cached kB | 455,669 | 453,348 | 458,820 |
| Swap used kB | 189,260 | 188,716 | 189,536 |
| /data available kB | 1,636,477 | 1,635,024 | 1,637,680 |

PSS (kB, mean): Morphe clone 132,509 · GMS 81,660 · Projectivy 58,586 ·
katniss:search 52,227 · updateservice 30,247 · MicroG-RE 9,959.
Window 1 ran slightly hotter (total 4.97%, clone 1.93%) — settle tail.

Errors in all windows: `loadavg_permission_denied`,
`thermalservice_dump_empty` (known platform limits, see
`benchmark-limitations.md`).

### Interpretation guardrails

- MemAvailable here (537 MB at 17.8 h uptime) vs historical baseline
  (572 MB at 19 min) vs fresh-boot Projectivy snapshots (583–610 MB at
  4–6 min): **uptime/swap-fill explains the spread**. Do not subtract
  these numbers across uptimes.
- Repeatability within matched conditions is now demonstrated:
  MemAvailable range ±5 MB, PSS clone ±0.1 MB across 3 windows.
  Future A/B changes must beat these ranges, measured at matched uptime.
- Still missing: post-reboot 15-min-settle variant (needs reboot
  approval), playback windows, responsiveness timings, boot timing.
  See `playback-benchmark-20261213.md` (not run) and
  `measurement-methodology.md` Phase 5/6 designs.
