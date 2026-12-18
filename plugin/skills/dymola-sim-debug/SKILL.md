---
name: dymola-sim-debug
description: Diagnose and fix Modelica simulations run from Dymola that translate but then crawl, stall or abort, and Dymola environment faults on WSL or Linux.
when_to_use: simulation stalls with thousands of rejected steps; step size is too small; dslog full of state events or IF97 negative pressure; a scenario fails after an unrelated edit; the test suite looks frozen; too complex for the current license after the computer slept.
compatibility: Requires Dymola (Python interface), Modelica + TRANSFORM library, WSL/Linux
---

# Dymola simulation triage skill

A debugging playbook for Modelica models that translate fine but simulate slowly or stall. Built from a real run on a steam Rankine balance-of-plant model, where switching the solver from `Esdirk45a` to `Dassl` reduced wall time from 535 s → 38 s with **no model changes**.

**Not this skill:** a TRANSFORM cycle that will not translate or initialize, or solves to the wrong state → `transform-thermal-cycle`; exporting or running an FMU → `dymola-fmu-cosim`.

**Dymola won't start, starts slowly, or refuses a model it ran yesterday?** That is the environment, not the model: read [references/environment.md](references/environment.md) first (licence route, interface version, Windows Dymola from WSL).

## Core principle

**Run before you read.** A 5 minute `ps`-and-`tail`-the-dslog session beats two hours of source-code archaeology. The dslog tells you *exactly* where the integrator is unhappy.

## Step 0 — Is the model already under test? Use the test runner first

