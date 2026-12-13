# Audit packet — OpenCode work on Xiaomi Mi TV P1 32 (2026-12-12 → 2026-12-13)

Prepared for independent verification. **Do not trust the claims below
without checking the linked raw reports** — every number cites its source
file in `reports/` or `changes/CHANGELOG.md`. Live re-verification at audit
time (2026-12-13) was not possible: the TV was asleep/deep-idle and did not
answer ping/ADB. Last verified state is from 2026-12-12 evening.

Device: Xiaomi Mi TV P1 32 (`L32M6-6AEU`, ADB `MiTV-MSSP2`/`volver`),
Android 9 (API 28), ARMv7 (`armeabi-v7a,armeabi`), ~1.4 GB RAM,
4.1 GB `/data`. Build `PI.6305`, kernel 4.9.118 (see baseline summary).

## Before vs after (measured, same-day reports)

| Metric | Baseline 2026-12-12 13:26 (`reports/baseline-20261212-132602-summary.md`) | After (evening, `reports/performance-check-20261212-143300-summary.md` + idle audit) |
|---|---|---|
| Idle MemAvailable | 572,388 kB (19 min uptime) | 610,036 kB @6 min up / 582,956 kB @4 min post-reboot* |
| SwapFree | 14,564 kB (93% used) | varies with uptime (fills over hours; not a stable metric) |
| /data available | 1.7 GB (57% used) | 1.5–1.6 GB (60–62%) — clone+MicroG installed offset removals |
| Packages total | 109 (user 9, disabled only `com.google.android.videos`) | 101 at 14:33 full count, minus 11 leftover removals ≈ 90 (not recounted live at audit time) |
| Animations | window .5 / transition 1.0 / animator .5 | all **0.5** (transition change logged, verified by read-back) |
| Idle CPU | dumpsys window: system_server top at 1.6% | Projectivy idle ~0%, 335–367% of 400% idle overall |
| Playback CPU | stock YouTube TV 51% window; SmartTube 28.5% + codec 40% | patched clone 46% window (38 user + 7.9 kernel) |
| Playback PSS | stock 166 MB / SmartTube 270 MB | clone 207–220 MB (heavier; longer runtime/cache) |
| MemAvailable while playing | ~438 MB | 456–465 MB |

*Uptime/swap confounds are noted in the source reports; do not over-claim
the idle RAM delta.

## What was changed (all reversible except noted uninstalls — full log in `changes/CHANGELOG.md`)

Disabled (`pm disable-user --user 0`, re-enable with `pm enable`):
`com.miui.tv.analytics`, `com.google.android.tvlauncher`,
`com.google.android.tvrecommendations`, `com.mitv.tvhome.atv`,
`com.mitv.tvhome.michannel`.

Uninstalled (`pm uninstall --user 0`; system apps restorable via
`pm install-existing --user 0`, pure user apps need reinstall):
user apps `com.internet.tvbrowser`, `com.tcl.browser`,
`com.neilturner.aerialviews` (+115 MB freed, measured);
defaults `com.amazon.amazonvideo.livingroom`, `com.xiaomi.mimusic2`,
`com.mitv.videoplayer`, `com.google.android.youtube.tvmusic`,
`com.netflix.ninja`, `com.mstar.netflixobserver`,
`com.google.android.videos`, `com.google.android.play.games`,
`com.mitv.gallery`, `com.xiaomi.mitv.mediaexplorer`,
`com.xiaomi.statistic`, `org.chromium.webview_shell`,
`com.android.htmlviewer`, `com.google.android.feedback`,
`com.google.android.tv.bugreportsender`,
`com.mediatek.twoworlds.test.fapi`, `com.android.dreams.basic`,
`android.autoinstalls.config.xiaomi.amelie`.

Installed: Projectivy Launcher 4.74 (now default HOME — see below),
MicroG-RE 7.6.1 (`app.revanced.android.gms`), Morphe-patched YouTube
clone 7.31.300 (`com.google.android.youtube.tv.morphe`, patched on PC
with Morphe Desktop CLI + ajstrick81 patches 1.65.0, all 4 patches
applied, verified ad-free playback by user). Morphe Manager test install
on TV was removed again. Stock YouTube was also removed at explicit user
request (superseding an earlier keep decision — both logged);
rollback `pm install-existing --user 0 com.google.android.youtube.tv`.

Settings: all animation scales 0.5; `screen_off_timeout` 10 min;
`wifi_suspend_optimizations_enabled=0` (pre-project, effect verified
by 13-min idle ping test 249/250 — `reports/wifi-idle-test-20261212-summary.md`).

## Launcher reversibility (verify this)

