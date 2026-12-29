# Working on Silverhand Performance Handling

This repository owns the standalone CET folder `SilverhandHandling` and its documentation, build and synthetic tests. Read `Continuation.md`, `PunchCard.md` and `Provenance.md` before changing behavior. The public ancestor remains a reference.

- Keep Stock inert and preserve native controls, records, gearing, vehicle identity and other mods' files. Use per-frame impulses only for the eligible player's current vehicle. Reset continuity across every interruption. Keep car yaw assistance off motorcycles.
- Keep standalone behavior independent of other products. Keep the response lookup read-only. The separate parked selector saves only the two preferences after checking driver eligibility. Keep unknown measurements unverified. Never assume another mod can stop, steer or accelerate as predicted.
- Keep saves, telemetry, personal paths, extracted records, binaries, controller tools and game assets out of source and distribution. Tests use synthetic inputs in a disposable directory. No game launch, install, service or network operation is part of the build.
- Run `python3 test.py`, `python3 build.py`, `(cd dist && sha256sum -c *.zip.sha256)` and `git diff --check`. Review package paths, defaults and scope behavior. Keep builds under ignored `dist/`. Update change history and validation evidence for behavioral changes.
- Preserve clear distinctions between synthetic results, inherited research and demonstrated in-game outcomes. Josh authorizes independently verified standalone beta publication. Keep GitHub private. See `VALIDATION.md` for the open evaluation.

Josh has authorized Nexus publication of this standalone mod and independently validated refinements. Keep the source repository private and the original legacy page intact. Never publish the independent driver under this authorization. Verify downloaded bytes against the tagged ZIP and record each file ID in Releases.md.
