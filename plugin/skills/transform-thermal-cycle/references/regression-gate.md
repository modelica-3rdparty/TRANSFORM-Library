# A regression gate for simulation results

How to build the harness that answers "is every result I am quoting still from the
current model?" for a Modelica package. Each rule exists because the obvious version
failed.

## Shape

- **One entry point**, one table of cases. The table is the authoritative record of
  which model, stop time, solver, tolerance and output interval belong to each case.
  If that lives in scratch scripts it is one cleanup away from being lost.
- **Two tiers.** *Benchmarks* score the model against measured data. A *smoke tier*
  is model-only: did it reach stop time, did every vessel level and pressure stay in
  band. Discover the levels by pattern (e.g. any `*level_signal.y`, bounded to
  0.02–0.98 normalised) so splitting a vessel needs no table edit.
- **Stages**: simulate (needs the licence) and plot/score (licence-free) separately,
  so scoring can be re-run anywhere.

## Staleness

- Every result records the **fingerprint of the sources it was made from**; a case
  is STALE when the current fingerprint differs. Default runs re-simulate exactly the
  stale cases.
- **Fingerprint normalized content, not mtimes.** `.mo` timestamps change on every
  tool write (Dymola rewrites files on open) and every checkout. Measured: the newest
  `.mo` was 27 min newer than a deliverable that was clean in git. An mtime gate fires
  constantly and is therefore ignored.
- The normalizer **strips a whitelist of cosmetic constructs and keeps everything
  else**: comments, `Documentation`, `Placement`/`Icon`/`Diagram` graphics, graphical
  modifiers such as TRANSFORM's `showName=`, whitespace at delimiters, line endings.
  `experiment(...)` stays significant — it defines the run. An unknown construct can
  then only cause a false STALE (a wasted re-run), never a false FRESH. The plugin
  ships one: `${CLAUDE_PLUGIN_ROOT}/scripts/modelica_norm.py`.
- **Version the normalizer basis** and record the version with every hash. When the
  basis changes, migrate old records with a *checked* step: the record must match the
  recorded commit's tree (`git archive <commit>`) under its old basis, and that tree
  must equal the working tree under the new basis. Never re-stamp by assertion.
- Vendored libraries (git submodules) enter the fingerprint by the normalized content
  of their tree at the pinned commit, read from git's object store
  (`git ls-tree -r <commit>` + `git cat-file blob`), not by commit id — a gate that
  compared commit ids flagged everything stale on a whitespace-only library commit.

## Fail loud

- **FAIL** = did not reach stop time, *or* a check could not run at all (a variable
  renamed away, a discovery pattern that matched nothing). The second kind is as loud
  as the first: a gate silently covering nothing is worse than a failing one.
- **A failed overlay is never scored.** Per-case metric files persist between runs;
  scoring them after the overlay died reports the previous run's numbers next to a red
  plot. Emit an explicit `STALE-SCORE` and exit non-zero.
- A provenance probe that swallows its own error and prints "clean" manufactures
  false confidence in exactly the case it exists for.
- An **expected-failure** flag (`expect="terminates"`) for fault studies whose point
  is to fail; otherwise they cry wolf forever.
- **Banked signals**: known, diagnosed divergences carry their *reason* in the table
  and are excluded from the status but still reported. A bank entry is a diagnosis,
  not a mute.

## Protect what you cannot regenerate

- **Bound the size of anything you load.** An unstamped 16.9 GB result file from an
  event storm passed as "up to date" and wedged five suite runs; it was blamed on WSL
  for a day. Refuse result files above a cap (2 GB worked) and treat unstamped
  results as STALE.
- Work directories holding result files are usually gitignored, so an overwritten
  baseline is gone. Give the harness a **work-directory suffix** for trial runs and
  runs on a second machine, and an **output suffix** so a one-case run cannot replace
  the canonical report. Copy baselines aside (`run_<case>_BASELINE_<date>/`) before
  re-simulating.
- **Pin the analysis environment** (a lock file). A property library feeding the
  overlays (CoolProp here) moves scores on a major-version bump; the measured
  cross-platform delta on a pinned environment was ≤4e-13 relative.

## Metrics

- Key per-signal metrics by measurement tag, not plot position.
- Report both settled-window deviation and whole-window RMSE; judge agreement on the
  settled windows, use RMSE to detect change (a timing lag inflates RMSE).
- Write the review page for a reader who did not run the suite, and keep its words as
  data next to the numbers so it regenerates with them.
