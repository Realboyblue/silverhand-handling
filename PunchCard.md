# Punch card · 0.1.1 RC1

- [x] Trace the public Cinematic implementation and later native vehicle response research. Record exact revisions in Provenance.md.
- [x] Isolate player-only, grounded, per-frame effects with four selectable profiles, separate Manual / Autonomous / Both, a CET panel and two saved preferences.
- [x] Keep powered response vehicle-dependent, limit high-speed yaw, support service braking and grounded heave, gate car slide release and catch, preserve bike balance.
- [x] Reject stale control, bad samples, unstable frames and ownership transitions. Provide optional v1 metadata with no numerical claims.
- [x] Exercise real packaged Lua in synthetic car, bike, recovery, shift, brake, switching, reload and invalid-input tests. Verify deterministic ZIP and checksum.
- [x] Document installation, removal, rollback, attribution, comparisons and a private Nexus draft.
- [x] Add parked-only version 1 profile selection with save readback. Test malformed requests, motion, AI and legacy conflicts, overlay, save failures, reload and absence of polling.
- [x] Verify the player-facing controls, measured manual response, Stock switch and clean removal.
- [ ] Active assistance in autonomous mode and broader vehicle tests remain outside the measured release scope.
- [ ] Confirm real front-, rear- and all-wheel drive differences, bike lean, acceleration, braking, kerbs and corner recovery. Check native and optional companion scope transitions in the game.
- [x] Keep Stock and Manual defaults. Vehicle-specific controller calibration remains unverified. Rehearsed private rollback.

## Initial live trials

- [x] Standalone Hoon, manual Stock, Grip and Arcade, stationary API and overlay switching, matched steering inputs and braking comparison.
- [x] Motorcycle with model and voice companions, Stock to Arcade to Stock. No native control during measured inputs.
- [ ] Expand the vehicle sample and establish repeatability. Measure braking in traffic and recovery from sustained sideslip.

- [x] Owned Hella in standalone mode, Stock and Arcade manual throttle and braking. Comparison in Measurements.md.

- [x] Native AutoDrive scope switches off on manual takeover. No autonomous pace claim.
- [x] Correct the displayed build label for the beta. Retain RC1 for rollback.

- [x] Grip responded during independent control and disengaged at handback. Keep controller calibration unverified.

## Released on Nexus

[Beta 0.1.1](https://www.nexusmods.com/cyberpunk2077/mods/42826), file 197843, tag `v0.1.1-beta.1`, source `7cbbfde534`. Verified the public ZIP against the build. See [release checksums](Releases.md). Keep GitHub private.
