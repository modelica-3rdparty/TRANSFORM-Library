---
name: transform-modeling
description: Build a Modelica model with the TRANSFORM library and get it to translate and simulate in Dymola or OpenModelica — pick classes, wire fluid and heat components, set start values, and fix the first failures; then give it a readable diagram. Also for reviving an old model on the current TRANSFORM, and for changing or reviewing TRANSFORM's own classes.
when_to_use: build a model with TRANSFORM; change or review a TRANSFORM class; which TRANSFORM class do I use for a pipe, volume, pump, tank, wall or boundary; "class not found" or "component type specifier not found"; initialization problem is overspecified; a TRANSFORM model stops early or ends at t = 1 s; an old TRANSFORM model no longer translates; a model has no diagram (every component at the origin) or new parts need placing in a drawn one.
---

# Building models with TRANSFORM

Ships with the TRANSFORM library and matches its version (Modelica Standard Library 4.x). Every
`TRANSFORM.` class name in these skills is checked against it (`plugin/check_skills.py`).

## The method

1. **Find the nearest examples first.** `tm_index.py search "<words>"` over the library's
   tested examples; open the one or two closest and copy their structure, not their numbers.
   An example is a pattern, not a recipe: change what your problem needs.
2. **Check every class name before you use it.** `tm_class.py <Dotted.Name>`. A miss prints
   the nearest real names and the members of the deepest package that exists. Invented or
   outdated names are the most common failure in agent-built Modelica.
3. **Start with the smallest piece that can run:** boundary → one component → boundary.
   `tm_run.py check`, then `tm_run.py simulate` to the stop time. Only then add the next piece,
   one at a time, and rerun after each. When a run breaks, the last addition is the suspect.
4. **A run is done only when it reaches the stop time** and the outputs make physical sense:
   sign, magnitude, the direction of each trend. "Simulation successful" alone is not proof.
5. **Say what you assumed.** Any value the request did not give (a correlation, a node count,
   a resistance, the solver settings), name it in your answer with the reason. That includes the
   values you did not type: each start value you set, and each library default you left in place
   that can change the result (an initialization or dynamics option, a volume or level offset).
   Read the parameters of every component you used for those. A vague request is answered, not
   refused: choose a value an engineer would accept, preferably the nearest example's, and say so.

## Confidence tags

Every rule carries one: **[verified]** — seen in more than one model or tool and fixed or
tested in this project; **[once]** — seen in one model; **[hint]** — reasonable, not yet
checked. A hint never overrides what a run shows you.

## Rules

Model structure
1. **Alternate state and flow at fluid connections.** A volume (and a pipe end with
   `exposeState_* = true`) sets pressure at its port; a resistance, pump or pipe end with
   `exposeState_* = false` sets mass flow. Two pressure-setting ports joined directly make an
   overspecified or ill-posed system, and which start value the tool keeps is not under your
   control. Put a resistance between them. [verified — library Connectors guide; tool-dependent
   start values seen in two systems]
2. **Declare the medium once at the top** (`package Medium = ...;`) and use that name in every
   `redeclare package Medium = Medium`. Mixed media across a connection fail late and obscurely.
   [verified — library Conventions/Examples]
3. **Add `inner TRANSFORM.Fluid.System system`** when components read system defaults (pipes,
   pumps, tanks). Override per component, not in `system`. [verified — library System docs]
4. **Boundaries have `nPorts` and an array `ports[]`;** set `nPorts` to the number of
   connections and connect `ports[1]`, `ports[2]`, ... Two connections on one fluid port form a
   junction outside the volume: the fluid bypasses it. [verified]
5. **Geometry and closure relations are replaceable models:** `redeclare model Geometry = ...
   (dimension=..., length=..., nV=...)`, `redeclare model HeatTransfer = ...`. Read the
   geometry class to see which inputs it computes from which. [verified]
6. **`nParallel` divides the port flow among identical copies.** Values read inside the
   component are for one copy; multiply by `nParallel` yourself. [verified — library nParallel guide]
7. **Don't use classes that extend `TRANSFORM.Icons.ObsoleteModel` or live in
   `TRANSFORM.Obsolete`** in new models; see references/classes-to-avoid.md. [verified]

