# Silverhand Performance Handling

**0.1.1 · Cyberpunk 2077 PC**

A standalone Cyber Engine Tweaks (CET) handling mod for Cyberpunk 2077 on PC. Drive the car or motorcycle yourself. No Silverhand driver, additional controller, service or other mod is required beyond CET. Tested on game 2.51 with a compatible CET build.

## Install and drive

1. Quit the game. Verify the ZIP against its adjacent SHA-256 file. Back up any existing `SilverhandHandling` folder outside the game.
2. Extract the ZIP into the game directory. Check for `bin/x64/plugins/cyber_engine_tweaks/mods/SilverhandHandling/init.lua` and `silverhand_response.lua` beside it.
3. Start the game. While parked, open the CET overlay and find **Silverhand Performance Handling**. Fresh installs start with **Stock** and **Manual**. Try **Performance Grip** first.
4. Close the overlay. Accelerate normally beyond 3 m/s (about 11 km/h). Compare the same bend and braking point in Stock. Opening the overlay pauses the assists. The panel shows the status just before it opened.

| Selection | What the driver can expect |
| --- | --- |
| Stock | Stops all new handling impulses. Existing vehicle tuning stays in effect. |
| Performance Grip | Moderate help turning into a bend, stronger service braking, more lateral correction and a small boost under power. |
| Arcade Performance | Strongest turn-in, acceleration, braking, lateral correction and high-speed load. Start with room to adjust. |
| Drift | Cars only. Less rear correction during a developing powered slide. Enter a bend at 8–25 m/s, turn and apply power. The assist follows existing slip. Lift or straighten to start recovery. Bikes remain stock. |

**Manual** covers the player at the controls. **Autonomous** covers native AutoDrive and an optional Silverhand Autopilot reporting control of this exact vehicle. **Both** includes those two cases. A third-party controller that appears to the game as manual input can also receive Manual assists. Choose Stock when comparing controllers. A detected companion with an invalid control signal suspends assistance.

Only the selected profile and scope are stored in local `preferences.txt`. A failed write leaves the selection active for this session. There is no gameplay log, network access or control binding.

## Optional profile selectors

An optional CET companion can request a saved selection once the player has parked. The regular overlay works independently.

```lua
local handling = GetMod('SilverhandHandling')
local accepted = handling and handling.configure and
    handling.configure({v=1, profile='arcade', scope='manual'})
```

Pass exactly three fields. Profiles are `stock`, `grip`, `arcade` or `drift`. Scopes are `manual`, `auto` or `both`. Only `true` confirms the save and matching readback. A successful request clears the previous motion baseline. A failed save leaves the current session selection in place and attempts to restore it on disk. Check the panel before restarting if a warning appears.

Call once per requested change with the overlay closed. The player must be the driver of a stationary, upright car or motorcycle, under manual control with both pedals released. The speed tolerance is under 0.05 m/s in three dimensions. Requests are refused during menus, combat, scene physics, relevant quickhacks, low vehicle health, AutoDrive or active Silverhand Autopilot, or while legacy RoadPilot is detected. The API never issues driving commands or polls a preferences file. The separate `getResponse(id)` lookup still reports only active, unverified metadata. It cannot confirm a parked selection.

## Behavior and limits

- The game keeps its own steering, pedals, gearing, driven wheels, springs and friction settings. The mod adds brief impulses at the current chassis. It never writes vehicle records, changes a transform or holds a control. Stock leaves other installed physics mods active. Disable overlapping power, gravity, drift, grip and legacy Cinematic assists before comparison because forces can add up.
- Extra power depends on measured acceleration, throttle, pitch, corner load and slip. It fades at high speed. Native differences survive through delivered power and motion. The mod does not identify front, rear or all-wheel drive or override the differential. Added braking follows actual deceleration under service brake. No acceleration assist starts the vehicle from rest.
- Turn-in tapers into directional damping as speed rises. A car can receive a balanced yaw couple during turn-in and slide recovery. Bikes retain native steering and roll with lateral support only when lean and turning agree. Suspension support damps vertical motion relative to pitch and adds limited straight-line load. It does not measure wheel contact forces or replace spring rates.
- Stops on a missing driver, changed vehicle, unsupported class, unsafe attitude, airborne state, scene physics, relevant quickhacks, low health, abrupt movement, reverse, a long frame, menus, shutdown or lost eligibility. A fresh baseline is required after an interruption. A queued impulse and existing momentum cannot be taken back. Brake normally.
- No traffic sensing, path planning, crash prevention or automatic drift initiation. Drift, bike balance, custom vehicles and crests need further checks.

## What was checked

- Manual Type-66 Hoon with the same 2.55-second accelerator input. Stock peaked at 70.8 km/h, Grip at 74.1 and Arcade at 78.3. Grip reduced peak sideslip in one steering test but finished a little farther off heading.
- Manual Archer Hella. Stock needed 2.45 m to slow from 8 to 4 m/s. Arcade needed 1.69 m over the same speed band.
- A motorcycle reached 11 m/s from 4 m/s in 0.624 s on Stock, 0.546 s on Arcade and 0.618 s after returning to Stock.

Single comparisons, different road grades and timing. These figures do not predict the gain on another vehicle. Grip was active during a native AutoDrive check and disengaged on takeover. Autonomous performance and sustained drift remain unverified.

## Remove or roll back

Select Stock and stop safely. Quit the game and remove only `bin/x64/plugins/cyber_engine_tweaks/mods/SilverhandHandling/`. Restore a previous complete folder or extract its known-good ZIP to roll back. Delete this mod's `preferences.txt` while the game is closed to reset settings. No game database, saves, global bindings or other Silverhand directories need restoration.

## Source and verification

Run `python3 test.py` from the source root with Python 3.10+ and LuaJIT, Lua 5.4 or a Lua 5.4 shared library. The tests build and extract a temporary preview and exercise its Lua without the game. Run `python3 build.py` and then `(cd dist && sha256sum -c Silverhand-Performance-Handling-0.1.1.zip.sha256)` to package and check the five-file ZIP. The source includes `VALIDATION.md` with controlled comparisons and untested cases. See `ORIGIN.md` for attribution and `CHANGELOG.md` for scope.
