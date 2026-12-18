---
name: dymola-fmu-cosim
description: Export a Modelica model from Dymola as an FMU, run it under fmpy or another co-simulation master, and check or sanitize the unit before handing it over.
when_to_use: fmpy aborts when I change an input mid-run; the FMU dies at fmi2DoStep; the FMU fails but the model runs; DYNStackData_ undeclared; the export licence is busy; one FMU with Windows and Linux binaries.
---

# Dymola FMU export and co-simulation

From exporting and delivering a stiff thermal-hydraulic plant model as a co-simulation
FMU and running it under `fmpy` on Windows and Linux. Simulation debugging of the
model itself is `dymola-sim-debug`; licence and WSL environment problems are in its
`references/environment.md`.

## 1. Export

- **`fmiType = "csSolver"`**: co-simulation with Dymola's own solver (the one in the
  model's `experiment` annotation). Plain `"cs"` (CVODE) translated fine and then failed
  the C build with `'DYNStackData_' undeclared` in `initializeDataNew` — identical
  across two Dymola versions, Linux/gcc and Windows/MSVC, `GlobalOptimizations` 0 or 2,
  sparse solvers on or off;
  `csSolver` built cleanly. The exported unit inherits the annotation's solver and
  tolerance, so check them before exporting.
- **One unit for every platform**: `Advanced.FMI.CrossExport = true` on a **Windows**
  Dymola gives win32 + win64 + linux64 binaries. On Linux it errors (no cross-compiler)
  and you get linux64 only.
- **Drive the Windows export from WSL** with one command; no GUI session needed. The export
  script is your own: a short Python script that calls Dymola's `translateModelFMU`.
  ```bash
  powershell.exe -NoProfile -Command "& '<Windows python.exe>' '<your export script>' --model <Pkg.Model> --out '<D:\scratch\dir>'"
  ```
  The Windows Python needs the Windows install's Dymola wheel.
- **Export to a scratch directory**, check it (`unzip -l unit.fmu | grep binaries/`
  shows every platform), run it, and only then copy it over the delivered unit. A
  failed export must not be able to leave a broken deliverable.
- **The export licence is a separate feature with its own seat count**
  (e.g. `DymolaBinaryModelExport`). Your own headless simulation sessions can hold
  it and keep it for minutes after they exit (a 600 s linger was measured). Check it
  before exporting: `lmutil lmstat -f <feature> -c <port>@<licence host>` (on WSL,
  the Windows `lmutil.exe`). Export after your last simulation session has been gone
  for longer than the linger, and poll-and-retry instead of failing.

## 2. Run

- **List the unit's real names first** (`fmpy.read_model_description`, or a harness
  `--info`). Exports differ: inputs may be top-level or prefixed by the instance that
  owns them, and a defaulted `input Real` may be classified as a tunable parameter.
  `fmpy` applies both kinds as start values, so `start_values={...}` works for either.
- **Start values set the initial state; an input signal changes mid-run.** For a trip
  at t = 400 s, pass a time table as `input`, not a start value.
- **A harness must say when a signal is missing.** One silently dropped a panel when an
  internal path was renamed, so two units reported different panel sets and nobody
  noticed. Prefer curated output variables over internal paths, and print
  `n/a <- signal NOT in this FMU` instead of skipping.

## 3. Inputs that kill the embedded solver

Co-simulation masters deliver inputs piecewise-constant. A step landing near a
discontinuity (a check valve folding shut on a pump coastdown) aborts the step.

1. **Condition the input inside the model**: a first-order lag on each availability or
   degradation input (time constant a few seconds). Finer communication steps and
   tighter tolerance do not fix it.
2. **Do not rely on `fmpy`'s input-derivative interpolation** (`set_input_derivatives`):
   it did not work here. The in-model lag is the reliable form.
3. **No ideal check valves** (`R = eps`) in the exported model, on any pump bank:
   [transform-thermal-cycle playbook](../transform-thermal-cycle/references/playbook.md#no-pump-discharge-check-valve-is-ideal).
4. **A step that dies at `fmi2DoStep` because a communication point lands exactly on
   a fold: change the communication interval so no point lands there.** Here a
   coastdown's fold sat on every grid of 2, 3, 5 and 10 s; 4, 4.5, 6 and 7 s all
   threaded the identical trajectory. Tolerance, input lag and coastdown shape did not
   help, because the failure is the solver restart at the fold. A different interval,
   not a finer one — and a re-export can move the fold back onto the grid, so make the
   test case that relies on the interval fail loudly when it does.
5. A trip on one pump co-timed with a start on another that still dies → an ideal
   check valve on the other bank (same playbook rule as item 3).
6. **Verify event machinery through the FMU**, not only in Dymola. A `sample()` clock
   that was harmless natively perturbed a violent transient in the unit.

## 4. When the FMU fails and the model does not

Separate the model from the export before concluding anything. Run the same case
natively. If it runs, the export is the problem: a capability recorded as "physically
impossible" here ("one pump cannot feed full load") was really a broken export, and a
demo had already been deleted on that verdict. Keep archived exports: running the last
unit that worked is licence-free, and native runs of `git archive <commit>` trees bisect the model side in minutes.

## 5. Is the delivered unit still current?

Write a provenance sidecar at export (`<unit>.fmu.provenance.json`: model, FMI type,
commit, the binary's sha256, and a sha256 per source of its **normalized** content),
and check it licence-free on every test run. Design rules and failure verdicts are in
[references/provenance.md](references/provenance.md); the normalizer is
`${CLAUDE_PLUGIN_ROOT}/scripts/modelica_norm.py`.

## 6. Sharing a unit outside your organization

A Dymola black-box FMU is clean **only in `modelDescription.xml`**. Its binaries keep
every class path, component name and description string — plant names, document IDs,
measured values. `hideFromBrowser` did not remove them. Dymola's manual applies
concealment to *encrypted* libraries, which needs a licence option — untested here.

- Build a sanitized model whose class and component names are generic, and keep the
  mapping back to the real names on your side.
- Scan **every file in the unpacked FMU**, binaries included, against a list of your
  identifying patterns (`unzip` it, then `strings -n 4 <binary> | grep -iE '<patterns>'`)
  before calling it clean. Keep the pattern list out of anything you send.
