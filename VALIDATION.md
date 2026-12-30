# Validation · 0.1.1

## Reproduce offline

Run `python3 test.py`. The runner builds two packages in a temporary tree, checks identical bytes, checks the digest, checks every filename, extracts one build and runs the actual Lua. A mock CET supplies only synthetic data. The development run used the system Lua 5.4 shared library. These offline tests cannot verify CET loading or native force delivery. See [gameplay measurements](Measurements.md) for the separate PC trials.

### Straight-line comparison

`tests/straight.lua` supplies a 60 Hz level-road model. Each trial starts at 10 m/s. Accelerate through one gear change to 20 m/s, then apply full service brake down to 3 m/s. The same plant receives each profile's computed longitudinal impulse. It has fixed effective gear forces and drag, ideal impulse application and a one-frame resolution for timing. No pedal delay, drivetrain-specific slip, abs/traction control, terrain, traffic or collisions. The second acceleration column scales the native drive force to 70%. It checks that a weaker vehicle remains slower.

| Synthetic vehicle | Profile | 10–20 m/s (s) | Reduced power (s) | 20–3 m/s (m) |
| --- | --- | ---: | ---: | ---: |
| Car, 1,800 kg | Stock | 1.47 | 2.07 | 18.60 |
| Car | Performance Grip | 1.32 | 1.85 | 15.06 |
| Car | Arcade Performance | 1.18 | 1.63 | 13.55 |
| Car | Drift | 1.27 | 1.75 | 15.91 |
| Bike, 380 kg | Stock | 1.70 | 2.53 | 19.03 |
| Bike | Performance Grip | 1.52 | 2.23 | 15.42 |
| Bike | Arcade Performance | 1.35 | 1.95 | 13.78 |
| Bike | Drift | 1.70 | 2.53 | 19.03 |

These numbers show how the Lua behaves in this model. They cannot predict a specific game vehicle's stopping distance or certify an autonomous braking margin.

### Corner and interruption comparisons

`tests/comparison.lua` supplies identical motion to all four profiles at 50 Hz. At 15 m/s and 80% accelerator, the car body rotates left at 0.50 rad/s, velocity rotates at 0.42 rad/s and initial body slip is 0.12 rad. After 0.36 s, Stock requests no correction. Grip requests 2.836 m/s² lateral correction, Arcade 3.545, Drift 0.897. Drift also requests a positive 0.461 yaw command, reverses that command on lift, and respects a mirrored right turn. This demonstrates differing requests. It cannot demonstrate a sustained drift.

The suite also checks energy-neutral lateral rotation, high-speed damping, no boost on gear interruption, combined pedals, grade correction, response under 30/60/144 Hz delivery, vertical load, damper signs, lean consistency, heavy vehicle response and invalid samples. `tests/lifecycle.lua` exercises CET callback timing, preference reads and failures, paired yaw events, scopes, ownership changes, overlay, shutdown, menu, scene, damage, airborne, hitches and companion failure.

The 0.1.1 packaged lifecycle suite also checks every valid preference combination, verifies file readback, rejects malformed requests, moving or non-idle vehicles, uncertain AI ownership, legacy RoadPilot, menus, scene and overlay use, and tests write, close and readback failures. The tests count file opens across ordinary frame updates. Re-running the synthetic comparisons produced the same responses as 0.1.0.

## Further in-game comparisons

Use a separately authorized test installation. Establish a native baseline with this mod absent, then re-run Stock on the same vehicle, road, direction, weather and controller. Disable overlapping handling mods first. Repeat each comparison in both directions at least three times. Record failed runs and dispersion. Separate human-driver findings from autonomous ones.

1. Check CET loading without other Silverhand products. Separately test the optional parked selector, its saved values after restart and refusal under motion or AI control. Verify Stock and Manual on first launch, settings persistence, scope labels, overlays, reset, exit and removal. Confirm no script errors and no handling change in Stock.
2. Compare a front-drive commuter, rear-drive sports car, all-wheel-drive car, heavier car and motorcycle. Confirm actual drivetrains independently. Check launch, shift interruption, 10–20 m/s, 20–3 m/s and stopping from everyday traffic speed. Compare zero-throttle coast and two-pedal behavior. Verify native power differences remain.
3. Compare slalom, lane return, mid-corner braking, high-speed sweep, uneven shoulder, kerb and crest. Check yaw oscillation, vertical bounce and loss of control. Compare matched left/right power slides, lift, countersteer, recovery and powered exits. Check Drift leaves bikes stock. Test bike lean, low-speed turns and braking independently.
4. Switch car, driver mode, profile and scope. Exercise native AutoDrive and optional Silverhand Autopilot independently, including takeover while braking. Check hitch, menu, photo mode, scene, quickhack, damage, exit, dismount, shutdown, reload and rollback. Confirm no stale forces and no persistent tuning change.
5. Keep `verified=false` until actual vehicle/profile response is measured and reviewed with the consuming driver. Never increase a driving limit from these tests. Resolve unstable yaw, motion without delivered power, residual assistance, incorrect ownership or installation damage before a release decision.
