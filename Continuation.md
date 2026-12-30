# Continuation · 0.1.1 · 2026-12-29

[Silverhand Autonomous Driver](https://www.nexusmods.com/cyberpunk2077/mods/42838) is a separate experimental alpha. Keep native AutoDrive independent and route controller reports to its [source and issues](https://github.com/Realboyblue/silverhand-autopilot).

The [0.1.1 beta](Releases.md) is live on Nexus. The source tree and build are independent of the original combined driver and sibling repositories. See ORIGIN.md for lineage, VALIDATION.md for evidence and PunchCard.md for open work.

`SilverhandHandling/init.lua` owns the CET adapter, overlay, preference file, eligibility guards and event queue. `silverhand_response.lua` computes motion and continuity state without engine handles. Profile and scope changes clear state, as do ownership changes and invalid samples. A stable baseline is required before any force. Existing impulses are transient and actual momentum remains.

Optional interface version 1 uses `tostring(vehicle:GetEntityID().hash)`. The read-only call `GetMod('SilverhandHandling').getResponse(id)` returns a fresh table with `version=1`, `vehicleId=id`, `profile` equal to `grip`, `arcade` or `drift`, and `verified=false` on an eligible active frame. It returns nil for Stock, a different ID or inactivity. Consumers must retain stock numerical assumptions. The optional reverse query `GetMod('SilverhandAutopilot').isDriving(id)` reports a boolean. Native AutoDrive takes precedence. Missing companion is supported. Ambiguous companion state suspends effects.

Version 0.1.1 adds `GetMod('SilverhandHandling').configure({v=1,profile='arcade',scope='manual'})`. Request only from an idle player-driver with the overlay closed. Confirm a literal true before proceeding. A true result confirms that the two settings were saved and read back. Impulse delivery requires a separate check. Use a separate Stock request between trials and confirm active response during eligible motion. No change to the handling calculations. See README for failure behavior.

Run `python3 test.py` and `python3 build.py` locally. The distributable and its checksum are generated in `dist/`. Only two Lua files, README, CHANGELOG and ORIGIN ship under the mod's own directory. To release, synchronize the version in the runtime, builder and docs, rerun tests, verify the exact archive, and validate changes in isolated gameplay. Keep prior complete packages for rollback.

The highest-risk gaps are actual CET API and event behavior, game timing, power and shift feedback, high-speed damping, yaw couple strength, motorcycle lean, and catching an already developing slide. The synthetic results cannot establish real handling gains. Check Stock first, then Grip. Preserve failed comparisons.

## 0.1.1 live follow-up

See Measurements.md for initial 2.51 manual trials. Independent Hoon test with no sibling installed. Stock and Arcade were switched through the overlay and preferences verified. Shot-to-shot throttle and grade differences preclude broad tuning claims. Keep runtime profile metadata unverified for controller calibration. No tuning edits from these trials.

## 0.1.1 RC1

Freeze the manual experience after the standalone Hella and Hoon checks and the optional motorcycle comparison. See Measurements.md for intervals and limitations. The car used a consistent private quicksave with pre-existing damage. Both trials were incident-free. Keep the tested response code unchanged. Existing frame-rate evidence does not warrant applying the alternative cadence calculation. Public attribution is in ORIGIN.md and full source references are in Provenance.md. The game receives the same Lua bytes as in the tests. The independent controller must keep Stock numerical assumptions. Remaining optional modes and further vehicle work have their own validation queue.

## Initial public beta

The only runtime change from v0.1.1-rc.1 is the CET status string. Compare the ZIP Lua entries to RC1 and retain the release tag. The autonomous scope transition check on an isolated Hoon is in Measurements.md. It provides no numerical driving coefficients.

## Released on Nexus

[Beta 0.1.1](https://www.nexusmods.com/cyberpunk2077/mods/42826), file 197843, tag `v0.1.1-beta.1`, source `7cbbfde534`. Verified the public ZIP against the build. See [release checksums](Releases.md).

## Optional independent controller

The public beta ran in Grip with Autonomous scope on a Hoon alongside private Autopilot alpha.3. The companion was active for 4,738 samples. Grip reported active for 3,296 of those and for zero of the 296 sampled after handback. Native AutoDrive remained off. The operator restored Stock and Manual while parked. This checks activation and handoff only. The ride missed its destination. No verified response coefficients or pace comparison follow from these counts.


## Community maintenance

Before opening the standalone repository, the remote advertised `main` at `a1a560c` and four annotated tags. The audit enumerated all reachable objects with `git rev-list --objects`, inspected every tree and path with `git ls-tree -r`, and checked object contents and metadata with `git cat-file`. This covered 7 commits, 12 trees, 51 UTF-8 file revisions and 4 tags across 19 filenames. The author, committer and tagger used GitHub noreply addresses. Credential and local-path checks found no sensitive matches. Long strings were identified as package names, game paths or API identifiers. No saves, raw telemetry, proprietary game files, framework binaries, external modules or bundled third-party assets were found. Published comparisons contain aggregate gameplay results.

The permission and attribution review covered [credits](ORIGIN.md), [provenance](Provenance.md), the project history and dependency boundaries. The handling code descends from the project’s own Cinematic work. No competing source license or bundled external code was identified. The [MIT license](LICENSE) covers original project work. It grants no rights to the game or external tools.

The repository landing page now points to the live Nexus listing. The original release guide is preserved in `distribution/README.md`. Rebuilding with `python3 build.py` retained the exact [0.1.1 ZIP digest](Releases.md) and both Lua files stayed identical to `v0.1.1-beta.1`. `python3 test.py` passed, including deterministic packaging, synthetic comparisons and mocked lifecycle checks.

The [issue queue](https://github.com/Realboyblue/silverhand-handling/issues) contains four starter tasks. Review new reports and [pull requests](https://github.com/Realboyblue/silverhand-handling/pulls) during normal maintenance. Validate alternatives against the same baselines, keep required notices and publish only after testing. See [the punch card](PunchCard.md#community-work) for the completed Nexus link and permissions checks.

## Public access verification

Before the visibility change, a second audit through [the community documentation commit](https://github.com/Realboyblue/silverhand-handling/commit/94fd5b9661e564e7c5406d6853abbdffc0739648) covered 8 commits, 14 trees, 59 file revisions across 22 paths and the same four annotated tags. No sensitive files or conflicting license terms were found.

After the switch, anonymous HTTPS Git and the public GitHub API returned the same `main` commit, `94fd5b9`. The [repository metadata](https://api.github.com/repos/Realboyblue/silverhand-handling) returned HTTP 200 with public visibility, MIT license recognition, forking allowed, Issues and pull requests enabled, and pull request creation policy `all`. Unauthenticated requests to both lists returned HTTP 200. Four [open issues](https://github.com/Realboyblue/silverhand-handling/issues) had the help wanted label, [issue 4](https://github.com/Realboyblue/silverhand-handling/issues/4) also had good first issue, and the [pull request list](https://github.com/Realboyblue/silverhand-handling/pulls) was empty. Only `main` was advertised as a remote branch.

## COMM-04 · 2026-12-29

Reloaded the [Nexus listing](https://www.nexusmods.com/cyberpunk2077/mods/42826) after saving. Verified both destination URLs for the repository and issue tracker. The expanded permissions matched the complete MIT notice after normalizing whitespace. Game and third-party rights remain separate. The [legacy listing](https://www.nexusmods.com/cyberpunk2077/mods/42418) links all three modular releases and all four repositories. The downloads are unchanged.
