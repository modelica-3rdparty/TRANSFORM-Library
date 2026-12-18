# Records and techniques for building a cycle

Working patterns from building a full balance-of-plant model from first translation
to validation. They complement `playbook.md`, which holds the rules.

## The state-points table

One row per cycle node, kept as a CSV beside the model:

```
state_id, description, plant_tag, model_variable,
p_Pa, T_K, h_J_per_kg, m_flow_kg_per_s, quality_x,
confidence, source, notes
```

Confidence tiers:

| tier | meaning |
|---|---|
| `A_nameplate` | straight from the safety analysis report or vendor data |
| `A_inferred` | computed from nameplate data and first principles |
| `B_inferred` | typical design practice |
| `B_design` | picked to make a model component work |
| `C_guess` | a guess that needs vendor data |
| `C_BLOCKER` | a guess that is actively limiting fidelity — get real data for these first |

In a table of a few dozen rows you can see at once what is load-bearing and what is a
placeholder. Record units and reference frame at entry (gauge vs absolute!).

## Build order

1. Translation passes.
2. Initialization passes (usually controller initialization and start values).
3. A stable steady state at *some* operating point, even off-design.
4. Close the energy book (a lossy sink becomes a state-bearing volume — below).
5. Tune toward design: fill the `C_BLOCKER`s, calibrate stage by stage.
6. Structural clean-up (grouping components) last: it is the lowest-risk refactor
   and is easiest to prove on a stable, energy-closed model.

## Lossy sink first, state-bearing volume second

When a closed drain route fails index reduction or initialization, a stepping stone:

```
heater drain → valve → fixed-pressure boundary   (mass leaves)
makeup source (m_flow = sum of drains) → condensate pump suction   (mass returns)
```

It is mass-closed but **energy-leaky** — on the order of a hundred MW on a large
plant's heater cascade, which biased feedwater temperature tens of kelvin low. No
heat-transfer or valve setting closes that; only routing the drain into a state-bearing volume (a drain tank with a
steam space and its own level-controlled let-down) does. Use the lossy form to get
running, then migrate.

## Controller as a temporary tuner

When a parameter's value is unknown but its target is known (a heater coefficient,
with the outlet temperature known), drive it from a PI loop and read the converged
value off. It works for a single loop with a monotonic, reasonably fast actuator→PV
path, slow integral time (60 s+), and `InitialOutput` initialization near the
expected value. It fails for nested loops, PVs with large startup transients
(integrator wind-up), and discontinuous PVs. Freeze the value once found: a PI left
holding a shell pressure ignores everything upstream of it, and its setpoint becomes
a hidden calibration that has to be re-bound in every model that uses it.

## Initialization diagnoses

- **"Initialization problem is overspecified … 1e6 = 1e6"**: two state-bearing volumes
  joined with no resistance, both with fixed initial pressure. Insert a resistance
  with non-vanishing dp, make one `SteadyStateInitial`, or use a speed-controlled pump
  instead of a pressure booster (which pins outlet pressure algebraically).
- **Initial Newton fails**: read the failing system's unknowns first
  ([dymola-sim-debug Step 3](../../dymola-sim-debug/SKILL.md#step-3--read-the-dslog-like-a-detective)).
  Typical culprits: a three-stream merge at a pump suction
  with no volume (route one stream elsewhere or give the node a volume); a pump-curve
  density guessed as zero (set `m_flow_start`); a loss element sitting on a pump
  header (playbook §2).
- **A vessel's vapour volume goes negative**: the drain is undersized for the
  transient (startup surges run well above design flow) or `level_start` leaves no headroom —
  start at the level controller's setpoint, not near full.

## Grouping components into one model

Group when components form a fixed chain, have few well-defined outside connections,
and match one physical piece of equipment; don't when they share connections with
unrelated subsystems or their parameters are tuned from outside routinely.

- Port list = the cluster's outside connections. Parameters = what the parent varies.
- A replaceable model parameter needs `redeclare` in the wrapper, not `=`.
- Propagate every start value (`p_start`, `h_start` …) or initialization breaks.
- Telemetry expressions that reached into the old components translate fine and go
  stale. Search for every reference to the old instance names.
- The grouped model must reproduce the old steady state to solver precision; prove
  it with the refactor comparison in playbook §5.
- Move the control loops that belong to the equipment into the group too, so no
  control class keeps a duplicate copy.
- Prefer a parameterized N-element component (arrays + `for` loops of `connect`) over
  fixed-count templates; stage or unit count then becomes data.

## The iteration log

One section per version: goal (one sentence), what changed, the sub-attempts that
failed and why, a before/after table of key cycle scalars, files touched. Each
attempt inside it answers **Hypothesis → Change → Measurement → Outcome → Next**,
with wall time, sim time reached, CPU integration time and the key dslog signatures
recorded separately. It lets the next session resume from "what's still open" and
keeps failed attempts from being re-run.
