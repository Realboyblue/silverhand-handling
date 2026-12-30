# Working on Silverhand Performance Handling

This repository owns the standalone CET folder `SilverhandHandling` and its documentation, build and synthetic tests. Read `Continuation.md`, `PunchCard.md` and `Provenance.md` before changing behavior. The public ancestor remains a reference.

- Keep Stock inert and preserve native controls, records, gearing, vehicle identity and other mods' files. Use per-frame impulses only for the eligible player's current vehicle. Reset continuity across every interruption. Keep car yaw assistance off motorcycles.
- Keep standalone behavior independent of other products. Keep the response lookup read-only. The separate parked selector saves only the two preferences after checking driver eligibility. Keep unknown measurements unverified. Never assume another mod can stop, steer or accelerate as predicted.
- Keep saves, telemetry, personal paths, extracted records, binaries, controller tools and game assets out of source and distribution. Tests use synthetic inputs in a disposable directory. No game launch, install, service or network operation is part of the build.
- Run `python3 test.py`, `python3 build.py`, `(cd dist && sha256sum -c *.zip.sha256)` and `git diff --check`. Review package paths, defaults and scope behavior. Keep builds under ignored `dist/`. Update change history and validation evidence for behavioral changes.
- Keep synthetic results, older research and demonstrated in-game outcomes separate. See `VALIDATION.md` for the open evaluation.
- Follow [CONTRIBUTING.md](CONTRIBUTING.md) and the [MIT license](LICENSE). Welcome better implementations and review the open issue and pull request queues during ordinary maintenance. Test and review changes before merging and verify gameplay and rollback before publishing.
- This standalone source may be public. Keep private research repositories, experiments, unpublished binaries and personal files separate. Verify Nexus downloads against the tagged ZIP and record each published file ID in Releases.md. A public source change does not authorize publishing unfinished builds.
