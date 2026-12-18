---
name: transform-thermal-cycle
description: Build, split, calibrate and validate a thermal-hydraulic plant cycle (turbines, heaters, drain tanks, pumps, steam generators) in Modelica with the TRANSFORM library.
when_to_use: feedwater heater level drains to zero; a heater floods in a runback; index reduction aborts at setSat_p; initialization problem is overspecified; turbine extraction pressures all read low; a pump or turbine trip kills the run.
---

# Building a thermal-hydraulic cycle on TRANSFORM

Rules and diagnoses from one full Rankine balance-of-plant build (the steam side of a
power plant, carried from first translation to validation and an exported FMU). Most
transfer to any TRANSFORM steam or water cycle.

**Not this skill:** a model that translates and runs but is slow, stalls, or whose
Dymola will not start → `dymola-sim-debug`. Exporting or running an FMU →
`dymola-fmu-cosim`.

## References

- [references/playbook.md](references/playbook.md) — the full rulebook: architecture,
  numerics, calibration, validation, working practice, known dead ends. Read §2 before
  touching events, pumps or valves.
- [references/build-records.md](references/build-records.md) — the state-points table,
  build order, lossy-sink stepping stone, PI-as-tuner, initialization diagnoses,
  grouping components.
- [references/regression-gate.md](references/regression-gate.md) — designing the
  benchmark/smoke harness and content-based staleness. The normalizer it describes is
  `${CLAUDE_PLUGIN_ROOT}/scripts/modelica_norm.py`.

## Symptom → first move

| symptom | first move |
|---|---|
| Translation aborts in index reduction on a saturation call (`setSat_p`) | Heater cascade checklist (playbook §3): buffer `MixingVolume` on the feedwater outlet, small resistance on the extraction line. Or a state beside a rigid `ElevationChange` — move it behind a flow law. |
| "Initialization problem is overspecified" | Two fixed-pressure volumes joined with no resistance (build-records). |
| Initial Newton fails at a pump header or a merge | A loss element on a pump header, or a bare multi-way join with no volume. Read the failing system's unknowns ([dymola-sim-debug Step 3](../dymola-sim-debug/SKILL.md#step-3--read-the-dslog-like-a-detective)) before changing start values — three start-value sets failed identically. |
| A vessel empties (property crash) or floods | Its drain is not level-controlled, or the drain/dump is sized at (not above) its duty, or `level_start` leaves no headroom. |
| Steady state off design, pressure ladder low everywhere | Stodola calibration per stage: nominal flow = that stage's own flow, nominal T on the **vapour** side (below Tsat returns liquid density, Kt ~30× small). Solve the ladder downstream-up. |
| Feedwater comes back cold, energy book doesn't close | A lossy sink leaking energy; route it to a state-bearing volume. No coefficient fixes it. |
| A trip or pump transient kills the run | Coastdown not step; standby pump speed gated to 0 by availability; no ideal (`R = eps`) check valves; `checkValve=true` replaced by a `noEvent` dp gate; a vented dead train (playbook §2). |
| Event storm, multi-GB result file | A hovering threshold in a continuous equation — `sample()` it, or use a `noEvent` comparison where a firm clamp is wanted (a sampling clock perturbed a violent trip); `min`/`max` after a rate limiter, not before. Or an undrained dead steam train limit-cycling on the dew line — vent it. |
| Model disagrees with plant data | Interrogate the comparison before the physics (playbook §4): dead-leg averages, biased tags, the boundary actually imposed, scoring on the settling tail. |

## Before a structural change (splitting, grouping, re-plumbing)

1. Save a baseline result of the current model at the design steady state.
2. Split by the exact recipe (playbook §3): `nTubes`/N and shell length/N at the full
   tube length, linear resistances ×N, volumes and nominal flows ÷N.
3. Re-derive each protection element's duty for the new configuration; never divide.
4. Re-read every control law that redistributes flow across the node you split.
5. A `MultiPort` only splits; any path where flow can run branch-to-branch (crossover,
   bypass) is a bare connect at a state volume.
6. Prove N = 1 against the baseline: t = 0 exact, end-state differences shrinking with
   tolerance (two tolerances), ≤1e-6 for default-inert additions.
7. Then run the trip and runback scenarios, not just the steady state — a marginal
   scenario can re-roll on any edit ([dymola-sim-debug forensics](../dymola-sim-debug/references/forensics.md#a-marginal-pass-is-a-property-of-the-compiled-step-sequence)).

## Validating against plant data

- Force the measured boundary (the heat source's temperature and flow, load command from
  measured **power**) and predict everything else; never tune secondary knobs to
  secondary measurements.
- Judge on settled windows; use whole-window RMSE only to detect change.
- A known, diagnosed residual is banked with its reason — and re-verified later, not
  parked: one residual, twice attributed to an out-of-scope upstream limit, was on the
  third look a missing in-scope line resistance.
- Judge steam-generator dryness by exit quality, never by superheat.

## Keep in the project, not here

Calibration constants, design state points, plant tags and every plant-specific
decision belong in the project's own records and ADRs. They are path-dependent:
changing one re-opens steady-state validation.
