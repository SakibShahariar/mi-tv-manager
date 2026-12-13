# Playback benchmark — 2026-12-13

## Status: NOT RUN (blocked — needs a user-present session)

Reasons, per plan Phase 4 rules:
1. TV unreachable at session start (asleep; see controlled-baseline report).
2. The test needs the user to select and start the *same* video three
   times (5 min warm-up + 15 min measured each = ~1 hour total) and to
   observe/report ads, buffering stalls, and interruptions live.
   That cannot be automated safely via ADB without risking UI state
   changes (launching Morphe is fine; choosing content/relying on
   auto-play of a specific video is not reliable unattended).
3. **Stock YouTube A/B is unavailable**: stock was uninstalled for
   user 0 on 2026-12-12 after Morphe verification. Restoring it for a
   comparison requires explicit user approval (plan Phase 4) and was
   not requested in this session. Historical stock numbers remain
   *partially comparable* only (different videos/windows — see
   `evidence-quality-20261213.md` #9/#10).

## Ready-to-run protocol (when the user is present)

1. Controlled idle state first (see `measurement-methodology.md`).
2. User: launch Morphe clone from Projectivy, pick the fixed test video,
   set a fixed quality (record it), confirm playback + audio.
3. Warm-up 5 min (unmeasured, user present).
4. Measure 15 min: `./scripts/performance-benchmark.sh <target> 900 playback1`
   while the video plays unattended. User notes: ads Y/N, stall count,
   interruptions, audio dropouts.
5. Repeat 3× (different sittings), same video/quality/network.
6. Report per run + mean/min/max: total CPU%, clone CPU%, media.codec
   CPU% (in per-process table if present), clone PSS, MemAvailable,
   swap used, /data available, Wi-Fi freq/RSSI/link speed.

No numbers are recorded in this report because none were collected.
