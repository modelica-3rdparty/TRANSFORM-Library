# Instructions for AI coding agents

This repository is TRANSFORM, a released Modelica library for thermal-hydraulic and nuclear systems.
Other people's models depend on it, so a change must not break them without warning.

## What is where

- `TRANSFORM/`: the library. Modelica tools load only this folder.
- `plugin/`: agent skills for using and changing TRANSFORM (Claude Code and Codex). The skill
  `modelica-library-pr` is the full procedure for a change to the library.
- Tests and their reference results are in a separate repository,
  [TRANSFORM-UnitTests](https://github.com/WyrdLab/TRANSFORM-UnitTests), run with DSTF
  (DynamicSystemsTestingFramework). New regression tests go into its `TRANSFORMTest` library.

## Rules for every change

- Read [CONTRIBUTING.md](CONTRIBUTING.md) first; reviews start from [REVIEW.md](REVIEW.md).
- Follow `TRANSFORM.UsersGuide.Conventions`, the style guide inside the library: names, units,
  documentation.
- A new class also goes into its package's `package.order`, at the place it should appear.
- Deprecate, don't delete: a renamed or moved class keeps its old name working until a stated
  release; the conversion rule comes with that release. A removed class moves to `TRANSFORM.Obsolete`.
- New behaviour is opt-in. Existing results do not change unless changing them is the point; then
  say which, and why, in the pull request.
- Every change gets a line in [CHANGELOG.md](CHANGELOG.md); every bug fix gets a test that fails
  without it.
- Library documentation stays short and general: no measurements, issue links or project names.
- Do not tune start values from a simulation: write them as expressions of parameters.
- Dymola is the reference; a change is tested in Dymola and OpenModelica. Change the library for
  OpenModelica only when the result is plain, standard Modelica and no harder to read; check first
  how the Modelica Standard Library and Buildings handle the same pattern. Otherwise leave the code
  alone, mark the test as not running in OpenModelica, with the reason, and draft a report to
  OpenModelica. A maintainer decides whether the report is sent.
- Generic models hold no code for one medium. A fault or limit of a medium is repaired in that
  medium, or in a component made for it.
- Apply a fix to every class of the family that shares it, not to one. Keep diffs small: do not
  let a tool re-save files you did not change (Dymola rewrites annotations and formatting).

## Checks

- A change to `TRANSFORM/`: the conversion guard (CONTRIBUTING.md, Conversion guard) and the tests
  that use the changed classes, in Dymola and OpenModelica.
- A change to `plugin/`: `python3 plugin/check_skills.py`.
