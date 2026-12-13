# Developer options check — 2026-12-12 (read-only, nothing changed)

- development_settings_enabled=1, adb_enabled=1 (network ADB on)
- stay_on_while_plugged_in=0 (screen sleep works — good)
- always_finish_activities: unset/off (Don't keep activities OFF — good)
- show_cpu_usage: unset/off; strict_mode: unset/off
- background_process_limit: unset in global+system (standard limit — good,
  do not set aggressive limits)
- wait_for_debugger: unset/off
- pointer_location=0; show_touches=1 (tap indicators on — negligible;
  only oddity found)
- HWUI props at defaults (render_dirty_regions=false, use_buffer_age=1);
  ro.debuggable=0

Conclusion: Developer Options are already in a sensible state for this
hardware. The only speed-relevant toggle is animation scales (kept at
0.5× by user decision 2026-12-12; 0× offered and declined).
Disable-HW-overlays / force-GPU-rendering would hurt on this GPU — leave off.
