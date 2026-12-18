---
name: modelica-library-pr
description: Take a change to a released Modelica library (TRANSFORM and its TRANSFORM-UnitTests, tested with DSTF) from an issue to a merged pull request — baselines in every tool and OS, proof that results did not change, independent review, the results table, plots, merge and branch cleanup.
when_to_use: opening or updating a TRANSFORM or TRANSFORM-UnitTests pull request; recording or accepting baselines; proving "no result changes"; adding a regression test or tracked variables; running the Windows lane; "are we ready to merge"; merging a library PR.
---

# A library change, from issue to merge

The library is released: other people's models rely on it. Opt-in by default, results unchanged
unless changing them is the point, and every claim in the PR measured.

## Two rules over everything

1. **After the last code change, rerun the checks.** A result from before it does not count; say
   which edits came after a run, even if they are text only.
2. **What was not run goes into the question itself**, not only into the PR text. A PR was once
   offered for merge without its Windows run, which only its table showed.

## Checklist

1. **Read the whole issue.** A branch or fix that comes with it is one example, not the answer.
   Recommend before building; ask only what would change what you do.
2. **Check published practice and other libraries** (the Modelica Standard Library, Buildings) and,
   for a numerical method, its dynamic error: steps, ramps, jumps, cost. Say what was found in the PR.
3. **Prototype on a copy**; report the numbers; let the maintainer choose the form. Use plain, narrow
   interfaces: pass only what is needed, helper functions in a functions package with full
   documentation, the standard library's function where one exists. No corrections for special
   situations that a user would have to remember.
4. **Build on a worktree**, branch cut from `main` (never stacked on another PR; if it must be,
   retarget before the base merges). Documentation short and general: no measurements, issue links
   or project names. CHANGELOG line against the last release. Same fix across the whole family of
   models.
5. **Tests** go into the test library (TRANSFORMTest), examples into the library. Track values the
   model computes, not ones a boundary fixes, with 2–6 variables per test. You choose them; the
   review checks them and the PR lists them. Removing a scored variable is yours only when it no
   longer exists or another tracked variable covers it better (the PR says which); any other
   removal, and any loosened tolerance, waits for the maintainer's yes. An example without a
   `UnitTests` block or spec entry is not a test. Each test's description ends with its status:
   "validated (reference: <the outside source>)" or "regression-locked only"; a PR or page claims
   a result is right only with that reference. A constant signal scores solver noise: make the
   example exercise it, do not loosen its tolerance.
6. **If a fix changes results: two commits.** Commit 1 adds the tracked variables and re-records
   every lane on unchanged main; commit 2 is the fix and must explain each baseline that moves.
7. **Review once, with fresh eyes** (a person or a fresh agent session that did not write the change), and have it plant bugs. Fix real defects and
   false claims; close cheap test gaps; list the rest.
8. **Linux lanes:** record new baselines in Dymola and OpenModelica, score them again without
   `--accept`, then the whole library in Dymola on main and on the change, and `dstf diff`.
9. **Windows lanes, before the PR is offered:** the same baselines in Dymola and OpenModelica, and
   the whole library in Dymola. A baseline recorded on one OS only shows as a failure on the other.
10. **Other checks:** the conversion guard, Dymola's pedantic check of new and changed classes (it
    leaves its flag on: reset it), a scan of the diff for names that must not be public (projects, plants, people), `git status` clean in both trees.
11. **Plots if any baseline or result moved** — before and after, in the PR.
12. **Validation page:** add or update the page of the changed part in TRANSFORM-UnitTests
    `docs/validation/` (index in its README): what it computes, its equations, the tests that check
    it by name, and a figure. Current method only, never what was wrong; history stays in the
    CHANGELOG and PRs. A change with no method to describe (wording, a test-only fix) says why in the
    table row. It can ride in the tests PR.
13. **Open** the library PR, then the tests PR that names it. Merge on the maintainer's word each time,
    library first. Then, in separate commands: confirm MERGED and that the branch tip is the merged
    head; delete the branch; confirm the issue closed; compare main's tree hash with the tested
    branch.

## Commands

Run from the UnitTests worktree. `$DSTF` = `uv run --frozen --quiet --project <DSTF checkout> dstf`.
Work dirs on a local disk. `--parallel` no higher than the Dymola licences you have.

```
# which tests use a class (all of them, not only its package)
$DSTF --config ReferenceResults/testing.json --source-path <lib>/TRANSFORM uses <Class>

# library examples / the test library, one lane; add --accept to record
$DSTF --config ReferenceResults/testing.json --source-path <lib>/TRANSFORM run --no-browser \
  --backend Dymola --filter @<file> --work-dir <dir> --parallel 2
$DSTF --config TRANSFORMTest/Resources/ReferenceResults/testing.json run --no-browser \
  --backend OpenModelica --filter @<file> --work-dir <dir> --parallel 2

# whole library on main (a git archive copy) and on the change, then every variable of both
$DSTF ... --source-path <main copy>/TRANSFORM run ... --work-dir full_main
$DSTF ... --source-path <lib>/TRANSFORM       run ... --work-dir full_change
$DSTF diff main=full_main change=full_change

$DSTF summary main=<dir> change=<dir> --base main          # the results table
$DSTF baseline diff <rev1> [<rev2>] --reference-root <UnitTests>/ReferenceResults --details
$DSTF plot main=<dir> change=<dir> -o <dir>                 # plots of what moved
python3 <UnitTests>/scripts/check_conversion.py --library <library root>   # starts Dymola
```

- The test library's config loads the library from `../../../../TRANSFORM-Library` relative to its own
  folder: put a link to the library worktree there.
- An OpenModelica whole-library run needs `--source-path` on the Linux disk (from a Windows drive it
  times out in hundreds of tests).
- Two branches that both add tests conflict at the end of `test_spec.json`: merge the entries with a script.
- A renamed scored variable gives "Not scored: variable ... not found in the baseline": rerecord it.
- `dstf diff` "names only in change" is new variables, not moved values.
- Filters, Windows lanes and their traps: [dymola-sim-debug environment](../dymola-sim-debug/references/environment.md#running-dstf-tests-from-wsl).

## The results table

Right after the PR's first paragraph. One row per check, cells as passed/run; a check that was not
run keeps its row and says "not run".

| Check | Result |
| --- | --- |
| Dymola Linux, all tests | n of n |
| Dymola Linux against main | identical / noise / n moved, from `dstf diff` |
| Dymola Windows, whole library | n of n |
| New tests, four lanes | |
| Conversion guard, pedantic check | |
| OpenModelica whole library | run or not run |
| Validation page | added / updated / not needed (why) |

Below it: cost with the feature off (equation counts against main, measured), what it is, limits as
documented, and what the review found. A `main` column needs a real run of main.