If the model has a DSTF test (DynamicSystemsTestingFramework; TRANSFORM's tests live in TRANSFORM-UnitTests),
run that test before writing a driver. It translates and simulates with the stored settings and compares
against the stored baseline, so you learn in one command whether the model, the tool or your change moved:

```
cd <TRANSFORM-UnitTests checkout>
uv run --quiet --project <DSTF checkout> dstf --config ReferenceResults/testing.json run \
  --backend Dymola --filter '<model id>' --work-dir ~/.cache/<dir> --no-browser
```

- `--backend Dymola` is Linux Dymola; it matches the `Dymola/linux` baselines. One test takes about 35 s,
  almost all of it translation.
- `--filter` is a glob, not a regular expression, and only the last `--filter` counts: list several tests in
  one glob, one comma-separated list or an `@file`.
- Keep `--work-dir` on the Linux disk, not `/mnt/<drive>` and not a small `/tmp` RAM disk.
- Windows Dymola (the `Dymola/windows` baselines) and OpenModelica lanes have their own traps: see
  [references/environment.md](references/environment.md#running-dstf-tests-from-wsl).

No test covers it, or the test passes and the problem is elsewhere: carry on with Step 1.

## Step 1 — Set up the driver

You need a Python driver that loads dependencies, translates, simulates, and captures wall time + diagnostics. Reuse one if your project has it; otherwise write one with these ingredients:

- Bootstrap `sys.path` with the Dymola Python wheel. On WSL/Linux it ships inside the Dymola install, e.g. `/opt/dymola-<version>-x86_64/Modelica/Library/python_interface/dymola-<version>-py3-none-any.whl`. Pip-install or extract the wheel once to a cache dir and add that dir to `sys.path`.
- Pass `dymolapath=/opt/dymola-<version>-x86_64/bin64/dymola` explicitly — the auto-finder doesn't work on Linux.
- Open `TRANSFORM/package.mo` and any other dependencies *before* `translateModel`.
- Wrap `translateModel` and `simulateModel` in `time.perf_counter()` and dump a JSON summary.
- Read result `.mat` files with a Modelica-aware reader (`DyMat`, or `scipy.io.loadmat` on the v4 MAT format Dymola writes) to extract trajectories. A helper that reads only the `Time` vector tells you how far the sim got without loading every signal — invaluable for spotting a stall.

Translate-time flags worth setting up front (some need `Advanced.UI.TranslationInCommandLog := true` to be visible):

```
Advanced.Define.GlobalOptimizations := 2;
Advanced.Translation.SparseActivate := true;
Advanced.Translation.SparseActivateIntegrator := true;
Advanced.Translation.SparseActivateSystems := true;
Advanced.PrintFailureToDifferentiate := true;
```

Sim-time flags:
```
OutputCPUtime := true;
Advanced.Debug.LogStorePerformance := true;
```

## Step 2 — Establish the baseline and confirm the symptom

Run the model unchanged at the user-claimed configuration. While it runs, watch:

- `read_mat_time_extents(path)` — sim time progress.
- `tail -f dslog.txt` — what the integrator is complaining about. An event storm makes the dslog huge: once it passes ~200 lines, hand it to a subagent that filters logs and act on its verdict instead of reading it into context.
- `ps -o pid,etime,pcpu -p <dymola pid>` — wall time + idle vs. busy.

Wait for either completion or 2-3 minutes of obvious stalling. Don't sit through the full 535 s if `read_mat_time_extents` shows no progress for 90 s.

## Step 3 — Read the dslog like a detective

Categorize the warnings. For a dslog over ~200 lines, give a log-filtering subagent these categories to count (with their sim times) rather than reading the log yourself:

- `Failed to solve nonlinear system using Newton solver. During initialization at time: 0` → bad start values. Homotopy is invoked next; if it lands somewhere physically wrong, the integrator inherits the mess. Fix: derive consistent `*_start` values from nominal data, or set `energyDynamics=SteadyStateInitial` on accumulating volumes.
- `IF97 medium function tsat called with too low pressure (p = -X Pa)` → a port pressure went negative. Almost always a transient overshoot caused by either a stiff regularization seam (regSquare/regRoot2) or an integrator that picks too large a step on a state event. Look at the **specific port** named in the stack — that tells you which subsystem is the culprit (e.g. `vol_feedWaterPump.port_b[1]` points at the FW-pump path).
- `Solver cannot take another step because the step size is too small` → terminal abort, integrator gave up. Comes after many rejections; usually means the model needs an event-aware solver.
- `Number of state events: NN` in the integrator summary — > 20 in the first few seconds is a smell, especially if you're using a high-order RK method (Esdirk, Radau).
- `Room to allocate string` / `Integrator failed to start model` → an assert or warning whose condition is expanded per cell of an array. Reduce it to one scalar Boolean.
- The run stands still at t = 0, or takes tiny steps, in a wide pipe with almost no flow → suspect the detailed friction model; try a nominal linear one before touching the thermal side.
- The translation log says `sets of dynamic state selection`, and the run is slow without failing → look for a wall with no heat capacity (`energyDynamics = SteadyState`). TRANSFORM's conduction volumes ask for their temperatures as states (`StateSelect.prefer`) whatever the energy balance, and Dymola may then choose states while it runs. On each such `Conduction_1D` set `materials(T(each stateSelect = StateSelect.never))`, and only there: a wall that stores heat needs its states. Seen in one plant model: 13 runs took 3722 s of CPU with it, 8251 s without; in a pipe with a steady wall (10 volumes), integration 0.11 s against 0.53 s and the largest nonlinear system 147 against 227 equations. The result is the same once past the start; with a free start (`DynamicFreeInitial`) the first seconds can differ, because the start then comes from other states. A workaround, until the library chooses by `energyDynamics` itself.
- **Newton failures come in two forms — count both.** `Failed to solve nonlinear system` is a hard failure; `error was detected at time` is a *recovered* one. Four runs were once called clean on the first count alone. To see what a failing system solves for, take its tag from the dslog and read the `varnames_` list after that tag in `dsmodel.c` (or the comment beside it in `dsmodel.mof`) — the unknowns name the subsystem.

## Step 4 — Pick the lowest-cost fix first

In rough priority order — try cheapest first, escalate only if needed:

1. **Solver swap — in whichever direction the model needs.** One flag, and often *the* fix, but the right answer is model- **and** transient-specific; never blanket one solver across a package.
   - **Event-heavy, moderately stiff** (boundary-driven cycle, many check-valve/pump events): `Esdirk45a` → `Dassl`. Esdirk45a rejects steps catastrophically when state events fire; Dassl (BDF + native event detection) absorbs them at ~1 ms each. **In one test this took a model from "stuck at 125 s of sim time" to "completes 25 000 s in 9.4 s of CPU time".**
   - **Very stiff, with large two-phase dynamics** (a once-through steam generator, a full plant): the opposite. Dassl crawled and died in the steam-generator cold start; `Esdirk45a` ran the steady state and `Sdirk34hw` at tol 1e-5 the transients (load-follow, runback, trip; one case wanted 1e-6). Tighten to ~1e-6 for an up-ramp that crosses a saturation boundary.
   - In the same package, the cycle-only bench (no steam generator) wanted Dassl for an up-ramp, because the ramp walks every check valve through its opening seam and Esdirk45a crashed there.
   - Keep the method and tolerance per case in a table (the model's `experiment` annotation, or the test harness), not in your head. An FMU exported with `csSolver` inherits that annotation's solver ([dymola-fmu-cosim §1](../dymola-fmu-cosim/SKILL.md#1-export)).
2. **`Advanced.Define.GlobalOptimizations := 2`** plus the sparse-activate trio. Cuts translation overhead and helps Dymola exploit sparsity in the Jacobian.
3. **Disable `checkValve` on pumps that don't actually need check-valve behavior.** `checkValve=true` introduces dead-zone state events, and the pump's flag has no resistance. Turn it off on pumps the network always runs forward. Where reverse flow can physically happen, replace the flag with a discharge check valve that has a finite R ([playbook](../transform-thermal-cycle/references/playbook.md#no-pump-discharge-check-valve-is-ideal)) or a `noEvent` dp gate ([playbook](../transform-thermal-cycle/references/playbook.md#fence-events-and-discontinuities)).
4. **Switch `Pump` (with `der(m_flow)` inertia + `FlowOn` dead-zone) to `Pump_Controlled`.** The controlled variant is purely algebraic in m_flow, removing the worst state event source for free. With several `FlowOn` pumps in a cycle, Dassl keeps the events cheap; for Esdirk-class solvers replacing them is the next step.
5. **Improve start values** — after reading the failing system's unknowns (Step 3): a node with no state between pump curves, check valves and a loss law fails identically under any start values, and the fix is structural ([transform-thermal-cycle playbook](../transform-thermal-cycle/references/playbook.md#a-resistance-goes-between-two-volumes-never-at-a-pump-header)). Otherwise, derive `*_start` from the network equations rather than typing them by hand. Use `homotopy(actual, nominal)` on closure relations so init can ramp from the trivial nominal solution.
6. **`SteadyStateInitial` on big accumulating volumes** that should start at equilibrium. Cuts the init transient that dumps large mass-flow imbalances into the cycle.

## Step 5 — Validate steady-state

Read the last ~30 % of the trajectory and report mean / std / min / max for the user's "essentially steady" signals (e.g. `total_Q_MW`, drum pressure, generator power). If std/mean > a few percent, the controllers haven't settled — extend the run or note it.

## Step 6 — Keep a running log

Log every attempt in the iteration-log format of [transform-thermal-cycle build-records](../transform-thermal-cycle/references/build-records.md#the-iteration-log).

In comments, mark the speculative changes:
- `// FIXME(perf): describe what was slow and what the fix is`
- `// TODO(refactor): minor perf hazards left in place`
- `// DEBT: workaround until a proper init scheme exists`

## Step 7 — When results are marginal, or a run wedges

Read [references/forensics.md](references/forensics.md) when:

- a scenario passes or fails after an edit that should not matter (a marginal pass is a property of the compiled step sequence);
- you are about to bisect a failure (a bisect that does not replicate the failing call exactly is not a bisect);
- a run or a test suite stops making progress (read what it is doing before restarting anything).

## Anti-patterns

- Editing `Modelica.*` (the standard library) — never. The user's setup may, and usually does, prohibit it.
- Editing TRANSFORM library files when the same fix can go in your own package.
- Adding `noEvent`/`smooth(0,...)` reflexively. They paper over crossings that the solver may need to see; better to pick a solver that handles events well. The exception is a discontinuity with no physical meaning inside a stiff loop (a valve's check-valve kink, a hovering threshold): there a `noEvent` smoothstep gate, or a `sample()`d threshold, is the fix — see [transform-thermal-cycle playbook](../transform-thermal-cycle/references/playbook.md#fence-events-and-discontinuities).
- Reaching for solver tolerance loosening before fixing model-side issues. Loose tol can mask numerics bugs.
- Sleeping in monitor scripts to "watch progress" — use `read_mat_time_extents` once per 30 s, not per-second polling.
- Re-translating after every model change — Dymola caches translation per model. Reuse a working `dymosim` if you only changed simulation parameters.
