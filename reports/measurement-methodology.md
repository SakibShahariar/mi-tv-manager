# Measurement methodology — controlled re-evaluation (2026-12-13)

Supersedes the ad-hoc per-session measurements of 2026-12-12 for all
future comparisons. Historical numbers are classified in
`evidence-quality-20261213.md`; this document defines how *new* numbers
must be collected so they are comparable to each other.

## Harness

`scripts/performance-benchmark.sh` (host-side `/bin/sh`; device code runs
read-only via `adb exec-out sh -c` with the embedded device script passed
as a command string). It never installs, disables, clears, or writes
settings. It checks ADB first, requires an unambiguous target (or exactly
one connected device), and exits `BLOCKED` (code 3) instead of guessing or
retrying against a sleeping TV.

```fish
# Idle measurement, 60 s window (default), label "idle"
./scripts/performance-benchmark.sh 192.168.0.102:5555 60 idle
# Playback measurement, 900 s window while a video plays (see below)
./scripts/performance-benchmark.sh 192.168.0.102:5555 900 playback1
```

Each run writes `reports/benchmark-<timestamp>-<label>/raw.json`
(validated) and `summary.md`. CPU% is computed from `/proc/stat`
total/idle deltas over the window; per-process CPU% from
utime+stime tick deltas over all PIDs whose cmdline matches the package
(USER_HZ from `getconf CLK_TCK`, 100 on this build). PSS comes from the
first section of `dumpsys meminfo`. Unavailable metrics are recorded in
the JSON `errors` array, never silently invented.

Fish note: the harness is POSIX sh and runs identically from fish; the
device-side part is embedded in the script (single file to audit).

## Controlled idle protocol (Phase 3)

1. User wakes TV, approves any reboot explicitly.
2. If rebooting: wait until boot completes, then **15 minutes untouched**
   (no remote input, no app launches, screen may go to screensaver/black
   at the 10-min timeout — record which).
3. Ensure no video/media is playing (check `resumed` activity in raw JSON
   and `dumpsys media_session` if needed). Do not force-stop anything.
4. Run the harness **3 times**, 60 s windows back-to-back
   (`idle1`, `idle2`, `idle3`), same Wi-Fi state throughout.
5. Report each metric as mean/min/max over the 3 windows, with duration,
   uptime at start, and the resumed-activity/foreground state.
6. A difference counts as an improvement only if it exceeds the
   observed run-to-run range.

## Playback protocol (Phase 4)

The controlled stock-vs-clone A/B was completed on 2026-12-13 and is
reported in `ab-comparison-20261213.md`. Stock playback was user-confirmed
at 1080p with the app's quality setting on Auto; delivered resolution was
not independently captured by the harness. Do not restore stock or change
the TV for another test without explicit user approval. For future clone-only
measurements without configuration changes:

1. From the controlled idle state, user launches the Morphe clone and
   plays **the same fixed test video** every run. Record: video title/ID,
   chosen resolution (set manually in the app to a fixed value, e.g.
   1080p if the TV/app offers it — note the actual delivered quality if
   shown), audio output.
2. Warm-up: 5 min playback, unmeasured.
3. Measure: 15 min via the harness (`900 playback1`), user leaves the
   room, no remote input.
4. User records during the run: ads appeared? (Y/N), buffering stalls
   (count), interruptions/crashes, audio dropouts.
5. Repeat 3 times on different sittings; report mean/min/max.
6. Comparisons against historical playback numbers (#9/#10 in the
   evidence report) remain *partially comparable at best* because the
   historical videos/resolutions were not recorded.

## Responsiveness protocol (Phase 5) — design, not yet run

Measurable via ADB without UI automation that changes settings:

- Warm launch: `am start -W -n <component>` for Projectivy
  (`.ui.home.MainActivity`), Settings (`.MainSettings`), Morphe clone
  (`.activity.MainActivity`) — record `TotalTime`/`WaitTime`.
- HOME latency: timestamp before `input keyevent 3`, poll
  `dumpsys activity` until resumed activity is the launcher; record delta.
  Repeat 5×, report median/range.
- Cold launch (after approved reboot, before first use): same
  `am start -W` within the settle period, flagged cold.
- Drawer/navigation inside Projectivy and remote-input feel are
  **not** ADB-measurable on this build — record only as user-timed
  stopwatch observations with the caveat that they are subjective, or
  omit. Never claim percentages from feel.

## Boot & stability checklist (Phase 6) — requires user approval

After an approved reboot: time from `adb reboot` issued → ADB `device`
state → HOME resumed activity is Projectivy → HOME key opens Projectivy →
clone launches → Wi-Fi SSID/frequency → Bluetooth remote connected
(`dumpsys bluetooth_manager` bonded device connection event) → audio
adjustable (user) → HDMI/live-TV input switch (user) → casting from
phone (user). Overnight: record `adb devices` + ping result at night and
next morning; do not extrapolate from the 13-minute test.

## Limitations

See `benchmark-limitations.md`. Headlines: loadavg unusable on this
kernel; thermal dump empty; `/proc/pressure` absent; `top` snapshots and
since-boot tick totals must never be compared across different uptimes;
2.4 GHz power-save inflates phone-side ping/DNS timings; `dumpsys
cpuinfo` windows vary in length — the harness's fixed windows replace it.
