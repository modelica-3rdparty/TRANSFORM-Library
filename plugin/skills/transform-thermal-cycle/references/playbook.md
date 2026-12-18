# Building a Rankine balance-of-plant model in Modelica / TRANSFORM

A plant-independent playbook: the decisions, numerics traps and validation method
that recur when you build a secondary-side (balance-of-plant) thermal-hydraulic
model on Modelica + the TRANSFORM library.

**Scope.** Everything here is generic. No plant-specific geometry, calibration
constants or operating points appear — those belong in the host project's records
and ADRs.

**Provenance.** Distilled from one full-cycle build: a PWR secondary side
(turbine train, moisture separator/reheater, feedwater heater train, condenser,
pump banks, control system), carried from first translation through benchmark validation against measured plant transients to an exported
co-simulation FMU. Every rule below cost something to learn. Where a rule exists
because a plausible alternative failed, that failure is stated — those are the
expensive parts.

---

## 1. Architecture decisions that recur

**Pin cycle throughput with a feedwater-*flow* controller, not a pressure
controller.** Ratio or feed-forward the feedwater setpoint to steam flow. Drain-tank
or deaerator *pressure* control looks equivalent and is not: in the over-throughput
mode it is positive feedback, and it will flood the high-pressure feedwater heater.

**Every condensing or inventory vessel gets a *controlled* drain.** Feedwater
heaters, the reheater shell, the condenser, the drain tank — each needs its drain
mass flow driven by a level controller (or equivalent), never left as a passive
√Δp valve. An uncontrolled drain has two failure modes and will find one: it empties
a heat-transfer-limited shell (property evaluation crashes on the dry volume) or it
overfills. Give the drain tank a *steam space* (model it as a deaerator, not a
packed-liquid mixing volume) so its pressure is soft — a packed-liquid tank has a
violent `der(p)`.

**Model serial turbine expansion as one parameterized N-stage component**
(`nStages` + parameter arrays + a for-loop of `connect()`), not as stacked
fixed-count templates. Adding an extraction tap then becomes an array edit with no
rewiring. Watch for what the fixed-count era forces you into: artificial crossover
volumes, bypass valves and similar "make it solve" elements often exist only because
the stage count was structural. They can be retired once the constraint is gone.

**Multi-way splits use an explicit MultiPort component, not bare connects** —
bare 3- and 4-way joins are numerically fragile at the Newton initial condition, and
centralizing the `inStream` mixing fixes it. **But a TRANSFORM `MultiPort` is a
one-to-many splitter, not a junction:** every `ports_b[i]` outflow carries
`inStream(port_a)`. Wherever flow can run branch-to-branch (a crossover between two
trains, a bypass), use a bare connect *at a state-bearing volume* instead. Here a
crossover built through a MultiPort piped one train's heated water into the other
(gross power about two points high at deep part load) behind a perfectly clean
design steady state; it took an energy balance to find it. A bare 3-way join at a
volume is benign only while no branch carries inflow at low flow; when one can (a gated drain leaking
backward after a trip), feed the branches through a splitter.

**Prefer controlled (signal-driven speed) pumps over pressure-rise pumps**, and
don't stack flow resistances inside dynamic volumes.

**Layer the parameter records, with an explicit precedence rule.** Separate
nameplate/design-basis data (safety analysis report, vendor documents) from measured
operating data, and write down which wins — measured operating data should take
precedence. Put a name-mapping layer over both so component code doesn't reach into
either directly. Record *units and reference frames* at the point of entry: gauge
vs absolute pressure confusion is a silent, plausible-looking error that survives
review (it cost a real bug here, converting PSIG as PSIA).

---

## 2. Numerics: what decides whether it solves at all

### Solver choice is model- and transient-specific

