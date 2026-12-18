# FMU provenance: is the delivered unit still the current model?

An FMU is a frozen copy of the model. Once a handoff exists, every model edit raises
the question "does the unit still match?", and nobody answers it by hand.

## The sidecar

Written by the export script, next to the unit, tracked in git with it:

```json
{
  "basis": 1,
  "model": "Pkg.Systems.Plant",
  "fmi_type": "csSolver",
  "commit": "<HEAD at export>",
  "dirty": false,
  "fmu_sha256": "<sha256 of the .fmu bytes>",
  "sources": {"Pkg/Systems/Plant.mo": "<normalized sha256>", "...": "..."},
  "submodules": {"submodules/Lib": "<normalized tree hash at the pinned commit>"}
}
```

Hash sources with `${CLAUDE_PLUGIN_ROOT}/scripts/modelica_norm.py` (`fingerprint`);
what it strips and keeps is in
[regression-gate.md](../../transform-thermal-cycle/references/regression-gate.md#staleness).
Its `check <sidecar> <root>` compares only the listed sources and reads UNKNOWN while
the sidecar has `submodules`, which it does not verify.

## The check (licence-free, seconds; run it in every test/benchmark invocation)

| verdict | meaning | fails? |
|---|---|---|
| FRESH | every source hash matches | no |
| STALE | sources moved; **name the files** so a person can judge reach, then re-export | yes |
| UNKNOWN | no sidecar, or the sidecar's `fmu_sha256` is not the binary sitting there (someone else's export) | yes |
| ABSENT | no unit on this machine | no |

## Rules that each came from a failure

- **Content, not mtimes; vendored libraries by content; migrate a basis change by
  checking, never by re-stamping** — the canonical rules are in
  [regression-gate.md](../../transform-thermal-cycle/references/regression-gate.md#staleness).
  For a sidecar, either migration check failing means re-export.
- **The fingerprint, not the recorded HEAD, is the source identity.** An export from a
  dirty tree describes a tree no commit has; record the dirty flag, and when migrating,
  name the commit whose tree actually matches.
- **Excluding a package needs a guard.** Excluding a `Tests` package (no unit can use
  one) stopped a documentation fix there from flagging the unit, but the check must
  verify on every run that no other source references that package — and compare
  everything if one does.
- **A backfill is labelled.** Reconstructing a sidecar for a pre-gate unit from a
  commit's tree is honest only if stamped as reconstructed (`recorded_by:
  backfill:<sha>`) everywhere it is quoted. Prefer re-exporting.
- **Share the implementation.** The export script that writes the sidecar and the gate
  that reads it import one module, so they cannot drift.
