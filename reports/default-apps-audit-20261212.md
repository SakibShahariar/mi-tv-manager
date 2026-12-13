# Default apps audit — 2026-12-12

Raw: `default-apps-audit.out`. Fresh pre-change backup:
`../backups/packages-20261212-135953.txt` (119 lines: `-f` paths,
disabled list, user list). Method: `pm uninstall --user 0 <pkg>`;
rollback for system apps: `pm install-existing --user 0 <pkg>`
(system image stays intact; only user copy/data removed).
Note: uninstalling `/system` apps frees ~0 `/data` space (APK lives on
the read-only system partition) — benefit is removal from the system,
not storage. `/data` updated apps free their full size.

## Tier A — safe candidates (none running at audit)

| App | Package | Size | Location |
|---|---|---|---|
| Prime Video | com.amazon.amazonvideo.livingroom | 20.2 MB total | /data (updated) |
| Play Games | com.google.android.play.games | 10.3 MB total | /data (updated) |
| Play Movies (already disabled) | com.google.android.videos | 17 MB | /system |
| Xiaomi Music | com.xiaomi.mimusic2 | 25 MB | /system priv-app |
| Xiaomi Gallery | com.mitv.gallery | 28 MB | /system priv-app |
| Xiaomi Video Player | com.mitv.videoplayer | 20 MB | /data (updated) |
| Xiaomi Media Explorer | com.xiaomi.mitv.mediaexplorer | 7.9 MB | /system priv-app |
| YouTube Music TV | com.google.android.youtube.tvmusic | 2.5 MB | /data |
| Xiaomi Statistic (telemetry stub) | com.xiaomi.statistic | 17 KB | /system |
| WebView Shell (dev stub) | org.chromium.webview_shell | 25 KB | /system |
| HTML Viewer (stub) | com.android.htmlviewer | 16 KB | /system |
| Google Feedback | com.google.android.feedback | 791 KB | /system priv-app |
| Bug Report Sender | com.google.android.tv.bugreportsender | 1.5 MB | /system |
| MediaTek FApi Test | com.mediatek.twoworlds.test.fapi | 852 KB | /product |
| Basic Dreams | com.android.dreams.basic | 33 KB | /system |
| AutoInstall config | android.autoinstalls.config.xiaomi.amelie | 8.3 KB | /system |

/data-resident removals free ≈52 MB + app data; the rest frees ~0 but
removes the apps from the device for user 0.

## Tier B — ask / skip for now

- Netflix (com.netflix.ninja, 43 MB /data) + MStar NetflixObserver
  (1 MB, running): process was running at boot audit — only remove if
  user doesn't watch Netflix.
- com.xm.webcontent (648 KB, /data, updated 2026-12-10): Xiaomi
  PatchWall web-content component — decide with PatchWall, not now.
- com.mitv.tvhome.michannel (6.5 MB): PatchWall channels — same.
- com.xiaomi.floatingframe (4.6 MB): purpose unclear — skip.
- com.google.android.speech.pumpkin (1.9 MB, targetSdk 16): legacy
  voice-search component; Assistant/remote-mic risk — skip.
- com.xiaomo.tv.milegal (668 KB): legal-info page linked from Settings
  — removing could break that Settings screen. Skip.

## Never touch

Core Android/GMS/WebView/Play Store, tvsettings, SystemUI, input,
Bluetooth, audio, tuner/HDMI (mediatek.tvinput, wwtv.tvcenter, tvagent),
mediashell (casting), katniss (Assistant), backdrop (current screensaver),
remote.service, updateservice, tvmanager, mitv.service, providers,
PackageInstaller, gsf/gms, youtube.tv, smarttube.

No packages uninstalled yet — awaiting user selection.
