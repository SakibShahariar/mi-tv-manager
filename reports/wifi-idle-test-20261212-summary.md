# Wi-Fi idle test — 2026-12-12

Logs: `wifi-idle-test-20261212.log` + `wifi-idle-test2-20261212.log`.
Method: ping 192.168.0.102 every ~3 s while TV left untouched.
Last remote activity before test: HOME injection at 14:44 (idle audit),
so the 10-min screen timeout fell at ~14:54, inside loop 2.

## Result

- Loop 1: 14:45:48–14:52:59 — 139/140 OK (1 transient FAIL 14:48:09)
- Loop 2: 14:53:19–14:58:56 — 110/110 OK (covers screen timeout ~14:54)
- Combined: **249/250 OK**, and `adb devices` showed `device`
  immediately at the end of loop 2.
- Spot latency after idle: 51 ms avg (power-save DTIM latency) vs
  8 ms avg when active — radio still dozes between beacons, but the
  TV no longer goes ARP-silent/suspends like it did before.

## Conclusion

The pre-project fix (`wifi_suspend_optimizations_enabled=0`, with
`wifi_sleep_policy=2`) works in practice: through a full screen-timeout
cycle the TV stayed pingable and ADB-reachable. Caveat: whether it
suspended with screen black or stayed in Backdrop screensaver
(`screensaver_enabled=1`) wasn't visually confirmed — either way the
network no longer drops, which was the practical problem (ADB/casting
reachability).

Still recommended (user router task): reserve 192.168.0.102 for TV MAC
60:1d:9d:fa:ce:40 so the IP stops changing across reboots.