Never blanket one. The per-situation table (ESDIRK / SDIRK / DASSL, and when to tighten tolerance) is in
[dymola-sim-debug Step 4](../../dymola-sim-debug/SKILL.md#step-4--pick-the-lowest-cost-fix-first);
an exported FMU inherits the annotation's solver ([dymola-fmu-cosim §1](../../dymola-fmu-cosim/SKILL.md#1-export)).

### Initialize two-phase volume node states by enthalpy, not temperature

A temperature linspace puts boiling nodes exactly at saturation with undefined
quality, and the initial condition surges. For a distributed heat exchanger, seed
converged *node profiles* (shell by enthalpy, tube by temperature) rather than
scalar endpoint values — scalar endpoint initial conditions do not move an opening
transient. Seeding the wall temperature made things worse here; test it, don't
assume it.

### Trips are coastdowns; idle pumps are gated to zero speed

**Model a trip as a coastdown, not a step** (ramp over the pump's inertia), and
**gate any standby, idle or tripped flow-controlled pump's speed to zero**
(`availability × controller output`). A minimum-speed limit alone does *not* save a
standby pump: its flow controller freezes at a deadhead speed once the check valve
shuts, and you get a Newton crash in long-settled runs — a failure that appears
hours into a simulation that was fine.

### No pump discharge check valve is ideal

A TRANSFORM check valve with
`R = eps` is an ideal switch: a pump coastdown that folds it could not be crossed on
any communication grid, lag or tolerance in an exported FMU, and a standby pump
starting against one killed a native run. Give every pump's check valve a small
finite resistance (`R = 10 Pa·s/kg` worked) — on every pump bank in the same
change. The fix went on the feed pumps only, and a later scenario died on the
condensate pumps' still-ideal valves. So when exactly co-timed events on two pumps (a
trip on one, a start on another) still abort, look for an ideal check valve on the
other bank before anything else: one such case that neither tol 1e-6 nor a 120 s
start ramp could carry ran clean once that bank's valves had a finite resistance.

### Trips need somewhere for a dead train to go

After a turbine trip, an undrained
steam train sat on the dew line in a limit cycle (~1000 phase flips in 0.1 s). Give
it a trip-gated vent. A vent on a *lumped two-phase volume* draws the **bulk
mixture**, mostly liquid, not steam: a vent sized for a given steam flow passed
about 4.5 times that mass flow and emptied the shell in under a minute. Size a
vent on liquid density and level-gate it, or make the port draw from the steam
space. (TRANSFORM's `shell.level` is in metres, not normalised — read it against
the vessel height.)

### A protection dump is sized above its duty

Sized exactly at its duty, a
high-level dump ran ~5 % short and the level kept climbing.

### A state next to a rigid `ElevationChange` is index-2

(The translation aborts in
a saturation-property derivative such as `setSat_p`.) Put the state where a flow law
separates it from the next state — a volume behind a quadratic loss, not at the
elevation element's node.

### Fence events and discontinuities

Five traps, each of which produced a distinct
and confusing failure:

1. A TRANSFORM valve's `checkValve = true` killed a trip scenario *without ever
   switching*: its dp = 0 branch is a kink plus a crossing function the solver must
   resolve. Gate the opening with a `noEvent` smoothstep on dp instead.

2. A threshold that *hovers* inside a continuous equation generates an event storm
   (this produced a multi-gigabyte result file). Sample it, or express it with
   `noEvent`.
3. A rate-limited signal composed with a limiter: compose the `min`/`max` **after**
   the rate limiter, not before.
4. A discrete `when`-step feeding a stiff feedwater loop kills the Newton solve.
   Drive a continuous `der()` state toward the sampled target instead.
5. A sampling *clock*, even an inert one, can perturb a violent transient. Where a
   firm clamp is what you actually want, prefer `noEvent` comparison over a clock.

Meta-rule from those five: **verify event machinery through the same interface the
consumer uses** — if you ship an FMU, test the event behaviour in the FMU, not just in
the source model ([dymola-fmu-cosim §3](../../dymola-fmu-cosim/SKILL.md#3-inputs-that-kill-the-embedded-solver)
also covers conditioning co-simulation inputs). And when testing whether a limiter is
railed, test at 0.999 of the rail, not 0.98.

### An idle conditional component is not inert

A never-opened emergency drain
valve, added "just in case" to a second heater, tipped a neighbouring pump's
coastdown fold. Add protection elements only where they are needed.

### A resistance goes between two volumes, never at a pump header

A nominal-loss element placed directly on a parallel-pump discharge header — its
physical position when it stands for polishers or piping — turns that header into an
algebraic node: pump curves, check valves and a square-root law with no state between
them. The initialization Newton diverged there to a nonsense pressure and a property
error, identically under three different start-value sets, so start values were not
the lever. One volume downstream (the next heater's tube side) both nodes are states
and initialization is clean. Displacing the element past a small heater costs
nothing physically.

### Wrapping a component for a new input? Check what it already carries

Pump affinity laws mean the impeller *diameter* parameter is already a continuous
head-degradation input (head scales with the square of the diameter ratio). No
wrapper, no library change. Look for the physical input before adding a synthetic
one.

---

## 3. Calibration

**Calibrate each turbine stage's Stodola coefficient to that stage's own
operating point.** Two traps, both of which produce a structural-looking ladder
offset from a single line of code:

- The nominal mass flow must be the *actual flow through that stage*, not the
  throttle total. A stage downstream of an extraction tap carries less.
- The nominal temperature must be on the **vapor** side of saturation. Setting it
  slightly *below* saturation returns the *liquid* density from the property
  library, the coefficient comes out roughly thirty times too small, and the stage
  behaves as a nearly-closed orifice that back-pressures the entire steam train.

Either error makes the whole downstream pressure ladder read low, which looks like
a deep modelling problem and is not. Solve the ladder downstream-up.

**Wiring a condenser-type component as a feedwater heater into a closed loop —
checklist.** Each item here was a distinct failed attempt:

- Put a buffer mixing volume on the feedwater cold-side outlet, or index reduction
  aborts on a saturation-property derivative.
- Put a small resistance on the extraction line.
- Match the upstream pump discharge pressure in the cold-side initial condition.
- Initialize the level controller with an explicit initial output, not steady-state
  initialization.
- Check the sign convention of your level controller's reverse-action flag against
  its actual behaviour — the documentation may be inverted.
- A condenser-type heater whose tube side is **one lumped volume** transfers heat
  on the terminal difference itself, not a log-mean: its approach is duty over
  conductance, and the inner film coefficient falls as tubes are added (per-tube
  flow drops), so doubling the tube count barely moves the approach. A plant
  heater's ~3 K terminal difference at a large duty is out of reach without a
  much longer shell — and a longer shell multiplies the inventory. Score what the
  plant measures downstream (a merged suction temperature) rather than forcing
  the heater's own outlet.
- The level buffer (transient flood margin) is a separate concern from the
  heat-transfer area. Splitting one heater into two in series with half-length
  shells lost half the shell volume, and the new heaters flooded in every runback;
  keeping the full shell length and halving `nTubes` (same total conductance) fixed
  it. Splitting into N *parallel* units is the next rule.

**Splitting a lumped vessel into N parallel units — the exact recipe.** Each unit
gets `nTubes`/N **and** shell length/N, at the **full** tube length (the tube-side
Nusselt law depends on flow per tube, so per-tube flow must not change), and every
*linear* resistance on its ports ×N. Volumes and nominal flows ÷N. Then:

- **Re-derive every protection element's duty; never divide it.** A drain-tank dump
  halved per tank railed open (about 2 % below its inflow, level still rising)
  when one tank lost its only pump — a duty the lumped tank never sees. A controller
  gain expressed in kg/s divides by N too.
- **Re-read every control law that redistributes across the node you split.** A
  share-trim that handed a railed pump's deficit to its sibling was correct on one
  shared header; after the split the sibling fed the *other* steam generator
  (a loss of tens of MW at 70 % pump capacity) and no benchmark moved, because
  none degraded one pump. The mirror case: a per-loop limit checked while one pump
  feeds both loops.
- Prove the split at N = 1 against the unsplit model (§5's refactor rule)
  before you trust N = 2.

**Schedule part-load throttle pressure from plant practice and plant data** —
typically constant rated pressure above a load knee, sliding below it. Set the knee
from measured data. A knee set defensively (to avoid a feared low-pressure-end
problem) can be plain wrong: here the feared failure was falsified by a sweep, the
real cause of the symptom was a stale steam-line pressure drop, and the correct
knee was less than half the defensive value.

**Slack-vessel level control cannot place a level, only reject drift.** If a
buffer's level drifts, that is a boundary mass imbalance — fix it at the source. On
slow tanks, prefer proportional-dominant tuning.

---

## 4. Validation method

**Force the boundary, predict everything else (measured-boundary forcing).** Impose the
measured primary-side boundary — per-loop hot-leg temperature, primary flow, load
command — and predict every secondary quantity. Do not tune secondary knobs to
match secondary measurements.

**Interrogate the comparison's construction before the physics.** This deserves its
own rule because it caught two multi-week detours here. A benchmark "miss" is
frequently an artifact of how the comparison was *built*:

- Plant tag pairs may average a live instrument with a dead leg. Check for a
  physical impossibility as the tell — here, a pump discharge column that read
  *below* the header it feeds, which no live pump can do. The model reproduced the
  same artifact because it averaged the same way.
- Tags from different time windows need not close on each other. Name the
  discrepancy; do not force it.
- Trust the authoritative source *file*, and establish which that is (a revised
  data package beats a field walkdown beats a design-basis document).
- A boundary mismatch (e.g. cooling-water intake temperature by season) masquerades
  as an internal modelling error. Match the snapshot's actual boundary first.
- For a runback benchmark, force the load command from measured *power*, not the
  command signal — plant power leads the command via feedback.
- A scenario premise the plant never runs, or a scoring window that sits on the
  model's own settling tail (fix: a long pre-roll at the initial state), reads as a
  physics residual.

**Before proposing a mechanism for a transient residual, read what the benchmark
imposes in the scored window, and trace the plant's own actuators.** Here a record
labelled as a pump trip turned out to be full flow on every pump (the flow tag was
biased), which made a heat-transfer theory moot before any run; and a part-load offset was the
feedwater feed-forward being linear where the plant's was not.

**Judge a steam generator's dryness by exit quality or enthalpy against h_g, never
by superheat.** Superheat is T − Tsat, so it reads 0 for *any* wet exit — a degraded
unit "at ~0 K superheat" was exporting 27 % moisture, and a superheat-driven limit
has no gradient there and rails at its floor.

**Close an energy or property leak at its source; never tune around it.** No
heat-transfer coefficient, valve or orifice setting closes a lossy-sink energy leak
— route the sink back to a state-bearing volume. Conversely, **a matched conjugate
variable proves its component is right**: under imposed forcing, if the outlet
temperature on the primary side matches, the heat exchanger is extracting the right
heat, and a steam-side over-prediction is an upstream measurement non-closure, not
a heat-exchanger defect. Detuning the heat-transfer coefficient to chase it will
push the matched variable off — whack-a-mole.

**Diagnose the actual fixed point before patching.** Falsify a hypothesis against
the real attractor before committing a fix. The first, most plausible fix is usually
wrong: here, an apparent primary-flow problem was a controller initialization
poisoned by an initial-condition spike; an apparent property-correlation problem was
a mis-routed lossy sink; an apparent structural pressure problem was a one-line
schedule constant.

**Build the benchmark harness as a first-class artifact, early.** Once more than
two benchmarks exist, "did I re-run everything after that change?" becomes
unanswerable by memory and gets answered wrongly. A harness worth having:

- **One entry point** that runs every case and regenerates every plot.
- **Staleness as a first-class output** — without it a stale overlay looks like a
  fresh one. Fingerprint normalized source content, not mtimes:
  [regression-gate.md](regression-gate.md#staleness).
- **A smoke tier** for every simulatable model nobody scores: does it reach stop
  time, do levels and pressures stay in band. Most models in a package have no gate
  at all until you add one.
- **Per-signal metrics keyed by measurement tag**, not by plot position, so review
  binds to signal identity.
- **Owned, versioned case definitions** — which model and which solver settings
  belong to each benchmark. If that lives only in scratch scripts, it is one
  cleanup away from being lost.
- **Banked signals**: known, diagnosed divergences carry their *reason* and are
  excluded from the pass/fail status. A gate that fires on residuals you have
  already decided not to force will be ignored within a week. Adding a bank entry
  must be a diagnosis, not a mute.
- **Fail loud.** A provenance probe that swallows its own error and reports
  "clean" is worse than no probe — it manufactures false confidence in exactly the
  situation the tool exists to detect.
- Choose the headline metric knowingly: whole-window RMSE over a transient runs
  higher than settled-window deviation, because a small timing lag reads as a large
  instantaneous error. Report both; judge agreement on the settled windows and use
  RMSE to detect *change*.

---

## 5. Working practice

**Iterate on the cheap model, validate on the expensive one.** Keep a
boundary-driven cycle-only variant (steam supply and feedwater sink as boundary
conditions) for iterating on internals; it avoids the steam generator's dynamics and
its large translation cost. Validate on the full plant.

**A refactor must reach the same design steady state as its baseline before it is
accepted**, and a default-inert addition (new inputs at healthy defaults) must be a
strict steady-state no-op against a preserved baseline result (≤1e-6). Verify it
against a stored result file, not against memory. A refactor that renames or
rescales states is compared with a rename map at **two tolerances**: t = 0 must
match exactly, and the count of differing *end-state* variables must shrink as the
tolerance tightens. Never judge by the whole-run difference count — the opening
transient dominates it (4555 → 3969 across tolerances while the end state went
937 → 84).

**A marginal scenario that "passes" can re-roll on any edit** — see
[dymola-sim-debug forensics](../../dymola-sim-debug/references/forensics.md#a-marginal-pass-is-a-property-of-the-compiled-step-sequence).

**Lumped vs un-lumped is a per-study decision, not a global one.** Un-lumping to
real parallel equipment banks is required for per-component studies and costs
wall-clock time; it can also hit index-reduction dead ends. Decide per study.

**Re-test "make it solve" hedges before treating them as permanent.** Several
artificial elements here outlived their cause — an artificial volume and a bypass
valve became unnecessary once the turbine was properly parameterized; a defensive
pressure schedule was falsified by a sweep. Flag such divergences in the code where
they live, and distinguish them from plant claims. A model that is *self-consistent*
beats a raw fit bought with offsetting errors.

**Diagnose where a residual lives; don't tune a downstream knob to paper over an
upstream root — but "upstream/out of scope" is a diagnosis to re-verify, not a bin
to park things in.** A discrepancy here was twice attributed to a known upstream
limitation and turned out, on the third look, to be a missing in-scope line
resistance. Also: check a fix's *scaling reach* before predicting its off-design
effect — a fixed pressure drop that closes a full-load gap scales with flow squared
and does essentially nothing at deep part load.

**Record decisions where future pressure will arrive** — at the code site, with the
reason. Keep an ADR trail for anything with "why is it like this?" surprise.
Description strings stay one line; detailed prose goes in the documentation
annotation.

---

## 6. Known dead ends — do not re-derive

A dead end can itself go stale. This list once carried "parallel-train
moisture-separator/reheaters fail index reduction (`setSat_p`), blocked"; months
later the split translated cleanly and the six recorded failures could never be
reproduced. **Before calling a capability impossible, run the last version that
worked**, and separate a model failure from an export failure
([dymola-fmu-cosim §4](../../dymola-fmu-cosim/SKILL.md#4-when-the-fmu-fails-and-the-model-does-not)).

- **Warm-start records** to skip a slow initial transient: attempted, failed.
- **Flattening a pump head curve** to chase a part-load offset: a flow-controlled
  pump's controller holds it near its normalized best-efficiency point at all loads,
  so the head-curve *shape* has no part-load leverage. Negative result; do not
  repeat.
- **Scalar pressure initial conditions** to move a heat-exchanger opening spike:
  no effect (the node-profile seed is what works).

---

## 7. The incompressible residual

Some things do not reduce to rules and must be carried as data: the calibration
constants (heat-transfer coefficients, nominal pressure drops, orifice sizings,
per-stage flow ladders, control targets and rate limits) and the design state
points themselves. They are path-dependent. Keep them in records and ADRs, and
accept that changing one re-opens steady-state validation.

Two honest limits worth stating in any project that uses this playbook: measured
plant data from different sampling windows need not close on each other, and a
measured boundary triple (flow and two temperatures) need not close against the
independently measured power on your property library. Name such gaps; do not
force them.
