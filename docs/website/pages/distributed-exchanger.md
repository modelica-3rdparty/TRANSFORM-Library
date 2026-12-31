---
title: Heat exchanger divided along its length
class: TRANSFORM.HeatExchangers.GenericDistributed_HX
kind: component
summary: This model calculates pressure, flow and temperature of two fluids on both sides of a wall, and the temperature of the wall, in volumes along the flow. The two fluids flow in the same or in opposite directions. It is made for a known geometry, in steady state and in transients.
limit: Choose a heat transfer model for both sides. By default each side of the wall is as hot as the fluid, and the heat flow is then too high without a message.
scope:
  code: Heat flow, heat stored in the wall, trace substances through the wall, plates and round tubes
  calculation: No refinement of the volumes recorded
  validation: No measurement of a heat exchanger compared yet
none:
  calculation: No refinement of the volumes has been recorded as a test. The first figure shows the error for constant coefficients. For your own case, run it with `nV` and `2*nV` and compare the heat flow.
  validation: "No measurement of a heat exchanger has been compared yet. The model is part of a [circuit of two oil loops](https://github.com/WyrdLab/TRANSFORM-UnitTests/blob/main/docs/validation/experiments/coupled-loops/README.md) that was compared with measured flows; these do not confirm its heat transfer."
checks:
- kind: code
  what: "Heat flow between plate channels, 3 volumes in counter flow, two exchangers in parallel: `GenericDistributed_HX` and `GenericDistributed_HX_withMass`"
  reference: Heat balance of the same volumes, by hand
  test: TRANSFORMTest.HeatExchangers.PlateWall_Exchangers
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: plate-heat-exchanger-channels
- kind: code
  what: "The same: `GenericDistributed_HX_Rwall`"
  reference: Heat balance of the same volumes, by hand
  test: TRANSFORMTest.HeatExchangers.PlateWall_Exchangers
  vars: ["unitTests.x[3]"]
  page: plate-heat-exchanger-channels
- kind: code
  what: "The same: heat that the wall has taken up since the start, `GenericDistributed_HX` and `GenericDistributed_HX_withMass`"
  reference: Mass, heat capacity and steady temperatures of the wall, by hand
  test: TRANSFORMTest.HeatExchangers.PlateWall_Exchangers
  vars: ["unitTests.x[4]", "unitTests.x[5]"]
  page: plate-heat-exchanger-channels
- kind: code
  what: "Heat flow of `GenericDistributed_HX` with four round tubes and volumes of different length"
  reference: Heat balance of the same volumes, by hand
  test: TRANSFORMTest.HeatExchangers.PlateWall_Layouts
  vars: ["unitTests.x[3]"]
  page: plate-heat-exchanger-channels
- kind: code
  what: "The same: heat that the tubes have taken up since the start"
  reference: Mass, heat capacity and steady temperatures of the tubes, by hand
  test: TRANSFORMTest.HeatExchangers.PlateWall_Layouts
  vars: ["unitTests.x[6]"]
  page: plate-heat-exchanger-channels
- kind: code
  what: "Heat flow of `GenericDistributed_HX_Rwall` in parallel flow, plates"
  reference: Heat balance of the same volumes, by hand
  test: TRANSFORMTest.HeatExchangers.PlateWall_Layouts
  vars: ["unitTests.x[1]"]
  page: plate-heat-exchanger-channels
- kind: code
  what: "Heat flows into both fluids in `summary` of `GenericDistributed_HX`, from the first moment and at steady state, two exchangers in parallel"
  reference: Thermal resistances and heat balance of the same volumes, by hand
  test: TRANSFORMTest.HeatExchangers.Distributed_HeatFlows
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  unit: W
  page: plate-heat-exchanger-channels
