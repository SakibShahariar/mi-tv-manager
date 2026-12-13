# YouTube Morphe prep — 2026-12-12 (research only, NOT installed)

Patch source: `ajstrick81/morphe-androidtv-patches` (368 stars, GPL-3.0,
built on Morphe patches). YouTube row status 🟡 (partial/testing).
Nothing was installed or changed on the TV for this research.

## This TV today (verified live via ADB)

- YouTube TV `com.google.android.youtube.tv`: **7.28.301**
  (vc 728301320, minSdk 24, targetSdk 36, splits: base +
  split_config.armeabi_v7a), currently force-stopped from diagnostics.
- WebView `com.google.android.webview`: **138.0.7204.179**
- Stock Google Play Services `com.google.android.gms`: 26.45.31 (present)
- MicroG RE (`app.revanced.android.gms`): **not installed**
- Android 9 / API 28, ARMv7 only, `/data` 1.8 GB available

## What the patches need (upstream README/docs)

- Supported YouTube TV versions: **7.31.300 ⚠️ experimental** (device-tested
  on a MiTV-AFMU0, Android 14, armeabi-v7a) and 7.05.301 (static check only,
  never run). Our installed **7.28.301 is NOT a supported version** — the
  target APK must be brought in separately; do not patch the installed one.
- Exact APK: YouTube TV 7.31.300 on APKMirror has an
  **armeabi-v7a, Android 7.0+ BUNDLE** variant (vc 731300320, ~16 MB) —
  Android 9 is fine for the stock app. Use the `.apkm` bundle, TV build.
- **MicroG RE is mandatory**: a resigned build exits seconds after launch
  against real Play Services (`PackageVerificationRslt`). Install MicroG RE
  (`app.revanced.android.gms`, MorpheApp/MicroG-RE; latest seen 7.6.1)
  keeping "GmsCore support" enabled. It ships armeabi-v7a variants
  (icon/noicon). Its minSdk was not stated in fetched docs — verify by
  badging the actual APK before installing.
- **Clone patch on by default**: patched app installs as
  `com.google.android.youtube.tv.morphe` next to stock YouTube (stock
  preserved, still updatable). Rollback = uninstall clone (+ MicroG RE).
- How it works: YouTube TV is a Cobalt shell loading youtube.com/tv; the
  patch injects JS hooking `JSON.parse` to drop adPlacements/adSlots/
  playerAds/adBreakHeartbeatParams and sponsored feed tiles. Ads can
  return when Google changes server JS — update patches when that happens.
- Patching workflow: **Morphe Manager ≥ 2.5.0** (Patcher ≥ 2.3.0),
  "Optimize for device architecture" **OFF**, apply ajstrick81 bundle.

## Install plan for a later session (needs explicit user approval)

1. Download YouTube TV 7.31.300 armeabi-v7a Android 7.0+ `.apkm` bundle.
2. Download MicroG RE armeabi-v7a APK; verify package/minSdk/badging.
3. Patch with Morphe Manager on a patching device — phone preferred
   (TV itself untested: 1.4 GB RAM, though the bundle is only ~16 MB;
   the patched APK can then be pushed to the TV with `adb install`).
4. Install MicroG RE, sign in (user action, on TV), install patched clone,
   verify launch/play/ad-free, measure PSS/CPU/storage.
5. Keep stock YouTube untouched throughout.

## Risks / open questions

- 🟡 Experimental; only device test report is Android 14. Android 9
  runtime is plausible (same dex/Cobalt shell, Google ships this variant
  for Android 7+) but unproven on API 28.
- MicroG RE sign-in and device/AUTH compatibility on this TV untested.
- Manager on-TV patching may OOM; phone patching sidesteps this.
- Google server-side JS changes can silently bring ads back (by design,
  fix = update bundle).

Verdict: **feasible to attempt later** — correct ARMv7/Android 7+
artifacts exist for both YouTube 7.31.300 and MicroG RE; main unknowns
are Android-9 runtime behaviour and where patching runs.
