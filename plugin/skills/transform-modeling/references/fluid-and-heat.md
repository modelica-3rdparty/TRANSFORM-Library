# Fluid and heat classes that fit together

Checked against TRANSFORM 1.4.0. Prefix every name with `TRANSFORM.`; check any name you
are unsure of with `tm_class.py`. Port names are the ones to `connect`.

## Contents
- Media and the system block
- Boundaries
- Volumes and tanks
- Resistances
- Pipes and pipes with walls
- Pumps
- Heat: conduction, convection, heat boundaries
- Start values and dynamics
- Trace substances

## Media and the system block

```modelica
package Medium = Modelica.Media.Water.StandardWater;   // IF97 water, liquid/two-phase/steam
inner TRANSFORM.Fluid.System system;                     // defaults: p_ambient, T_ambient, dynamics
```
Other common media: `Modelica.Media.Air.DryAirNasa`, `TRANSFORM.Media.Fluids.*` (salts, metals,
helium …), solids for walls in `TRANSFORM.Media.Solids.*` (for example `SS316`). Solids are passed
as `redeclare package Material = ...`.

## Boundaries — `Fluid.BoundaryConditions`

| class | sets | key parameters |
|---|---|---|
| `Boundary_ph` / `Boundary_pT` | pressure + enthalpy / temperature | `p`, `h` or `T`, `nPorts`; `use_p_in`, `use_T_in`/`use_h_in`, `use_C_in` add input connectors (`p_in`, `T_in`, `C_in[]`) |
| `MassFlowSource_T` / `MassFlowSource_h` | mass flow + temperature / enthalpy | `m_flow`, `T` or `h`, `nPorts`; `use_m_flow_in` → `m_flow_in` |
| `Boundary_px` / `MassFlowSource_x` | pressure / mass flow + vapor quality | `p` or `m_flow`, `x`, `nPorts`; `use_x_in` → `x_in`. Set `Medium`: the default is water |

Connect through `ports[i]`, with `nPorts` equal to the number of connections. A boundary sets
pressure (or flow) at its port: treat it as a state (or flow) end for the alternation rule.

## Volumes and tanks — `Fluid.Volumes`

- `SimpleVolume`: one lumped, well-mixed volume, ports `port_a`, `port_b`, both pressure-setting.
  `redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume(V=...)`.
  Start: `p_start`, `T_start` (or `h_start` with `use_T_start=false`).
- `MixingVolume`: like SimpleVolume with multiple ports (`port_a[nPorts_a]`, `port_b[nPorts_b]`).
- `ExpansionTank`: open tank with a free surface; `A` (cross-section), `V0` (volume below zero
  level), `level_start`, `p_surface` (gas pressure), `massDynamics`; ports `port_a`, `port_b` at
  the bottom. Level is `level`.
- `ExpansionTank_1Port`: one-port version for a pressurizing branch. Joined directly to another
  pressure state, which start value wins is decided by the tool — put a resistance between.

## Resistances — `Fluid.FittingsAndResistances`

- `SpecifiedResistance(R=...)`: linear, `dp = R*m_flow` [Pa/(kg/s)]; flow-setting. The simplest
  way to separate two volumes. `R` may be an expression of a signal (a valve opening).
- Other loss elements (pipe friction, K-factors, check valves) are in the same package; search
  the index for an example before choosing.

## Pipes — `Fluid.Pipes`

- `GenericPipe_MultiTransferSurface`: a 1-D pipe of `nV` volumes.
  - `redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=D, length=L, nV=n, angle=...)`;
    `angle` is from the horizontal (π/2 = flow upward).
  - Heat: `use_HeatTransfer=true` and
    `redeclare model HeatTransfer = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Nus_SinglePhase_2Region`
    (single-phase Nusselt, laminar and turbulent); heat ports `heatPorts[nV, nSurfaces]` — with
    one surface connect `heatPorts[:, 1]`.
  - Ends: `exposeState_a=true`, `exposeState_b=false` by default (port_a sets pressure, port_b
    sets flow). Flip them to satisfy the alternation rule rather than adding volumes.
  - Start: `p_a_start`, `p_b_start`, `T_a_start`, `T_b_start` (or `h_*`), `m_flow_a_start`.
    For a vertical pipe, give the hydrostatic difference as an expression.
  - Values: `mediums[i].T`, `.p`, `.h`; `port_a.m_flow`. `mediums[1]` is at `port_a`.
  - `calc_Wb` (tab Advanced, default `true`) adds the flow work to the energy balance. Set it to
    `false` for a liquid whose medium makes enthalpy depend on temperature only (a table-based
    incompressible medium: `Sodium_Incompressible`, the MSL oils and glycols). That medium drops
    the p/rho part of the enthalpy, so nothing balances gravity and a rising pipe cools by
    g*height/cp that is not real: 39 mK over 10 m in a thermal oil, the hand value; 0 with it off.
    An ideal gas also has h(T), but there it is exact: keep the term. The pipes with walls pass `calc_Wb` through.
    [verified: two liquids, Dymola and OpenModelica]
