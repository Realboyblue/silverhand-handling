# Continuation · 0.1.0 · 2026-12-29

This is a standalone private preview. No game session or installation was used. The source tree and build are independent of the original combined driver and sibling repositories. See ORIGIN.md for lineage, VALIDATION.md for evidence and PunchCard.md for open work.

`SilverhandHandling/init.lua` owns the CET adapter, overlay, preference file, eligibility guards and event queue. `silverhand_response.lua` computes motion and continuity state without engine handles. Profile and scope changes clear state, as do ownership changes and invalid samples. A stable baseline is required before any force. Existing impulses are transient and actual momentum remains.

Optional interface version 1 uses `tostring(vehicle:GetEntityID().hash)`. The read-only call `GetMod('SilverhandHandling').getResponse(id)` returns a fresh table with `version=1`, `vehicleId=id`, `profile` equal to `grip`, `arcade` or `drift`, and `verified=false` on an eligible active frame. It returns nil for Stock, a different ID or inactivity. Consumers must retain stock numerical assumptions. The optional reverse query `GetMod('SilverhandAutopilot').isDriving(id)` reports a boolean. Native AutoDrive takes precedence. Missing companion is supported. Ambiguous companion state suspends effects.

Run `python3 test.py` and `python3 build.py` locally. The distributable and its checksum are generated in `dist/`. Only two Lua files, README, CHANGELOG and ORIGIN ship under the mod's own directory. To release, synchronize the version in the runtime, builder and docs, rerun tests, verify the exact archive, and complete the outstanding gameplay checks before submitting the draft for approval. Keep prior complete packages for rollback. No publication, push or gameplay validation has occurred.

The highest-risk gaps are actual CET API and event behavior, game timing, power and shift feedback, high-speed damping, yaw couple strength, motorcycle lean, and catching an already developing slide. The synthetic results cannot establish real handling gains. Check Stock first, then Grip. Preserve failed comparisons.
