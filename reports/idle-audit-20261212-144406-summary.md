# Idle audit + cache check — 2026-12-12 14:44

Raw: `idle-audit-20261212-144406.out`, `diskstats-20261212-144406.out`.
Conditions: uptime 4 min (after PatchWall reboot), HOME pressed,
20 s settle, Projectivy resumed. MemAvailable 582,956 kB
(baseline idle Google-HOME: 572,388 kB at 19 min uptime).

## Resident PSS (top, idle home)

| PSS | Process | Note |
|---|---|---|
| 179,645 kB | youtube.tv.morphe (clone) | cached last-used app, reclaimable |
| 68,419 + 38,567 kB | gms + gms.unstable | Play Services — preserved |
| 44,461 kB | system | core |
| 40,829 kB | xiaomi updateservice | firmware updates — preserved |
| 39,079 + 38,013 kB | katniss:search + :interactor | Assistant/voice remote — preserved |
| 38,817 kB | vending (Play Store) | preserved |
| 35,133 kB | Projectivy (foreground) | current launcher |
| 32,277 kB | com.google.android.tts | **candidate if TalkBack/voice speech unused** |
| 29,463 kB | prism.music (cached user app) | reclaimable cache |
| 24,704 kB | mediashell | casting — preserved |
| 23,332 + 18,931 kB | MicroG-RE (+:persistent) | clone sign-in infra |
| 20,780 kB | filemanager (cached user app) | reclaimable cache |
| 19,918 kB | tungsten.setupwraith | remote pairing/setup — preserved |
| 19,098 kB | latin IME | keyboard — preserved |

Notes: top sample 2 = 335% idle; Projectivy/surfaceflinger ~10.8% each
in that instant (home just foregrounded). Screensaver = Backdrop,
enabled. tvhome/michannel/tvrecommendations/Google launcher absent
(disabled). Stock YouTube absent (uninstalled).

## Cache check (dumpsys diskstats)

Total app cache ≈ 55 MB only — `pm trim-caches` would free <55 MB, not
worth churn. Largest: SkyStream 17 MB, GMS 13.6 MB, Backdrop 6.1 MB
(stock YouTube 10.8 MB entry is stale/orphan from before its removal).
App data notables: GMS 103 MB (keep), **TTS 85.5 MB voice data**,
SkyStream 24.5 MB, IME 23.5 MB (keep).

## Candidates

1. **TTS trial-disable** — saves ~32 MB PSS resident and stops the
   engine at boot; data (85 MB) only freed if uninstalled later.
   Risk: TalkBack/Assistant spoken responses. Only if user doesn't
   use voice speech.
2. Everything else >10 MB is preserved-by-design (GMS, Assistant,
   updateservice, mediashell/casting, MicroG, keyboard, remote setup)
   or reclaimable app cache (clone/Prism/FileManager cached processes
   — killing them gains nothing durable).
3. Wi-Fi doze fix still unverified — separate 10-min idle test.
