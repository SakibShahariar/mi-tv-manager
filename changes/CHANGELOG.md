# Changes log

Every TV modification goes here: date, exact command, before/after
measurement, rollback command. One reversible change per entry.

## Pre-project changes (2026-12-12, before this folder existed)

- `screen_off_timeout` (system): 300000 ms (5 min) → **600000 ms (10 min)**
  via `settings put system screen_off_timeout 600000`. Reason: screen
  blacked out too soon, dropping the ADB connection.
- `wifi_sleep_policy` (global): confirmed already `2` (no change).
- `wifi_suspend_optimizations_enabled` (global): unset → **`0`**
  via `settings put global wifi_suspend_optimizations_enabled 0`.
  Reason: TV Wi-Fi dozes aggressively at idle (see AGENTS.md); effect under
  observation. Rollback: `settings put global wifi_suspend_optimizations_enabled 1`.

## 2026-12-12 — Transition animation 1.0 → 0.5 (Phase 2, change 1)

- Backup before change: `backups/packages-20261212-132602.txt`
  (baseline capture incl. full settings lists, taken before this change).
- Command: `settings put global transition_animation_scale 0.5`
  (run via `adb -s 192.168.0.102:5555 exec-out sh -c …`).
- Verified after: window=0.5, transition=**0.5**, animator=0.5.
- Measured after: MemAvailable 574,468 kB (baseline 572,388 kB — noise),
  `/data` unchanged (1.7 GB free), CPU 362% idle in `top` sample.
  Animation scales have no RAM/storage effect by design; benefit is
  navigation responsiveness (user eyeball test pending).
- Rollback: `settings put global transition_animation_scale 1.0`

## 2026-12-12 — Disabled Xiaomi Analytics (Phase 2, change 2)

- Evidence: `reports/background-measurement-20261212.md` — ~1.2 s CPU since
  boot, <0.1% idle CPU, ~9–11 MB PSS, no launcher/dependency references.
  User approved in chat.
- Command: `pm disable-user --user 0 com.miui.tv.analytics`
- Result: `Package com.miui.tv.analytics new state: disabled-user`,
  `enabled=3`, process gone, appears in `pm list packages -d`.
  MemAvailable after: 580,292 kB (pre-disable 574,468 kB; baseline
  572,388 kB — small/noise-level change, as expected for idle cost).
- Rollback: `pm enable --user 0 com.miui.tv.analytics`

### Disabled unused user apps (Phase 2, change 3) — 2026-12-12

