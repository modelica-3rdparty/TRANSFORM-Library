# Forensics: marginal results, bisects, wedged runs

## A marginal pass is a property of the compiled step sequence

A stiff scenario that only just gets through a hard moment (a trip, a check-valve
fold) passes because of the exact sequence of steps the integrator takes. Any edit
that changes the compiled model — even one that leaves every equation's meaning
unchanged, such as a refactor or a new default-inert parameter — re-sorts the
equations and re-rolls that sequence. The same scenario can then fail (or pass) for
reasons that have nothing to do with the edit.

Before blaming an edit:

1. Collect the Newton-failure **times** from the dslog of the failing run and of the
   baseline run, counting both forms (`Failed to solve nonlinear system` and
   `error was detected at time`). For dslogs over ~200 lines, have a
   log-filtering subagent extract both lists with their times.
2. If the baseline already had recovered failures clustered at the same moment, the
   scenario was marginal before the edit. Fix the marginality (a smoother gate, a
   state behind a flow law, a finite check-valve resistance), not the edit.
3. Read the failing system's unknowns (`varnames_` after its tag in `dsmodel.c`).

## A bisect that does not replicate the failing call is not a bisect

Same model, solver, tolerance, **output interval** and stop time as the failing run.
Three "passes" in a row were artefacts of the call, not of the model: two ran at
tol 1e-5 instead of the failing 1e-6, and the third lacked the failing run's 10 s
output grid and stopped short — the step sequence differed enough to miss the
failure. Drive the bisect
through the same harness entry point as the failing case (one case, forced re-run,
writing to a separate work directory), never a hand-typed `simulateModel`.

Bisect *before* starting a multi-hour validation pass, and never edit the model while
one is running: the pass may translate some cases before and some after the edit.

## A wedged run is read, not restarted

When a run or a test suite stops making progress, find out what it is doing first:

```bash
ls -l /proc/<pid>/fd          # which files it holds
cat /proc/<pid>/fdinfo/<fd>   # pos: how far through a file it has read
```

A suite that "hung" for a day, blamed on WSL, was loading a 16.9 GB result file from
an event storm; `fdinfo` showed it at once. Restarting WSL would not have
fixed it. The lasting fix, a size cap on what the harness loads, is in
[regression-gate.md](../../transform-thermal-cycle/references/regression-gate.md#protect-what-you-cannot-regenerate).

**Before killing a Dymola process, make sure it is yours.** `ps -C dymola` lists
every session's Dymola on the machine, including other agents' and a queued test
run's. Check `/proc/<pid>/cwd` and the parent process (`ps -o ppid= -p <pid>`), then
kill by PID. Never `pkill -f <pattern>`: the pattern also matches the shell running
the `pkill`, and any other session whose command line contains it. Do not
`wsl --shutdown` to clear a wedge — it kills every session at once.
