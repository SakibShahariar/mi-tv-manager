# Background package measurement — 2026-12-12

Script: `../scripts/measure_background.sh` (run 2; run 1 had a `$14`→`${1}4`
parsing bug and was discarded). Raw: `background-measure-2.out`.
Window context: TV idle (Settings/home, video apps stopped), ~30 min after
a restart, uptime CPU ticks are since-boot totals (USER_HZ=100).

## Since-boot CPU time (utime+stime ticks → seconds)

| Package | pid | CPU ticks | ≈ CPU sec | RSS | Swap |
|---|---|---|---|---|---|
| com.google.android.tvrecommendations | 4227 | 176+45 | 2.2 s | 95,340 kB | 4,808 kB |
| com.miui.tv.analytics | 6579 | 90+28 | 1.2 s | 78,080 kB | 4,028 kB |
| com.xiaomi.mitv.updateservice | 6623 | 461+80 | 5.4 s | 129,692 kB | 3,904 kB |
| com.xiaomi.mitv.tvmanager:centralservice | 4405 | 108+31 | 1.4 s | 76,352 kB | 10,684 kB |
| com.google.android.tvlauncher | 5073 | 1348+227 | 15.8 s | 111,640 kB | 13,812 kB |
| com.mitv.tvhome.atv | 4075 | 665+159 | 8.2 s | 99,220 kB | 31,952 kB |

Note: `com.xiaomi.mitv.tvmanager` main process is not running; only its
`:centralservice` process exists. RSS is mostly shared pages; PSS (from
full `dumpsys meminfo` captures earlier today) is the fairer cost:
recommendations ~16.7 MB, analytics ~8.7–10.8 MB, updateservice
~29.5–41.7 MB, tvmanager:centralservice ~9.4–11.7 MB,
tvlauncher ~39 MB, mitv.tvhome ~30.7–50.5 MB.

## Idle-window CPU (dumpsys cpuinfo, 13:22–13:27)

Recommendations and analytics don't appear in the top 35 — both <0.1% idle
CPU over that 5-minute window. tvlauncher 0.3%. Idle cost is effectively
zero for all measured packages; costs are RAM residency and wake-up churn.

## Dependencies

- `tvrecommendations` provides WatchNext channels
  (`REQUEST_CHANNEL_BROWSABLE`) and a `NotificationListenerService`
  (`NotificationsService`). Xiaomi's tvhome has an
  `InitializeChannelsReceiver` for recommendations broadcasts.
  Disabling it would remove recommendation/WatchNext rows and the
  notification listener — Google launcher itself should still launch, but
  home rows would change. Tie any decision to the Phase 3 launcher choice.
- `miui.tv.analytics` (MiTVBiAnalytics 1.33.40, /system/app): no dependency
  references found in either launcher. Pure telemetry candidate.
- `updateservice` and `tvmanager` stay enabled per safety rules.

## Conclusion / proposal

At idle both candidates cost ~0 CPU; RAM saving from disabling analytics
is small (~9–11 MB PSS) but risk is minimal and it's telemetry. Bigger
prize is recommendations (~17 MB PSS) but it changes home-screen behaviour,
so decide it together with the Phase 3 launcher evaluation. No packages
have been disabled yet.