- `GenericPipe_withWall`: a pipe plus a conducting wall.
  - `redeclare package Material = TRANSFORM.Media.Solids.SS316`,
    `redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wall.StraightPipe(dimension=..., length=..., th_wall=..., nV=..., nR=...)`.
  - `use_HeatTransferOuter=true` exposes the outer wall surface as `heatPorts[nV]`.
  - `energyDynamics` (fluid) and `energyDynamics_wall`. The wall does NOT start from the fluid's
    start temperature: unless you set `T_a1_start` (and `T_b1_start`, `T_a2_start`, `T_b2_start`)
    it starts at the material's reference temperature (25 °C for the alloys).
  - Inside it: `pipe` (the fluid pipe: `pipe.mediums[i].T`) and `wall`.
- `GenericPipe` is obsolete; use `GenericPipe_MultiTransferSurface`.

## Pumps — `Fluid.Machines`

- `Pump_Controlled`: `controlType` = "RPM" (default) | "m_flow" | "pressure_a" | "pressure_b" |
  "dp"; set point by parameter (`N_input`, `m_flow_input`, `p_input`, `dp_input`) or by input
  connector with `use_port=true`. `N_nominal`, `nParallel`.
  - Curves: `redeclare model FlowChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.PerformanceCurve(V_flow_curve={...}, head_curve={...})`;
    `redeclare model EfficiencyChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.Constant(eta_constant=...)`.
  - Start: `p_a_start`, `p_b_start`; a sensible `p_b_start` helps the first Newton step.
- `Pump_SimpleMassFlow`: prescribes mass flow, no curves — good as a first stand-in.

## Heat — `HeatAndMassTransfer`

- Boundaries (`BoundaryConditions.Heat`): `Temperature(T=...)` (port `port`; `use_port=true` →
  input `T_ext`), `Temperature_multi(nPorts=..., use_port=...)` for an array of ports from one
  value, `HeatFlow`, `Adiabatic`. Array instances (`Temperature boundary[n]`) connect to arrays.
- Conduction (`DiscretizedModels`; until release 1.4.0 `DiscritizedModels`): `Conduction_1D`, `Conduction_2D`, with
  `redeclare model Geometry = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.Cylinder_2D_r_z(nR=..., nZ=..., r_inner=..., r_outer=..., length_z=...)`
  and `redeclare package Material = ...`. Ports `port_a1`/`port_b1` (dimension 1, e.g. inner/outer
  radius) and `port_a2`/`port_b2` (dimension 2). Areas: `geometry.crossAreas_1`, `geometry.dlengths_2`.
- A thick cylinder layer (insulation) on about 3 nodes: redeclare `ConductionModel` as
  `...DiscretizedModels.BaseClasses.Dimensions_1.ParabolicFlux`. With the outer radius almost 5 times the
  inner one, the default `ForwardDifference_1O` passes 0.91 to 0.93 of the exact heat flow,
  `ParabolicFlux` all of it.
  Read that class's documentation first: it says when the default is better (many nodes) and
  warns about a state on a face next to convection, so set `exposeState_b1 = false` there.
  [verified: two materials, Dymola and OpenModelica]
- Convection (`Resistances.Heat`): `Convection(alpha=..., surfaceArea=...)` with a fixed
  coefficient; `ConvectionMedia(...)` computes the coefficient from a medium and a correlation
  (`redeclare model HeatTransferCoeff = ...`). Each is a resistance between `port_a` and `port_b`.
  For free convection at a wall, plate, cylinder or sphere choose
  `ClosureRelations.HeatTransfer.Models.FreeConvection`; `GasLayer` is a layer of gas between two surfaces.

## Start values and dynamics

`energyDynamics`, `massDynamics` take `Modelica.Fluid.Types.Dynamics.{DynamicFreeInitial,
FixedInitial, SteadyStateInitial, SteadyState}`. Pipes default to `DynamicFreeInitial`. Use
`FixedInitial` when the request fixes the initial state, `SteadyStateInitial` to start at rest
in balance. Two `FixedInitial` pressure states joined without resistance overspecify the start.

**Keep the mass balance of a liquid volume dynamic when levels or heat-up rates matter.**
`massDynamics = SteadyState` beside a dynamic energy balance is accepted for an incompressible
medium and can run far faster, but it is wrong. The volume's mass V*rho(T) falls as it heats with
no outflow, so no tank level ever moves, and the enthalpy of the lost mass disappears. The volume
heats too fast by about u*beta/cp, a size set by where the medium puts its enthalpy zero: about
7 % for sodium at 290 degC; 60.7 K against 50.7 K by hand in a thermal oil at 200 to 260 degC
(dynamic: 50.7 K). The Modelica Standard Library's volumes do the same (`Modelica.Fluid`), so the
library does not warn. [verified: two liquids, Dymola and OpenModelica]

## Trace substances

`package Medium = Modelica.Media.Water.StandardWater(extraPropertiesNames={"CO2"}, C_nominal={...});`
Boundaries carry `C` (or `C_in` with `use_C_in=true`); volumes report `C[i]`; tanks and pipes
carry them along. Trace values do not change the flow.
