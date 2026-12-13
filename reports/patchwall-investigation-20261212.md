# PatchWall investigation — 2026-12-12

Raw: `patchwall-investigate.out`. Script: `../scripts/patchwall_investigate.sh`.
No changes made by this investigation.

## What PatchWall is here

- `com.mitv.tvhome.atv` 4.21.151 (/data updated system app, LARGE_HEAP,
  PRIVILEGED) hosts `PatchWallActivity` (LAUNCHER category — Xiaomi's
  recommendations wall), plus Firebase, GlobalSearchProvider,
  PatchWallProvider, MiTVProvider/DataProvider (datastore),
  UsAwakenProvider.
- It is **not** a HOME candidate (only Google tvlauncher, Projectivy now,
  and FallbackHome are). The system launched PatchWallActivity at the
  first-ever boot (task, launchedFromPackage=android); after today's
  Projectivy reboot the PatchWall task is gone from the activity stack —
  only its empty cached process remains.
- Own boot receivers (`BOOT_COMPLETED`, incl.
  `InitializeChannelsReceiver` which also listens to tvrecommendations
  broadcasts) start the process at boot; it then sits cached.

## Measured cost now

- tvhome.atv pid 5283: RSS 33,996 kB (VmSwap 16,956 kB), PSS 22,243 kB,
  since-boot CPU 418+98 ticks ≈ 5.2 s total. Steady idle CPU ~0.
- `com.mitv.tvhome.michannel` 2.7: **no process running** at audit
  (it appeared briefly at 1-min boot measure, 14,485 kB, then exited).
- `mitv.service` (TvService, PERSISTENT): no `pidof` match, no PatchWall
  references; provides TvServer/TvSettingService core TV services — do
  not touch.

## Dependency references found

- `com.android.tv.settings` has its own PatchWall screens
  (`LawDetailActivity`, `RegionSettingsActivity` under
  `.device.patchwall`) — opening those Settings pages could error if
  tvhome is disabled.
- mitv.service, tvmanager, katniss: no PatchWall references.
- Providers (PatchWallProvider, GlobalSearchProvider, MiTVProvider)
  are serving PatchWall's own UI/search; no other package in the
  grepped set references them.

## Trial proposal (needs user approval)

Disable both PatchWall packages, one reversible change:
`pm disable-user --user 0 com.mitv.tvhome.atv` +
`pm disable-user --user 0 com.mitv.tvhome.michannel`, then HOME-test
Projectivy, open Settings region/legal screen check (user), measure
PSS/MemAvailable. Expected saving ≈22 MB PSS; CPU saving negligible.
Rollback: `pm enable --user 0 <pkg>` for both.
