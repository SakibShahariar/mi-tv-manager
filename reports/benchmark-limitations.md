# Benchmark limitations — Android 9 / MiTV_MSSP2 (2026-12-13)

Constraints discovered while measuring this TV, so future sessions don't
rediscover them by trial and error:

- **`/proc/loadavg` permission-denied** for the shell user, and the
  load figures printed by `uptime`/`dumpsys cpuinfo` (~106 while CPU% ≈ 0)
  are bogus on kernel 4.9.118+. Use `/proc/stat` deltas (harness does).
- **`/proc/pressure/*` does not exist** (older kernel). No PSI metrics.
- **`dumpsys thermalservice` returns empty** — no temperature/throttle data.
- **`top -b -n 1` is an instantaneous snapshot** including `top` itself;
  never compare it with windowed percentages. The harness uses
  `/proc/stat` + per-process tick deltas over a fixed window instead.
- **Since-boot tick totals** (utime+stime) are only comparable at equal
  uptime. Historical background-package table suffers from this.
- **`dumpsys cpuinfo` windows vary** (system-chosen, ~1–5 min, ending at
  dump time). Historical playback/idle percentages used different window
  lengths and workloads — partially comparable at best.
- **`dumpsys meminfo` PSS is a single-moment snapshot**; it grows with
  cache/runtime (clone: 160 MB early → 220 MB after ~15 min playback).
  PSS comparisons need matched foreground state and similar uptime.
- **Swap fills over time regardless of tuning** (SwapFree 144 MB fresh
  boot → ~11 MB after ~40 min historically). MemAvailable is the fair
  metric; SwapFree differences across uptimes prove nothing.
- **Wi-Fi power-save (DTIM doze) inflates ping/DNS timings from the
  phone** (2.4 GHz: gateway ping 14–30 ms avg with 75 ms spikes vs
  1–3 ms from PC on 5 GHz). Latency measured from a dozing client
  mostly measures wake-up latency, not network latency.
- **TV suspends aggressively when idle**: `adb shell` hangs, `exec-out`
  is more reliable, and after hours the TV goes fully ARP-silent
  (observed next day). Long measurements must run in one `exec-out`
  session; if ADB drops mid-run, stop and report — do not retry-loop
  (per re-evaluation plan safety rules).
- **No `role` service (API 29+), `set-home-activity` ineffective** on
  this firmware (see evidence-quality #22). Launcher state must be
  verified by HOME-key/resumed-activity tests, not by assumption.
- **`dumpsys diskstats` package list can be stale** (includes
  long-uninstalled packages); treat per-app cache/data rows for removed
  apps as orphan/stale, totals as approximate.
- **No curl/wget/dig on the TV**; phone has ping/nc only. Throughput
  on-device is measured via local HTTP download (nc to a PC server)
  or not at all — never substitute ICMP flood ping for throughput.
- **USER_HZ = 100** on this build (verified via tick magnitudes);
  harness reads `getconf CLK_TCK` with fallback instead of assuming.
