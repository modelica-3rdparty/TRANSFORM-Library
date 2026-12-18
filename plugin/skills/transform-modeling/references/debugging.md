# Reading a failed translation or run

Work from the first message, not the last: later errors are usually consequences.

## Translation fails

| message | usual cause | first move |
|---|---|---|
| "Component type specifier X not found", "Class X not found in scope" | invented or renamed class | `tm_class.py X` — take a suggested name, or the member list of the deepest package |
| "Lookup failed for import ExternalMedia" (or another library) | the model needs a library that is not loaded | not a TRANSFORM problem; load or build that library, or change the medium |
| "Initialization problem is overspecified" | two fixed-initial pressure states joined directly | resistance between them, or make one free / steady-state |
| "The model is structurally singular", more equations than unknowns | two state-setting ports joined, or two flow-setting ports with nothing setting pressure between | apply the alternation rule (SKILL rule 1) |
| index reduction fails on a saturation call | two-phase state next to a rigid element | put a small volume or a resistance between them [once] |
| "Modifier X not found" | parameter renamed or belongs to a replaced sub-model | `tm_class.py` on the class; read its parameters |

## Run stops early

1. Read the last time reached (`tm_run.py` prints it) and the first warning before it.
2. The function stack names the component: `pipe_12.flowModel...` means look at `pipe_12`.
3. Common causes:
   - a medium called outside its range (IF97 "too low pressure", negative enthalpy): a
     start value far from the solution, flow reversal through a component that cannot take it,
     or a pressure drop too large for the flow;
   - "step size too small": a stiff or discontinuous spot — a hard switch, a near-zero
     resistance between two pressure states, a valve closing to exactly zero (offset the
     opening, e.g. `1e-6`);
   - an assert from a correlation or interpolation (`regFun3`, a table edge): the inputs
     left the range the function was built for.
4. Change one thing, rerun, compare the last time reached.

## Runs but wrong

Check sign conventions (heat into a port is positive), units (°C vs K, bar vs Pa), that the
value you read is per copy when `nParallel > 1`, and that tracked outputs are values the
model computes rather than ones a boundary fixes.