- kind: code
  what: "The same: `GenericDistributed_HX_withMass` and `GenericDistributed_HX_Rwall`"
  reference: Thermal resistances and heat balance of the same volumes, by hand
  test: TRANSFORMTest.HeatExchangers.Distributed_HeatFlows
  vars: ["unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  unit: W
  page: plate-heat-exchanger-channels
- kind: code
  what: "The same: `Q_flow_tubeWall` in `summary`, added up from the start to steady state"
  reference: Mass, heat capacity and steady temperatures of the wall, by hand
  test: TRANSFORMTest.HeatExchangers.Distributed_HeatFlows
  vars: ["unitTests.x[7]", "unitTests.x[8]", "unitTests.x[9]"]
  unit: J
  page: plate-heat-exchanger-channels
- kind: code
  what: "Heat flow of `GenericDistributed_HX` with one node in the wall of round tubes, two volumes"
  reference: Heat balance of the volumes with the exact resistance of the tube wall
  test: TRANSFORMTest.HeatExchangers.Distributed_TwoSurfaces
  vars: ["unitTests.x[1]"]
  page: plate-heat-exchanger-channels
- kind: code
  what: "Two trace substances that pass through the wall of `GenericDistributed_HX_withMass`: concentration at both outlets"
  reference: Balances of the same volumes
  test: TRANSFORMTest.HeatExchangers.Distributed_TwoSurfaces
  vars: ["unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  page: plate-heat-exchanger-channels
- kind: code
  what: "Heat flow and temperatures with tubes whose diameter and volumes change along the length, counter and parallel flow"
  reference: Heat balance of the volumes, solved outside Modelica
  test: TRANSFORMTest.HeatExchangers.UnequalVolumes_Areas
  result: "Within 0.02 %."
  page: flow-path-shapes
- kind: code
  what: "One shell pass and two tube passes, built from two pipes: heat flow with 5 and 10 volumes, and temperature where the tubes turn"
  reference: Heat balance of the volumes, solved outside Modelica
  test: TRANSFORMTest.HeatExchangers.TubePasses_TwoPipes
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: plate-heat-exchanger-channels
- kind: code
  what: "The same: heat flow continued to volumes of size zero"
  reference: Effectiveness of one shell pass and two tube passes [Incropera2007]
  test: TRANSFORMTest.HeatExchangers.TubePasses_TwoPipes
  vars: ["unitTests.x[4]"]
  page: plate-heat-exchanger-channels
not_covered: |
  - Measurements of a heat exchanger, steady or in a transient.
  - The course of a transient. The tests compare steady states, and the heat stored on the way to them.
  - Boiling or condensing on either side.
references:
- {key: Incropera2007, text: "F. P. Incropera, D. P. DeWitt, T. L. Bergman, A. S. Lavine. *Fundamentals of Heat and Mass Transfer*, 6th edition, 2007. Chapter 11."}
---
## Choosing

| Case | Class |
| --- | --- |
| The wall stores heat, or its temperature matters | `GenericDistributed_HX` |
| The wall is thin, or fouling and layers are given as a thermal resistance | `GenericDistributed_HX_Rwall` |
| Trace substances also pass through the wall | `GenericDistributed_HX_withMass` |

If the geometry is not known, take a [heat exchanger with a given conductance](Simple_HX.html), or a steady one with [effectiveness](EffectivenessNTU_HX.html) or [log mean temperature difference](LMTD_HX_UA.html).

## Equations

"Tube" and "shell" are the names of the two sides. Either one may be the hot side. Each side is a [pipe](../Fluid/Pipes/GenericPipe_MultiTransferSurface.html) with the same number of volumes, `nV`. Its page has the equations for mass, energy and pressure.

Volume $i$ of the tube side faces volume $j$ of the shell side:

$$j = n_V + 1 - i \quad \text{(counter flow)}, \qquad j = i \quad \text{(parallel flow)}$$

All $N$ tubes are alike. In a steady state, without heat conduction along the tubes, the heat flow from tube volume $i$ to shell volume $j$ passes three resistances:

$$Q_i = \frac{T_{tube,i} - T_{shell,j}}{R_{tube} + R_{wall} + R_{shell}}$$

$$R_{tube} = \frac{1}{N\, \alpha_{tube}\, A_{tube}}, \qquad R_{wall} = \frac{\ln(r_o/r_i)}{2 \pi \lambda L N}, \qquad R_{shell} = \frac{1}{\alpha_{shell}\, A_{shell}}$$

The resistances of a round tube are those of [Incropera2007]. $T$ is the mixed temperature of a volume and $L$ the length of the tube in it. $\alpha$ is the heat transfer coefficient of the chosen model, $A_{tube}$ the inner area of one tube in the volume and $A_{shell}$ the outer area of all tubes. $r_i$ and $r_o$ are the radii of the tube and $\lambda$ its thermal conductivity. For plates, $R_{wall}$ is that of a flat wall.

- `GenericDistributed_HX` divides the wall into `nR` nodes across its thickness. Each node stores heat and passes it to its neighbors, also along the tube, as in a [pipe with a wall](../Fluid/Pipes/GenericPipe_withWall.html).
- `GenericDistributed_HX_Rwall` uses the equation above at all times. $\lambda$ is taken at the mean temperature of the two fluids. For fouling or several layers, give `R_tubeWall` yourself: the resistance of **one** tube in each volume, not that of all tubes.
- `GenericDistributed_HX_withMass` adds diffusion of trace substances through the wall.

## Assumptions and limits

- **Mixed volumes.** A volume gives off heat at the temperature with which the fluid leaves it. The model therefore transfers less heat than the real exchanger; more volumes reduce the difference (see [Number of volumes](#number-of-volumes)).
- **Counter or parallel flow only.** Baffles and flow across the tubes change the coefficients, not the arrangement. For several shells in series, connect several exchangers. For several tube passes, see [Other flow arrangements](#other-flow-arrangements).
- **One shell and equal tubes.** The model has no inlet and outlet chambers and no uneven split of the flow.
- **No heat loss.** The wall of the shell is not included; [add it](#shell-wall-and-heat-loss) if it matters.
- **Round wall:** in the two models that store heat in the wall, its radii are averages over all volumes. For channels that are not round, set `use_flatWall = true` and `widths_wall`, the width that conducts heat, in the geometry. The [shapes](../Fluid/ClosureRelations/Geometry/Models/DistributedVolume_1D/HeatExchanger/StraightPipeHX.html) for plates do this.

## Use

### Choices to make

1. **Geometry:** choose a [shape](../Fluid/ClosureRelations/Geometry/Models/DistributedVolume_1D/HeatExchanger/StraightPipeHX.html). Nothing checks that the two sides fit together.
2. **Heat transfer on both sides:** the default, `Ideal`, has no resistance between fluid and wall. In the example below it gives 2.3 times the heat flow.
3. **Nodes of the wall,** not for `GenericDistributed_HX_Rwall`: the default of `nR` in the geometry, 1, is for thin walls. If the wall is a quarter of the inner radius thick, it conducts 0.8 % too little with 1 node and 0.4 % too much with 2. If it is as thick as the radius, it is 8 % too little and 4 % too much. More nodes reduce this.

| Side | Heat transfer | Flow model |
| --- | --- | --- |
| Coefficient known | `Alphas` with `alpha0`, which is zero by default | Default |
| One phase, flow in or along the tubes | [`Nus_SinglePhase_2Region`](../Fluid/ClosureRelations/HeatTransfer/Models/DistributedPipe_1D_MultiTransferSurface/Nus_SinglePhase_2Region.html) | Default |
| Shell with baffles | [`BaffledShell_BellDelaware`](../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/SinglePhase/ExternalFlow/Nu_BellDelaware_BaffledShell.html) | [The same name](../Fluid/ClosureRelations/PressureLoss/Models/DistributedPipe_1D/BaffledShell_BellDelaware.html) |
| Boiling | [`Alphas_TwoPhase_4Region`](../Fluid/ClosureRelations/HeatTransfer/Models/DistributedPipe_1D_MultiTransferSurface/Alphas_TwoPhase_4Region.html) | [`TwoPhase_Developed_2Region_NumStable`](../Fluid/ClosureRelations/PressureLoss/Models/DistributedPipe_1D/TwoPhase_Developed_2Region_NumStable.html) |

- With a slip ratio in a two-phase flow model, set `use_slipMass_shell` or `use_slipMass_tube` = true, so that the volumes of that side hold the mass that goes with it.
- The turbulent formula of `Nus_SinglePhase_2Region` is for a fluid that is heated. One of the two fluids is cooled: set `Nus_turb` there.
- Its formulas are for round tubes. For flow along the outside of tubes they are an estimate with the hydraulic diameter.
- Losses at the inlet and outlet of the tubes are 0 by default. Give them in `FlowModel_tube` as `Ks_ab`, one value for each flow segment, and as `Ks_ba` for flow from b to a.

### Number of volumes

{{figure exchanger-volumes | Steady heat exchanger with constant properties and coefficients. The figure solves the balances of the volumes in the browser. Exact: the same exchanger without division.}}

In counter flow with equal $\dot m c_p$ on both sides, the heat flow is too low by:

| Volumes | $UA/(\dot m c_p)$ = 1 | 2 | 5 |
| --- | --- | --- | --- |
| 5 | 9 % | 12 % | 14 % |
| 10 | 5 % | 6 % | 8 % |
| 20 | 2 % | 3 % | 4 % |
| 40 | 1 % | 2 % | 2 % |

$UA$ is the conductance of the whole exchanger, the inverse of the sum of the three resistances in `summary` if the coefficients vary little along the exchanger. Twice the volumes halve the error.

### Flow direction

- `counterCurrent = true` (default) is counter flow when both sides flow from `port_a` to `port_b`. If one side flows backward, it becomes parallel flow. With `allowFlowReversal_shell` or `allowFlowReversal_tube` = false, the run stops with a message when that side flows backward.
- Values for each volume, such as the lengths in `GenericHX` or `heatPorts_addShell`, count from `port_a` of their own side. In counter flow, list the lengths of the shell in the opposite order of those of the tubes.
- By default `port_a` gives a pressure and `port_b` a flow, on both sides. The [page of the pipe](../Fluid/Pipes/GenericPipe_MultiTransferSurface.html#connections) says what to connect to them.

### Start

- Set `p_a_start`, `T_a_start` and `m_flow_a_start` of both sides. The start temperature of the wall follows from those of the fluids; the wall of `GenericDistributed_HX_Rwall` has none.
- By default the start temperatures are only a proposal to the solver. Set `energyDynamics = fill(Dynamics.FixedInitial, 3)` to hold them; the three entries are shell, tube and wall.
- The start temperatures of the wall are those of the two fluids, not those that belong to the heat flow between them. With `FixedInitial` the heat flow is therefore wrong at the first moment: zero with `nR` of 2 or more, because each face has the temperature of the fluid beside it, and unequal on the two sides with one node, which starts at the mean of both fluids.
- To start with the heat flow that belongs to the fluid temperatures, use `SteadyStateInitial` for the wall alone: `energyDynamics = {Dynamics.FixedInitial, Dynamics.FixedInitial, Dynamics.SteadyStateInitial}`. In OpenModelica also turn off the conduction along the tubes, `adiabaticDims = {false,true}`: with it the start of the example below is not found there. For long, thin tubes it changes little.
- In `GenericDistributed_HX_withMass` the trace substances in the wall follow the same setting, unless `traceDynamics[3]` is set.
- To begin at steady state on both sides too, let the model run until the temperatures settle. A start with `SteadyStateInitial` for all three did not converge for the example below in OpenModelica.

### Other flow arrangements

Other arrangements in which each fluid follows one path, such as several tube passes, can be built from two pipes: connect the volumes that face each other. A flow that divides, or air that passes each tube only once, needs more parts. For one shell pass and two tube passes, take

- for the shell a [pipe](../Fluid/Pipes/GenericPipe_MultiTransferSurface.html) with `nV` volumes `nSurfaces = 2`, one surface for each pass, each with the area of the tubes in that pass, and `use_HeatTransfer = true`,
- for the tubes a [pipe with a wall](../Fluid/Pipes/GenericPipe_withWall.html) with `2*nV` volumes, twice the length, `nParallel` equal to the number of tubes, and `use_HeatTransferOuter = true`.

Choose `HeatTransfer` of both pipes: the default has no resistance. With `use_HeatTransfer` or `use_HeatTransferOuter` = false there is no heat port, the connections are dropped without a message, and no heat flows.

```modelica
for i in 1:nV loop
  connect(tubes.heatPorts[i], shell.heatPorts[i, 1]) "First pass, along the shell flow";
  connect(tubes.heatPorts[2*nV + 1 - i], shell.heatPorts[i, 2]) "Second pass, against it";
end for;
```

The two indices are the arrangement. For three passes the tubes have `3*nV` volumes and three times the length, the shell has three surfaces and the loop a third line. `HeatExchangers.Examples.WaterWater_STHX_twoTubePasses` is the complete model. The volumes are mixed here too: in the test, 5 of them along the shell transfer 5.3 % too little and 10 of them 2.8 %.

### Several exchangers

`nParallel` equal exchangers are calculated as one. The flows at the ports are those of all together, the geometry is that of one, with its `nTubes` tubes.

### Heat flows

`summary` holds the heat flow from the tube wall into each fluid, `Q_flow_shell` and `Q_flow_tube`, for all tubes and all `nParallel` exchangers. In a steady state, without heat generation in the wall, they are equal and opposite. In a transient the difference is `Q_flow_tubeWall`, the heat that the wall takes up. Heat through additional surfaces, such as a shell wall, is not included.

### Shell wall and heat loss

Set `nSurfaces_shell = 2` and the area of both surfaces in the geometry: that of the tubes and that of the shell. Connect a [wall with insulation](Components/WallAndInsulationHX.html) to `heatPorts_addShell[:,1]`; its page has the code, also for `nParallel` above 1. The heat transfer model of the shell side acts on both surfaces.

### Trace substances

In `GenericDistributed_HX_withMass`, `use_TraceMassTransfer_shell` and `use_TraceMassTransfer_tube` open the wall to each side. Both are false by default; set both for a flow from fluid to fluid, and `nC`, the number of substances. Then set:

- the list `iC` in both transfer models: which substances pass, in the same order on both sides,
- `MMs` in both transfer models, because the wall counts in moles,
- the diffusion coefficient `D_ab0` in the model `DiffusionCoeff_wall`; by default next to nothing diffuses,
- `Ka`, `Kb` and `nb` of each side if the concentration jumps at the surface of the wall. By default it does not. In counter flow, those of the shell side count in the order of the tubes.

The [models of trace transfer](../Fluid/ClosureRelations/MassTransfer/Models/DistributedPipe_TraceMass_1D_MultiTransferSurface/Shs_SinglePhase_2Region.html) explain the choices. The wall parameters are named `Material_wall` and `Ts_start_wall` here, not `Material_tubeWall` and `Ts_wall_start`.

## Example

Cold water flows through 30 tubes, hot water around them in the opposite direction. After 500 s the hot water arrives 20 K hotter.

{{code distributed-exchanger.mo}}

| | Hot water leaves at | Cold water leaves at |
| --- | --- | --- |
| Before the step | 318.07 K | 304.46 K |
| 20 s after it | 320.08 K | 307.73 K |
| At the end | 330.52 K | 310.12 K |

By hand, the three resistances give $UA$ = 7440 W/K, and the balances of 10 volumes on each side 318.07 K and 304.46 K, and 330.53 K and 310.12 K. Without division the hot water would leave at 317.56 K and 329.76 K. The heat flow of the model is 3 % too low.

With `GenericDistributed_HX_Rwall` the end is the same within 0.01 K, but the change is faster: 20 s after the step the cold water leaves at 308.15 K.