Start values and initialization
8. **Start values are parameter expressions or a tool option, never numbers tuned from a
   simulation** (`p_start = p_sink + rho*g*H`, not `p_start = 15494850`). [verified — maintainers' rule]
9. **Fixed-initial pressure states joined without a resistance overspecify initialization**
   ("Initialization problem is overspecified"). Insert a resistance with real pressure drop, or
   make one side steady-state or free. [verified]
10. **Distributed components count from `port_a`.** `mediums[1]` sits at `port_a`, whichever
    way the pipe points; know which end is `port_a` before reading a node.
    [verified — pipe code: `port_a.h_outflow = mediums[1].h`]
11. **Geometry computed in an `algorithm` section (or bound to a user function / array
    comprehension) silently loses the wall's start temperature** — the wall starts at the
    material reference temperature. Write geometry as equations. [verified — both tools]

Running
12. **Check the last time reached, not the success message.** OpenModelica executables ignore
    `-override=stopTime`; Dymola's scripted `simulateModel` ignores the model's `experiment`
    annotation entirely — stop time 1 s, Dassl, tolerance 1e-4 — unless you pass each value. A
    stiff model can then fail under Dassl that runs fine with its own method. `tm_run.py` reads
    the annotation and reports the last time. [verified — both tools]
13. **Run-time warnings at solver trial points are normal; the run failing is not.** IF97
    "too low pressure" or CoolProp "invalid inputs" at a rejected step can be recovered from.
    Read the first warning's function stack to see which component asked. [verified]
14. **A test that tracks only values its boundaries fix proves nothing.** When you choose
    outputs to check, pick values the model computes. [verified] Call a model or test
    *validated* only when it is compared with an outside reference that it names: a published
    case, a textbook or analytic answer, measured data, or another code's benchmark. Otherwise
    it is *regression-locked only*: it runs and has not changed. Agreement with a finer grid of
    the same model is verification (discretization error), not validation. [rule — maintainers]
15. **A guard (`max(T, 0)`) goes inline, with a bound that changes no physical value.** Dymola
    treats a variable's `min` as proven and can compile a guard inside a function away.
    [verified — Dymola]
16. **Check a workaround in every tool you will run it in.** [verified]
17. **A series of conductances is written linear in the unknown:** `UA = A/(1/a1 + 1/a2)`.
    [once — Dymola diverged with the other form]
18. **A fluid node of zero size uses steady-state balances.** [once — OpenModelica]
19. **A value that only reports is written so it cannot stop the solver.** `integer()`, `floor()`
    or `if x > 0` on a time-varying value make an event (the solver stops and restarts)
    at every crossing, even when nothing reads the result: `TurboPump`'s output
    `region = integer(...)` cost 16,319 events and 297 s in a run that took 2 events and 79 s
    without it (`abs()` and `sign()` are defined event-free). Leave such outputs out, or make them `Real` and wrap them in `noEvent(...)` (an
    `Integer` can change only at events); keep events for the jumps the physics needs.
    [once — OpenModelica]

Reviving an old model
20. **Translate first and fix names in error order;** most breaks are renamed or removed classes
    and parameters. TRANSFORM declares 0.5 and 1.0 models convertible with no changes, so there
    is no automatic conversion; removed classes and their replacements are listed in the
    library's `CHANGELOG.md` and `Resources/Scripts/Conversion/Removed_*.txt`. [hint]
21. **A model that needs another library (ExternalMedia, ...) fails before TRANSFORM is even
    reached;** the first error names the missing package. That is not a TRANSFORM fix. [verified]

Diagram
22. **Give a model you built a diagram, as a separate pass after it runs:** describe the
    arrangement in the relation language; `tm_layout.py` places, routes, scores and writes
    the annotations. Hard problems must be 0. The model's own inputs go on the left edge and
    outputs on the right, as MSL and TRANSFORM draw them (`"edge"` hint to change it).
    Component centres go on a 20-unit grid (`--pitch`, 0 for off); an input or output on
    its edge only along the edge (across it the border rule places it). See
    references/diagram-layout.md. [verified]
23. **Never re-lay a model that already has a diagram unless asked;** to add parts to a
    drawn model, use `tm_layout.py extend` (existing placements and lines stay byte-identical;
    a line whose end is off its connector is only reported unless `--repair-ends` is given;
    `--free a,b` re-places named parts with their lines, only when asked). [verified]
24. **Relations order components, they do not align them;** say `same_row` / `same_column`
    when alignment matters. [verified]

## Learned something?

A lesson for these skills comes as an issue or pull request; `CONTRIBUTING.md` in the library
says where it goes.

## Scripts

All in `${CLAUDE_SKILL_DIR}/scripts/` (Python 3, no packages; `tm_layout.py` also needs omc,
and Node or Dymola to route lines); `--library` points at the folder holding `TRANSFORM/` (or
set `TRANSFORM_LIBRARY`). Details: `scripts/README.md`.

| need | command | exit |
|---|---|---|
| does this class exist? | `tm_class.py TRANSFORM.Fluid.Volumes.SimpleVolume` | 0 found, 1 not (prints near matches) |
| examples like mine | `tm_index.py search "pipe wall heat"` (after one `tm_index.py build`) | |
| translate only | `tm_run.py check MyModel --extra <dir of MyModel.mo>` | 0 ok, 1 errors |
| translate and run | `tm_run.py simulate MyModel --extra <dir> [--tool om]` | 0 reached stop time, 1 translate failed, 2 stopped early or the tool reported failure, 3 setup, 4 timed out, 5 script error |
| diagram: starter hints | `tm_layout.py hints-template MyModel --extra My.mo -o hints.json` | |
| diagram: place, route, write | `tm_layout.py place MyModel --extra My.mo --hints hints.json --render out [--apply]` | 0 no hard problem, 1 hard problems (nothing written) or a check refused the write, 2 model already drawn, 3 setup |
| diagram: add new parts only | `tm_layout.py extend MyModel --extra My.mo [--hints h.json]` | as place |

OpenModelica is many times slower loading TRANSFORM from a Windows drive (`/mnt/...`); give it a
copy on the Linux disk.

## References

- [references/fluid-and-heat.md](references/fluid-and-heat.md) — the common classes for volumes,
  pipes, walls, pumps, tanks, boundaries, conduction and convection, and how they fit.
- [references/debugging.md](references/debugging.md) — reading a failed translation or run.
- [references/tools.md](references/tools.md) — Dymola and OpenModelica differences that matter.
- [references/classes-to-avoid.md](references/classes-to-avoid.md) — obsolete classes and
  classes that need another library.
- [references/diagram-layout.md](references/diagram-layout.md) — the relation language, the
  layout workflow, what the layout scripts guarantee, and their known gaps.
