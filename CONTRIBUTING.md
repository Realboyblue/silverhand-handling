# Contributing

A reproducible observation is useful even without a patch. [Open an issue](https://github.com/Realboyblue/silverhand-handling/issues/new), comment on an [existing task](https://github.com/Realboyblue/silverhand-handling/issues), or fork the repository and [open a pull request](https://github.com/Realboyblue/silverhand-handling/compare) against `main`. No advance approval or personal credit requirement applies. We welcome replacements that work better.

For handling reports, include the game and CET versions, car or motorcycle, input device, preset, scope, other physics mods, expected behavior and steps to reproduce. Compare Stock on the same road when possible. Include failed attempts and separate measured results from impressions. Please omit personal paths, raw logs, saves, credentials and third-party assets.

## Where to change things

- `SilverhandHandling/silverhand_response.lua` calculates one update of vehicle response. Preserve native controls, Stock inactivity, interruption resets and the motorcycle exclusion from car yaw assistance.
- `SilverhandHandling/init.lua` handles eligibility, CET events, the overlay and saved preferences.
- `tests/` contains synthetic comparisons and a mock CET lifecycle. Add a focused case for the behavior you change.
- `distribution/README.md` is the guide shipped with the mod. The repository landing page can change independently of a published package.

## Optional CET integration

Use `GetMod('SilverhandHandling')` after initialization. Check for a missing mod or method first. For a player-requested profile switch, wait until the player is parked, both pedals are released and the overlay is closed.

```lua
local mod = GetMod('SilverhandHandling')
if mod and type(mod.configure) == 'function' then
    local saved = mod.configure({v=1, profile='grip', scope='manual'})
    -- Only true confirms that both preferences were saved and read back.
end
```

Profiles are `stock`, `grip`, `arcade`, `drift`. Scopes are `manual`, `auto`, `both`. Supply exactly the three fields shown. Call once per choice. The [player guide](distribution/README.md#optional-profile-selectors) details refusal conditions.

For a read-only check, pass `tostring(vehicle:GetEntityID().hash)` to `mod.getResponse(id)`. An eligible active frame returns a fresh table with `version=1`, `vehicleId=id`, the active `profile` and `verified=false`. Stock, an inactive frame or a different vehicle returns nil. Neither result provides calibrated acceleration or braking figures. Keep stock estimates for driving decisions. Optional control detection queries `GetMod('SilverhandAutopilot').isDriving(id)` for a boolean. Native AutoDrive takes precedence.

## Verify a change

Use the [build commands](README.md#improve-the-mod) from the checkout root. `python3 test.py` builds twice in temporary directories, checks the digest and archive paths, then runs the packaged Lua without a game. For gameplay changes, describe what was tested in the game and what still needs checking. A synthetic test alone cannot verify how a vehicle feels.

Maintainers review issues and pull requests during normal maintenance. Compare alternatives on reproducibility, player control, compatibility and measured effects. Before merging, review the diff, run relevant tests and check attribution. Before publishing, validate changed behavior in game and check the exact ZIP, removal and rollback. Keep the [MIT notice](LICENSE) and any applicable third-party notices. Contribute only material you have permission to share under those terms.
