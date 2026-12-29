# Private gameplay measurements · 0.1.1

Cyberpunk 2077 PC 2.51, on a private copy with manual keyboard inputs. The Hoon had no other Silverhand product installed. Each row below used the same reload and 2.55-second accelerator key hold followed by the same braking inputs. Actual sampled throttle durations ranged from 2.529 to 2.573 seconds.

| Hoon preset | Peak km/h | Braking from 14 to 5 m/s |
| --- | ---: | ---: |
| Stock | 70.82 | 8.39 m |
| Performance Grip | 74.12 | 6.65 m |
| Arcade Performance | 78.27 | 6.30 m |

One observation per condition. Higher speeds shifted the braking point and grade. These trials give a preliminary comparison. They do not establish a braking multiplier for other cars.

Repeating a left and right steering input on Grip and then Stock gave 4.37° and 5.24° peak sideslip, respectively. Absolute final heading error measured above 5 m/s was 3.59° and 3.10°. Grip did not improve every outcome. Health stayed unchanged throughout.

The same motorcycle start with appearance and dialogue installed showed 4–11 m/s acceleration in 0.624 s on Stock, 0.546 s on Arcade and 0.618 s after returning to Stock. Throttle and braking durations differed on the initial stock run. Only the common acceleration interval is compared. No drift or race-time claim follows from these tests.

## Archer Hella EC-D I360

PC 2.51, private standalone installation. Both runs reloaded the same owned Hella at rest on an uphill road, at about 95.08% health after positioning. Manual controls, wheels centered, one observation per preset. Native AutoDrive stayed off. No additional health loss. Stock was restored at rest.

| Measurement | Stock | Arcade |
| --- | ---: | ---: |
| Peak speed from 3D velocity | 32.35 km/h | 36.18 km/h |
| Full throttle from 4 to 7 m/s | 0.680 s | 0.545 s |
| Full brake from 8 to 4 m/s | 0.402 s | 0.284 s |
| Distance over the braking interval | 2.450 m | 1.692 m |

Both runs used a 2.55 s key hold. The game sampled 2.580 s and 2.534 s. The short bands use planar speed, with linear interpolation between adjacent full-pedal samples at the first forward crossing. Distance follows cumulative horizontal travel. The acceleration comparison stays in first gear and ends before a 137 ms Stock hitch near 7.7 m/s. Different positions, gear shifts and grade preclude a fixed multiplier. The clip uses the 3D speed magnitude, which differs from horizontal speed and the dashboard. Neither a 0–100 time nor a complete stopping distance is implied.

## Scope transition

On a separate standalone Hoon run with Grip and Autonomous selected, the vehicle-bound response indicated Grip on 84 of 273 frames under native AutoDrive and zero of 243 manual frames including takeover. The physical input and velocity gates mean the effect is intermittent. No change in vehicle health. This confirms the scope transition only.
