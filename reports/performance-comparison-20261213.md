# Whole-TV performance comparison — 2026-12-13

The primary question is whether the **entire TV makeover** improved the
Mi TV's overall performance versus its default configuration. The launcher,
package changes and YouTube client are components of that makeover; Morphe
versus stock YouTube is only a secondary app-level workload.

Related evidence:
- `ab-comparison-20261213.md` — controlled default/optimized measurements.
- `evidence-quality-20261213.md` — quality and limitations of the evidence.
- `measurement-methodology.md` — benchmark method.
- `responsiveness-20261213.md` and `boot-test-20261213.md` — optimized-state
  responsiveness and boot observations.

## Executive verdict

**The evidence supports a modest idle-memory improvement, not a proven
whole-TV speedup.** In the controlled A/B, optimized-state idle
MemAvailable was approximately 45–72 MB higher than default. Idle CPU
did not show a reliable improvement. We do not have matched default-versus-
optimized measurements for HOME navigation, cold app launches, or boot-to-
usable time, so faster overall interaction and startup remain unproven.

The makeover also changes the software experience (Projectivy HOME and
ad-free YouTube), but those functional/UI changes must not be confused with
measured performance gains.

## 1. Primary whole-TV measurements

### Controlled idle A/B

Three 60-second idle windows were sampled in each state. The optimized
configuration was measured, the default state was restored and measured,
then the optimized state was restored and measured again.

| Metric | Optimized (OPT) | Default (DEF) | Optimized restore (OPTB) |
|---|---:|---:|---:|
| Idle MemAvailable mean | 685,223 kB | 613,599 kB | 658,669 kB |
| Idle total CPU mean | 2.28% | 2.80% | 3.16% |
| Swap used mean | 121,961 kB | 157,421 kB | 55,151 kB |

The strongest result is available memory: OPT was about 71.6 MB above
DEF, and OPTB about 45.1 MB above DEF. Sample ranges were OPT
683,088–687,064 kB; DEF 610,868–617,432 kB; OPTB 627,284–676,236 kB.
The OPTB range is wider and includes a low outlier, so retain the
individual ranges alongside the means.

Idle CPU does not establish a win: the three means were 2.28%, 2.80%
and 3.16%, with the default measurement between the two optimized
measurements. Swap usage is especially sensitive to test order and prior
memory history; do not treat the lower OPTB value as a makeover benefit.

### Responsiveness and startup

The following timings were measured only in the optimized state; there
is no matched default-state timing, so they are observations, not proof
of improvement:

- HOME return median: approximately 1,566 ms by host-timed ADB. This
  includes up to 0.4 seconds of polling granularity and transport overhead.
- Settings warm launch median: approximately 306 ms.
- Projectivy/Morphe 0 ms TotalTime readings represented already-running
  tasks being brought forward, not cold launches.
- Boot-to-ADB: approximately 17.3 seconds. This is not boot-to-usable
  and has no comparable original-state measurement.

Cold app launches, launcher drawer/navigation timing, matched HOME
interaction timing, and boot-to-usable comparison remain unmeasured.

## 2. Secondary app-level check: YouTube playback

This is a separate workload, not the headline TV-performance test.

| Playback leg | Total CPU | App PSS |
|---|---:|---:|
| Optimized clone (OPT) | 21.41% | 220,716 kB |
| Stock YouTube (DEF) | 26.03% | 227,883 kB |
| Optimized clone restore (OPTB) | 23.19% | 220,631 kB |

The stock playback leg has n=1, versus multiple optimized samples. These
numbers do not prove Morphe is faster or more efficient. Stock quality
was set to Auto, and the user confirmed the video was playing at 1080p;
the harness did not independently capture delivered-resolution telemetry.
The stock run included a pre-roll ad; Morphe was ad-free in the recorded
optimized runs. Ad-free playback is a functional benefit, not evidence
of a whole-TV performance gain.

## 3. What changed in the TV configuration

State changes were verified separately from performance:
- Projectivy Launcher 4.74 is default HOME; Google TV launcher is
  disabled, not uninstalled.
- PatchWall components are disabled.
- One launcher process was eliminated from the active stack; its former
  approximately 32–39 MB PSS and wakeups are no longer present.
- Animation scales were reduced (window 0.5, transition 1.0,
  animator 0.5).
- The optimized configuration removed 21 packages and disabled five
  packages, with rollback paths recorded.
- Morphe playback was ad-free in the recorded runs.

These facts make the idle-memory result plausible, but they do not prove
that every UI interaction is faster or that all removed components were
responsible for the measured difference.

## 4. Costs, limitations and open checks

- Free storage moved from approximately 1.7 GB to 1.5–1.6 GB after
  installing the clone (72 MB), MicroG (43 MB) and Projectivy (11 MB).
- Morphe plus MicroG is still a resident app stack; playback PSS values
  are single/limited snapshots and should not be generalized.
- Deep-idle Wi-Fi/ADB silence was observed historically. An overnight
  stability check remains open; current overnight behavior is not
  re-verified.
- Phone casting was skipped. Bluetooth audio-device testing and
  MicroG account sign-in remain unverified.
- The 2026-12-12 mixed-method snapshots are preliminary and must not be
  used as controlled proof.

## 5. Next measurements needed for a whole-TV verdict

A defensible overall-performance conclusion requires matched tests in
both default and optimized states, with the same procedure and settling
conditions:

1. Boot-to-usable time (not merely boot-to-ADB).
2. Cold launch and warm launch times for the same representative apps.
3. Repeated HOME return and launcher navigation timings.
4. App switching and input/source switching responsiveness.
5. Idle memory/CPU samples at comparable uptime, plus memory pressure
   during the same workload.
6. Extended idle/stability observation, including Wi-Fi/ADB behavior.

Do not run these tests or change the TV until the user explicitly approves
the proposed TV-side work. The current conclusion is therefore precise:
**idle memory headroom improved in the controlled comparison; a general
whole-TV speed increase has not yet been demonstrated.**
