# Origin and attribution

This implementation descends from Realboyblue's Project Silverhand in the RoadPilot repository. Source review used the following immutable revisions.

| Source | Reuse in this preview |
| --- | --- |
| `silverhand-v0.9.3-beta` at `716cd18fc69f4a715350cff2f18e32f79b0b8d71`, public Project Silverhand 0.9.3, Nexus 42418 file 196776 | Public baseline. The Cinematic layer originated at `9cd216e358be6a1633c6f3f298f6a4738b0dfa2d`. |
| `driver15/cinematic/handling.lua`, blob `d48837c859c7212db936bf8bd11fcee5366b51e3` at that tag and the later research tip | Adapted virtual front/rear velocities, speed-preserving lateral rotation, powered rear release, predictive catch, bike lean checks and high-speed vertical load. |
| Same tag, `driver15/dynamics.lua`, `driver15/fullsend/force.lua`, `driver15/adaptive/response.lua` | Adapted event construction, opposed yaw impulses, orientation and mass guards, per-vehicle continuity and combined-load limits. |
| `silverhand-independent` at `8aacabcabe78027e109af481a5d61d42a89ea0fc`, `independent/observer.lua`, `solo/Physics.md`, `solo/physics.py` (blob `cdb130a2d346ce57a0fa9cc369eed59c1a14cfce`) | Read-only driver, menu and pedal checks. Aggregate fitted vehicle response informed independent car/bike comparison fixtures for shifts, acceleration, drag and service braking. |

Bernard contributed design review to the earlier handling work as recorded in `driver15/cinematic/Research.md`. Historical Cinematic gameplay results belong to the earlier combined driver. The autonomous route sweeps, speed targets, obstacle logic, personal trials and incumbent integrations were left in that repository.

The standalone profile calibration, scope and lifecycle, pedal-conditioned assistance, heave damping, overlay and test harness are specific to this preview. No other mod packages, game assets, extracted records, telemetry, game binaries or personal files are included. No third-party redistribution rights are assumed.