Unused per user; all processes idle; screensaver is Google Backdrop, not
AerialViews. User approved disabling and asked why not uninstall instead:
disable is reversible with no reinstall/data loss and has identical
performance effect; uninstall only adds freed storage.
Commands: `pm disable-user --user 0 <pkg>` for each of
`com.internet.tvbrowser`, `com.tcl.browser`, `com.neilturner.aerialviews`.
Result: all three `disabled-user`, verified in `pm list packages -d`.
Base APK sizes (splits extra, shell can't du `/data/app`): tvbrowser 11 MB,
tcl.browser 13 MB, aerialviews 8.7 MB ≈ 32.7 MB base total.
Rollback (disable stage): `pm enable --user 0 <pkg>` (per package).

#### Uninstall (same day, user approved)

Commands: `pm uninstall --user 0 <pkg>` for all three — all `Success`,
`pm path` now empty for each. `/data` available: 1,804,956 kB →
**1,922,984 kB (+118,028 kB ≈ 115 MB freed**, base APKs + splits + data).
Remaining user apps (6): SmartTube, FileManager, Prism Music, SkyStream,
VLC, SendFilesToTV. Restore = reinstall the APKs (no rollback command;
downloaded updates gone, plain reinstall from Play Store/sideload).

## 2026-12-12 — Projectivy Launcher installed for testing (Phase 3, NOT default)

- Source: official GitHub release `spocky/miproja1` tag `4.74`
  (`ProjectivyLauncher-4.74-c101-xda-release.apk`, 11,488,308 bytes,
  SHA256 `754b13d8ed9cf12d1b42c99c0e79c41a61e4516ec36d0710ce3d8f6283e509fc`,
  saved in `../apks/`). Universal APK (contains `lib/armeabi-v7a`);
  APKMirror universal variant lists Android 6.0+.
- Command: `adb install ProjectivyLauncher-4.74-c101-xda-release.apk` → Success.
- Verified on TV: `versionCode=101 minSdk=23 targetSdk=37`, HOME activity
  `com.spocky.projengmenu/.ui.home.MainActivity`. Default HOME **unchanged**
  (still Google tvlauncher).
- Smoke test: onboarding completed by user; home MainActivity resumes.
  First-run PSS 51,129 kB, CPU 60% over the preceding 71 s window
  (includes onboarding/first-load; Google launcher 32,099 kB +
  recommendations 14,212 kB still resident alongside — not steady state).
- Rollback (test removal): `pm uninstall --user 0 com.spocky.projengmenu`

### HOME trial switch (same day, user approved) — 2026-12-12

- Finding: `cmd package set-home-activity` reports Success but does **not**
  stick on this build (tested with Projectivy and FallbackHome; HOME key
  always resolved to Google tvlauncher, priority 2). Direct HOME intent
  also goes straight to Google (no chooser).
- Method used instead (user approved): `pm disable-user --user 0
  com.google.android.tvlauncher` → HOME then resolves to Projectivy
  (priority 0 > FallbackHome −1000); HOME key verified → Projectivy resumed.
- Rebooted via `adb reboot`. After boot (uptime ~1 min, still settling):
  Projectivy `MainActivity` resumed as HOME; Google tvlauncher process
  gone; Projectivy PSS 31,703 kB; tvrecommendations still running
  (12,557 kB PSS — notification listener independent of launcher);
  mitv.tvhome/PatchWall still system-started (41,310 kB PSS) and
  `com.mitv.tvhome.michannel` 14,485 kB. MemAvailable 572,332 kB,
  SwapFree 144,008 kB (fresh boot).
- Idle steady-state (uptime 6 min, untouched 3+ min, `top -n 2 -d 5`):
  Projectivy PSS 31,713 kB and ~0% CPU (not in top-15 second sample;
  367% of 400% idle overall); tvrecommendations 10,042 kB PSS still
  running; mitv.tvhome 29,076 kB PSS; youtube.tv cached 24,491 kB;
  Google tvlauncher absent. MemAvailable 610,036 kB vs 572,388 kB
  Google-HOME baseline (confounded by fresh-boot swap: SwapFree
  65,488 kB vs 14,564 kB at baseline). Net launcher-stack PSS saving
  ≈ 5–15 MB plus zero Google-launcher wakeups.
- Rollback: `pm enable --user 0 com.google.android.tvlauncher`
- Decision (user, 2026-12-12): **keep Projectivy as default HOME**;
  Google tvlauncher stays disabled (installed, one-command rollback).
- Verification (user, same day): SmartTube launched from Projectivy grid
  and played normally (launch + playback + remote OK).

## 2026-12-12 — Default apps uninstalled (Phase 2, change 4)

- Audit: `reports/default-apps-audit-20261212.md`; pre-change backup
  `backups/packages-20261212-135953.txt`. User selected 6 groups.
- Commands: `pm uninstall --user 0 <pkg>` for
  `com.amazon.amazonvideo.livingroom`, `com.xiaomi.mimusic2`,
  `com.mitv.videoplayer`, `com.google.android.youtube.tvmusic`,
  `com.netflix.ninja`, `com.mstar.netflixobserver`,
  `com.google.android.videos` — all `Success`, `pm path` empty after.
- `/data` available: 1,902,444 kB → 1,928,356 kB (+25,912 kB ≈ 25 MB;
  /system-resident apps free ~0 /data space by design).
- Rollback (any/all): `pm install-existing --user 0 <pkg>`
  (restores factory system version for user 0; /data updates/data gone).
- Kept despite audit: Play Games, Xiaomi Gallery, Media Explorer,
  tiny-stub bundle (user did not select).

## 2026-12-12 — YouTube Morphe clone installed (Phase 5, user approved "patch here")

- Route that worked: patch on the Fedora PC with Morphe Desktop CLI
  (`tools/morphe-desktop-2.7.0-all.jar`, Java 25), because the TV's
  Morphe Manager UI could not add the ajstrick81 source (its file
  picker only lists `.json` selections files, which it parses with an
  integer-version schema; the bundle JSON has string version "1.65.0").
- Inputs (all in `apks/`, SHA256 recorded in session):
  YouTube TV 7.31.300 vc731300320 armeabi-v7a Android 7.0+ bundle
  (42,947,540 B, base + split_config.armeabi_v7a);
  ajstrick81 patches-1.65.0.mpp;
  MicroG-RE 7.6.1 noicon-armeabi-v7a (43 MB, `app.revanced.android.gms`).
- Patch command:
  `java -jar tools/morphe-desktop-2.7.0-all.jar patch --patches=apks/patches-1.65.0.mpp -o apks/youtube-tv-7.31.300-patched-clone.apk apks/youtube-tv-7.31.300-armv7a-android7.apkm`
  → all 4 patches applied (Skip ads, Clone YouTube (Android TV),
  Client context hook, GmsCore support), signed, 11.4 s, output 72 MB.
- Installed on TV: MicroG-RE (`adb install`, Success), patched clone
  (`com.google.android.youtube.tv.morphe`, Success, alongside stock).
  Stock YouTube 7.28.301 untouched and still installed.
- Verification (user): clone home/feed loaded, video played with
  **no pre-roll ad**. Clone PSS while playing 159,594 kB (stock cached
  process also resident at 228,912 kB during test).
- TV-side copies of bundle/patches pushed for the Manager-UI attempt
  were deleted (~116 MB). Morphe Manager app was then uninstalled from
  the TV at user request (`pm uninstall --user 0 app.morphe.manager`,
  Success; PC CLI in `tools/` is the patching path). Clone + MicroG-RE
  remain installed.
- Decision (user, 2026-12-12, superseded same day): stock YouTube
  **removed** at user request via
  `pm uninstall --user 0 com.google.android.youtube.tv` → Success,
  path empty, clone verified still installed. Freed 17,320 kB /data
  (update layer; factory version remains in system image).
  Rollback: `pm install-existing --user 0 com.google.android.youtube.tv`
  (restores factory version, then Play updates it).
- Rollback: `pm uninstall --user 0 com.google.android.youtube.tv.morphe`
  (stock rollback: `pm install-existing --user 0 com.google.android.youtube.tv`)
  and optionally `pm uninstall --user 0 app.revanced.android.gms`.
  Future repatch: re-run the CLI command above with newer inputs;
  same keystore in `tools/morphe-data/` keeps clone updates installable.

## 2026-12-12 — tvrecommendations disabled (Phase 2, change 5)

- Command: `pm disable-user --user 0 com.google.android.tvrecommendations`
  — process gone, listed in `pm list packages -d`.
- Verified: HOME key still opens Projectivy; user confirms Projectivy
  home looks normal (rows/grid/navigation fine). MemAvailable rose
  484,168 → 562,900 kB in the test (includes paused-video effect;
  recommendations PSS was ~10–16 MB).
- Rollback: `pm enable --user 0 com.google.android.tvrecommendations`

## 2026-12-12 — PatchWall stack disabled (Phase 2, change 6)

- Investigation: `reports/patchwall-investigation-20261212.md`
  (tvhome PSS ~22 MB, ~0% idle CPU, michannel not running; Settings has
  its own PatchWall region/legal activities).
- Commands (user approved trial):
  `pm disable-user --user 0 com.mitv.tvhome.atv` and
  `pm disable-user --user 0 com.mitv.tvhome.michannel` — both
  `disabled-user`, processes gone.
- Verified: HOME → Projectivy OK; Settings
  `.device.patchwall.RegionSettingsActivity` and `LawDetailActivity`
  both launch and render content normally (user confirmed);
  after reboot both processes stay absent (boot receivers disabled).
  MemAvailable in-test 491,012 → 570,268 kB (tvhome PSS was 22,243 kB;
  rest is cache/activity variance).
- Rollback: `pm enable --user 0 com.mitv.tvhome.atv` and
  `pm enable --user 0 com.mitv.tvhome.michannel`

## 2026-12-12 — Leftover default apps uninstalled (Phase 2, change 7)

- Backup: `backups/packages-20261212-154508.txt` (taken at TV's then-current
  IP 192.168.0.100 — DHCP had moved it .107 → .102 → .100 across reboots;
  reservation still pending router admin password).
- Commands: `pm uninstall --user 0 <pkg>` for
  `com.google.android.play.games`, `com.mitv.gallery`,
  `com.xiaomi.mitv.mediaexplorer`, `com.xiaomi.statistic`,
  `org.chromium.webview_shell`, `com.android.htmlviewer`,
  `com.google.android.feedback`, `com.google.android.tv.bugreportsender`,
  `com.mediatek.twoworlds.test.fapi`, `com.android.dreams.basic`,
  `android.autoinstalls.config.xiaomi.amelie` — all Success, paths empty.
- `/data` available: 1,687,168 → 1,693,736 kB (+6,568 kB; system-resident
  apps free ~0 /data space as expected).
- Rollback (any/all): `pm install-existing --user 0 <pkg>`
