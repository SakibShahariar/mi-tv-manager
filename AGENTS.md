# Agent instructions — Mi TV Manager

Read this file and `README.md` before touching the TV. Keep findings in
`reports/` and every TV modification in `changes/CHANGELOG.md`.

## Device

- Xiaomi Mi TV P1 32, retail model `L32M6-6AEU`, ADB model
  `MiTV-MSSP2`, device `volver`; Android 9 / API 28, ARMv7.
- Approximately 1.4 GB RAM, 4.1 GB `/data`, approximately 200 MB swap.
- Host: Fedora, shell: fish. Host commands must be fish-compatible;
  device scripts must be POSIX `sh`.
- TV IP changes across reboots. Always inspect `adb devices`; never
  assume a remembered IP or serial is current.

## Current user-approved configuration (verified 2026-12-13)

- Projectivy Launcher 4.74 is the default HOME. Google TV launcher
  (`com.google.android.tvlauncher`) is disabled, not uninstalled.
- PatchWall components are disabled.
- Morphe-patched YouTube TV clone:
  `com.google.android.youtube.tv.morphe`, version 7.31.300,
  patched with ajstrick81 Android TV patches 1.65.0.
- MicroG-RE package: `app.revanced.android.gms`. Account sign-in
  has not been verified; do not claim it works.
- Stock YouTube (`com.google.android.youtube.tv`) was uninstalled
  for user 0 at the user's explicit request. Restore only with approval:
  `adb shell pm install-existing --user 0 com.google.android.youtube.tv`.
- Roll back Projectivy HOME by enabling Google launcher:
  `adb shell pm enable --user 0 com.google.android.tvlauncher`.
- Do not change this configuration without explicit user approval.

## Performance objective\n\n- The primary evaluation target is **whole-TV performance**, not Morphe or YouTube playback in isolation. Evaluate idle memory/CPU, HOME and navigation responsiveness, app launch/switching, boot-to-usable time, and sustained stability.\n- YouTube playback is a secondary app-level workload. Keep its results separate from the overall TV-performance verdict; an app-level CPU/PSS comparison cannot establish a whole-TV speedup.\n- State changes and visual/functional improvements are not themselves performance measurements. Do not claim general speed gains without matched default-versus-optimized whole-TV measurements.\n\n## Evidence and measurement

- Latest controlled A/B: `reports/ab-comparison-20261213.md`.
  Idle MemAvailable means: OPT 685,223 kB; DEF 613,599 kB;
  OPTB restore-check 658,669 kB (three 60 s windows per leg).
  Optimized idle RAM advantage was approximately 45–72 MB.
- Idle CPU difference was not established: means 2.28%, 2.80%, 3.16%.
- Playback CPU was same broad range: optimized clone 21.41% and
  23.19% total CPU vs stock 26.03%; stock playback n=1 vs multiple
  optimized runs, so this is indicative, not statistical proof.
- Stock quality setting was Auto, but the user confirmed the video was
  playing at 1080p. The harness did not independently record delivered
  resolution. Never describe stock resolution as unknown or claim telemetry
  independently verified it.
- Morphe playback was ad-free in recorded runs; stock had an ad in its
  single recorded A/B run.
- Boot-to-ADB was approximately 17.3 s. Responsiveness, boot and stability
  details are in their timestamped reports. Overnight stability, casting,
  MicroG sign-in and some peripherals remain unverified; check the latest
  reports before making claims.

## Safety rules

- No root, bootloader unlock, flashing, factory reset, blind debloating,
  data clearing, aggressive background limits or hidden kernel changes.
- Never disable Play Services, firmware updates, Bluetooth, audio, tuner,
  input, SystemUI or drawing components.
- Never uninstall stock launcher. Stock YouTube is currently absent for
  user 0; do not restore or modify it without approval.
- Never modify TV packages, settings, launcher, network, or reboot it
  without explicit approval. Repository/documentation work is allowed.
- Never run another optimization experiment on the TV unless the user
  explicitly asks for it and approves the proposed changes.
- Preserve raw benchmark JSON and historical reports. Corrections belong
  in explanatory reports; do not rewrite measurements or fabricate data.

## Repository workflow

- Inspect the current default branch and latest commit before writing.
- Work directly on `main` unless the user asks otherwise; do not create
  temporary branches or PRs for routine corrections.
- Fetch each file immediately before editing; use its current blob SHA.
- Keep changes focused, preserve history, and use issue references in
  commits when an issue exists.
- Run shell syntax checks and tests for scripts where possible. Clearly
  distinguish tests actually run from static review.
- Verify the resulting commit and CI after writes.
- Do not claim TV-side verification from repository-only access.