`cmd package set-home-activity` reports Success but does **not** stick on
this firmware (tested with 3 targets; HOME always resolved to Google,
priority 2). Projectivy became HOME by disabling Google tvlauncher
(Projectivy priority 0 then wins over FallbackHome −1000). Google
launcher is **disabled, not uninstalled** — rollback is
`pm enable --user 0 com.google.android.tvlauncher` (+ reboot/HOME press).
Projectivy APK kept in `apks/` (excluded from audit zip, hash in CHANGELOG).

## Verification status — what was actually tested

Tested working: Wi-Fi (long idle test above), remote input (used
throughout), Bluetooth remote paired/connected (`Xiaomi RC`, bonded),
app launching from Projectivy (SmartTube), patched-clone playback with
no pre-roll ad (user-confirmed), Settings PatchWall region/legal screens
render content with PatchWall disabled, Projectivy HOME after reboot.

**Not tested** (open items for the auditor/user): HDMI/live-TV input
switching, casting from phone, Bluetooth audio device, clone account
sign-in via MicroG (clone currently used anonymously), long-term clone
stability (server-side YouTube JS changes can revive ads),
firmware-update trigger. Developer Options were checked read-only and
found sensible (`reports/developer-options-20261212.md`); TTS kept
(user uses voice responses).

## Known issues / risks

- Experimental Morphe patch: only device test upstream was Android 14;
  Android 9 here worked for tested playback, long-term risk remains.
- TV still goes fully silent after *long* deep idle (hours); 13-min
  idle test passed, overnight behaviour untested at audit time.
- Phone (TECNO CK7n) cannot hear router's 5 GHz ch36 low band (hears
  5.7 GHz neighbours) — phone stays on 2.4 GHz; router DFS channels
  (52/100) are stored but radio falls back to ch36 (documented
  experiments 2026-12-12). Router changes after TV work: channels locked
  (2.4 ch11 / 5G ch36), DNS 1.1.1.2/1.0.0.2, WPS off, admin credentials
  changed (values **not** in this packet), TV address reservation
  `.102` created and verified (tv later also seen at .100/.102 by DHCP).
- Audit zip excludes `apks/` (229 MB binaries) and `tools/`
  (patcher jar + signing keystore — never share the keystore).
  Hashes/versions are recorded in `changes/CHANGELOG.md`.

## Source files in this packet

`README.md`, `AGENTS.md`, this `AUDIT.md`, `changes/CHANGELOG.md`,
`reports/*` (baseline, background measurement, launcher + PatchWall
investigations, performance checks, idle audit, Wi-Fi idle test,
developer options, Morphe prep), `scripts/*` (exact device scripts used),
`backups/*` (pre-change package lists).

## Addendum 2026-12-13 — controlled re-evaluation

Historical performance claims above are downgraded: most were
single-snapshot or mixed-window measurements at differing uptimes,
cache states and workloads (`reports/evidence-quality-20261213.md`).
State changes (packages/settings/launcher) remain verified by
read-back; performance *magnitudes* are unproven until the controlled
baseline runs (`reports/controlled-baseline-20261213.md` — idle
3×60 s collected 2026-12-13 at 17.8 h uptime, no reboot: total CPU
mean 3.81%, MemAvailable mean 536,687 kB ±5 MB; playback benchmark
still not run, needs a user-present session). See
`reports/performance-comparison-20261213.md` for confirmed vs unproven
vs regressed items, and `reports/measurement-methodology.md` +
`reports/benchmark-limitations.md` for the replacement protocol.


## Audit corrections — 2026-12-13

The earlier sections above are historical snapshots and must not be read as
the current state. The current verified configuration is Projectivy HOME,
Google TV launcher disabled (not uninstalled), PatchWall disabled, Morphe
YouTube clone active, MicroG-RE installed, and stock YouTube uninstalled for
user 0 at the user's request. See `AGENTS.md` and the latest CHANGELOG
entries for rollback details.

The controlled A/B now exists: `reports/ab-comparison-20261213.md`.
Across three 60-second idle windows per leg, optimized MemAvailable averaged
685,223 kB vs 613,599 kB default; the optimized restore-check averaged
658,669 kB. Idle CPU did not show a reliable improvement. Playback CPU was
21.41% and 23.19% for optimized clone vs 26.03% stock, but stock playback
has n=1; do not claim a statistically established playback performance win.

**Stock playback resolution correction:** stock YouTube's quality setting
was Auto, and the user confirmed the video was playing at 1080p. The harness
did not independently capture delivered-resolution telemetry. Do not call
the delivered resolution unknown; distinguish user confirmation from
instrumented telemetry.

The benchmark transport is `adb exec-out sh -c` with an embedded command
string, not `sh -s`. The old README/AGENTS plan text is superseded by the
current-state guidance. Remaining unverified items include overnight
stability, phone casting, MicroG account sign-in and any peripheral test
not explicitly recorded in the latest reports.
