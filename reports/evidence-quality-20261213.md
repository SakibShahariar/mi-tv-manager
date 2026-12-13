# Evidence quality audit — historical measurements (2026-12-13)

Scope: every quantitative claim made 2026-12-12 in `reports/`,
`changes/CHANGELOG.md` and `AUDIT.md`, re-checked for method equivalence.
Raw files are preserved untouched; this report only *classifies* them.

Classes: **Comparable** (same method/conditions, usable as-is) ·
**Partially comparable** (usable with stated caveats) ·
**Not comparable** (different method/workload/uptime — do not subtract) ·
**Missing/unverifiable** (never measured or measurement broken).

## Inventory

| # | Measurement (source) | Method as run | Class | Limitations |
|---|---|---|---|---|
| 1 | Device identity, packages, settings, storage totals (`baseline-20261212-132602.txt`) | `getprop`, `pm list packages`, `settings list`, `df -h` — direct reads | **Comparable** | Exact state reads; uptime 19 min irrelevant to these fields. |
| 2 | Baseline idle MemAvailable 572,388 kB, SwapFree 14,564 kB | Single `/proc/meminfo` snapshot; resumed activity = TV Settings; video apps force-stopped earlier that session | **Partially** | One sample (no average/range). Foreground was Settings, not home. Cache state inherited from earlier playback/diagnostics. |
| 3 | Baseline idle CPU (`dumpsys cpuinfo` 13:17–13:22) | Windowed % over ~5 min, top process 1.6% | **Partially** | Windowed % is sound, but the window spans active diagnostics use with Settings resumed — not comparable to later untouched-home windows. |
| 4 | `top -b -n 1` snapshots (baseline script; spot checks) | Instantaneous snapshot incl. `top` itself (~27–32%) | **Not comparable** | Single-instant samples; later checks used `-n 2 -d 5` second samples / dumpsys windows. Never compare across these. |
| 5 | Load average ~106 (`uptime`, `dumpsys cpuinfo`) | Kernel load printout while CPU% ≈ 0 | **Not usable** | Documented anomaly on this kernel (also `/proc/loadavg` permission-denied). Discard loadavg entirely; new harness uses `/proc/stat` deltas. |
| 6 | Background package cost (`background-measurement-20261212.md`) | Since-boot utime+stime ticks (USER_HZ=100) at ~30 min uptime; PSS from full `dumpsys meminfo` captures at mixed moments (playing/stopped) | **Partially / Not comparable** | Ticks are since-boot totals — only comparable at equal uptime. PSS values taken at different foreground states (video playing vs stopped) and mixed in one table. Idle-window part (dumpsys 5-min: candidates <0.1%) is the sound part. Run 1 had a `$14` parsing bug, discarded and documented. |
| 7 | Projectivy idle MemAvailable 610,036 kB (`performance-check` summary) | Single snapshot, 6 min uptime, untouched home | **Not comparable** vs #2 | Fresh-boot swap/cache (SwapFree 65 MB vs baseline 14 MB at 19 min). Different uptime + cache warmth. |
| 8 | Idle audit MemAvailable 582,956 kB (14:44) | Single snapshot, 4 min uptime, HOME injected + 20 s settle | **Partially** | Same fresh-boot confound as #7; foreground home correct, but 20 s settle ≠ steady state. |
| 9 | Playback CPU: stock 51% / SmartTube 28.5%+codec40% / clone 46% | `dumpsys cpuinfo` windows of differing lengths (71 s / ~90 s / 105 s), different videos, resolutions unknown/unrecorded, different uptimes | **Partially** | Same instrument (windowed %), non-equivalent workloads. Supports "clone not obviously worse than stock", nothing stronger. |
| 10 | Playback PSS (166 / 270 / 207–220 MB) | `dumpsys meminfo` single captures per app, different playback durations & cache states | **Partially** | PSS grows with runtime/cache; stock sample was early, clone samples later. Direction (clone < SmartTube, > stock early) is indicative only. |
| 11 | Storage freed by uninstalls (df deltas in CHANGELOG) | `df -k /data` immediately before/after each batch, same session | **Comparable** | Cleanest numbers in the project: same-method, same-moment deltas (e.g. +118,028 kB, +25,912 kB, +6,568 kB). |
| 12 | Animation scale change 1.0 → 0.5 | `settings put` + read-back verify | **Comparable** (state change) | No timings were recorded; any "feels faster" claim is unverified (see #16). |
| 13 | Wi-Fi idle reachability (249/250 pings, 13 min) | 3 s-interval ping loop across screen-timeout boundary | **Comparable** for that window | Proves reachability over ~13 min idle only. Does **not** prove overnight reliability (TV was unreachable next day). |
| 14 | Launcher stack PSS (~56 MB Google vs 31.7 MB Projectivy idle) | `dumpsys meminfo` snapshots at different times/states (Google+recs resident together vs Projectivy after reboot with Google disabled) | **Partially** | Direction is plausible (one process eliminated entirely) but snapshots aren't matched foreground/uptime pairs. |
| 15 | Router throughput (CF __down/__up chunks) | Repeated 25 MB downloads (68–83 Mbps), 25–50 MB uploads (~80 Mbps) | **Comparable** within session | Multiple runs consistent. No pre-change router baseline exists; DNS/channel changes don't affect throughput, so before/after throughput claims would be meaningless anyway. |
| 16 | DNS latency (dig @router/@upstream) | `dig` Query-time, 5–10 samples, cached + uncached mixed across checks | **Partially** | Cache state dominates (router proxy 2–3 ms cached vs 110 ms upstream cold). First-batch 538 ms included reconnect/cache-warm effects; steady-state ~110 ms via AdGuard, 2–3 ms via Cloudflare. |
| 17 | Phone tests (ping/DNS/nc download, on TECNO via ADB) | Phone on 2.4 GHz with power-save dozing; ping/time and nc-to-PC timed runs | **Partially** | Huge variance from 2.4 GHz doze (gateway ping 14–30 ms avg across runs); single/double samples. Download ~7–10 Mbps both before/after Private DNS — that conclusion (no throughput change) is sound; latency numbers are indicative only. |
| 18 | Diskstats cache/data sizes | `dumpsys diskstats` totals | **Partially** | Package-name list in the dump is stale (includes long-uninstalled apps); totals (~55 MB cache) are approximate, per-app rows for removed apps are orphan/stale. |
| 19 | Boot time / launch latency / navigation responsiveness | Never timed with a clock. "Feels faster/slower" from user in passing only | **Missing** | No `am start -W`, no boot-to-HOME timing, no input-latency measurement exists in any report. |
| 20 | Stock-vs-clone controlled A/B playback | Never run: different videos, stock removed before any matched test | **Missing** | Unavailable without reinstalling stock (needs explicit approval; see comparison report). |
| 21 | Overnight idle stability | One next-day observation: TV asleep/unreachable at audit time | **Missing** | The 13-min test (#13) must not be extrapolated. |
| 22 | Launcher claim in `launcher-investigation-20261212.md` | States `set-home-activity` "exists → switch and rollback are both one command" | **Incorrect / superseded** | Later empirical test (CHANGELOG + AUDIT.md): command returns Success but HOME always stayed Google (tested 3 targets incl. FallbackHome). Actual switch used `pm disable-user` on Google launcher. The investigation report's Switching-mechanics section is wrong and flagged here rather than edited. |

## Bottom line

- **Trustworthy as-is:** configuration/state reads (#1, #11, #12), the
  existence of the changes themselves (pm/df/read-backs), throughput
  session (#15), ad-blocking functional tests, Wi-Fi 13-min reachability (#13).
- **Directionally indicative only:** idle RAM/CPU deltas (#2, #3, #6–#10, #14, #16, #17)
  — every cross-session comparison has an uptime, cache, workload, or
  foreground-state confound.
- **No evidence either way:** boot/launch/responsiveness speed (#19),
  stock-vs-clone playback (#20), overnight stability (#21).
- **Wrong and corrected:** set-home-activity claim (#22); loadavg (#5)
  discarded.

See `measurement-methodology.md` for the standardized replacements and
`performance-comparison-20261213.md` for the corrected conclusions.
