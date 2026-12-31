# Silverhand Performance Handling

[Watch stock and Performance Grip brake side by side](https://github.com/Realboyblue/silverhand-handling/releases/download/v0.1.1-beta.1/Silverhand-Performance-Handling-0.1.1-Grip.mp4) · [Tagged build and checksums](https://github.com/Realboyblue/silverhand-handling/releases/tag/v0.1.1-beta.1)

Optional controller · [Silverhand Autonomous Driver](https://www.nexusmods.com/cyberpunk2077/mods/42838) · [source and issues](https://github.com/Realboyblue/silverhand-autopilot). This Linux/Proton alpha requires its own host and local lane graph. Native AutoDrive remains supported.

[Download 0.1.1 beta on Nexus Mods](https://www.nexusmods.com/cyberpunk2077/mods/42826) · [Player guide](distribution/README.md) · [Report a problem](https://github.com/Realboyblue/silverhand-handling/issues/new) · [Contribute](CONTRIBUTING.md)

Change how cars and motorcycles respond in Cyberpunk 2077 on PC. Choose stronger braking and corner support, a more responsive arcade setup, or a car-only drift assist. The mod applies brief forces to the vehicle you drive and leaves its tuning records alone. **Stock** stops new assistance. The vehicle keeps its momentum.

## Install and drive

Tested on PC 2.51 with [Cyber Engine Tweaks](https://www.nexusmods.com/cyberpunk2077/mods/107). No other Silverhand product is required.

1. Quit the game. Back up any previous `SilverhandHandling` folder and extract the [release ZIP](https://www.nexusmods.com/cyberpunk2077/mods/42826?tab=files&file_id=197843) into the game root. Check the [published digest](Releases.md).
2. Park, open the CET overlay and choose **Silverhand Performance Handling**. New installs start in **Stock** and **Manual**. Try **Performance Grip** first.
3. Close the overlay and drive above about 11 km/h. Compare the same bend in Stock. Disable overlapping physics assists, including legacy Cinematic, when comparing.

| Preset | Effect |
| --- | --- |
| Stock | No new assist forces. Other installed tuning remains active. |
| Performance Grip | More turn-in, braking and lateral correction. |
| Arcade Performance | Stronger acceleration, braking and high-speed support. |
| Drift | Experimental support for powered slides you initiate. Motorcycles stay stock. |

Choose **Manual** for your own driving, **Autonomous** for supported AutoDrive sessions, or **Both**. For removal, park, choose Stock, quit and remove only `bin/x64/plugins/cyber_engine_tweaks/mods/SilverhandHandling/`. Restore your previous folder to roll back.

The [gameplay measurements](Measurements.md) cover a Type-66 Hoon, an Archer Hella and a motorcycle. They are single comparisons. Sustained drift, bike balance, compatibility and vehicle-specific tuning need more testing. [Offline tests](VALIDATION.md) exercise the code with synthetic inputs.

## Improve the mod

Fork it, extend it, or propose a better implementation. We welcome test reports, documentation and pull requests. Start with [one compatibility check](https://github.com/Realboyblue/silverhand-handling/issues/4), or help with [vehicle-specific tuning](https://github.com/Realboyblue/silverhand-handling/issues/1), [motorcycle handling](https://github.com/Realboyblue/silverhand-handling/issues/2) or [drift recovery](https://github.com/Realboyblue/silverhand-handling/issues/3).

Run from the repository root with Python 3.10+ and LuaJIT, Lua 5.4 or its shared library.

```sh
python3 test.py
python3 build.py
(cd dist && sha256sum -c Silverhand-Performance-Handling-0.1.1.zip.sha256)
```

The build produces a game-root ZIP under `dist/`. See [Contributing](CONTRIBUTING.md) for the two CET integration calls and how to test changes. The original code and documentation are [MIT licensed](LICENSE). Keep the copyright and permission notice when redistributing copies or substantial portions. See [credits](ORIGIN.md) and [source history](Provenance.md). No game assets or third-party framework binaries are included.

## Choosing Silverhand mods

Install only the features you want. Keep one driving controller and one handling system active. Each standalone project lists its own framework requirements.

| Project | Purpose | Compatibility |
| --- | --- | --- |
| [Who's Driving?](https://www.nexusmods.com/cyberpunk2077/mods/42823) | Driver appearance and seating | Optional. Use one camera and seat replacement. |
| [Johnny Personality](https://www.nexusmods.com/cyberpunk2077/mods/42825) | Trip dialogue | Optional. Works with native AutoDrive. |
| [Performance Handling](https://www.nexusmods.com/cyberpunk2077/mods/42826) | Assists native handling | Choose this or Vehicle Dynamics. |
| [Vehicle Dynamics](https://www.nexusmods.com/cyberpunk2077/mods/43006) · [source](https://github.com/Realboyblue/silverhand-vehicle-dynamics) | Jolt hybrid beta for five player cars | For manual driving. Remove Performance Handling and other force writers first. |
| [Autonomous Driver](https://www.nexusmods.com/cyberpunk2077/mods/42838) | Experimental Linux/Proton route planning and control | Start with stock handling. Performance Handling is optional. Keep the public driver separate from Vehicle Dynamics. Only a private pair has been tested. |
| Night City Proving Grounds | Standalone driving and test course | In development for stock driving. No Silverhand controller required. |
| [Original Johnny Takes the Wheel](https://www.nexusmods.com/cyberpunk2077/mods/42418) | Legacy combined release | Keep it in a separate profile. |
| Night City Traffic Intelligence | Ambient traffic research | Deferred. No dependency. |

### Upgrading from the legacy release

Park, exit the game and stop the old host. Back up the current profile. Follow the removal guide for the exact legacy version before installing individual components. Keep the original archive for rollback. Avoid deleting shared framework folders.

When reporting a compatibility problem, include game and mod versions, vehicle, input device, enabled components and the steps that reproduce it. Keep saves and personal paths out of public reports.
