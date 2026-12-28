---
title: Pipe with heat transfer
class: TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface
kind: component
summary: This model calculates pressure, temperature and mass flow along a pipe or channel. The pipe is divided along its length into volumes, and it can exchange heat and trace substances at any number of surfaces.
limit: One temperature across the flow, shared by liquid and vapor. Layers of hot and cold fluid, and bubbles in water that is still below its boiling point, are not calculated.
scope:
  code: Friction, loss coefficients, height, energy, parallel pipes
  calculation: Hot wall, 5 to 40 volumes
  validation: Natural circulation of water and oil, steam between rods, boiling
adverse:
  validation: Rods up to 618 K too hot in slow steam flow
checks:
- kind: code
  what: "Pressure drop by friction with the default `FlowModel`: Reynolds numbers 955 and 19 000 in both directions, 6400 and 64 000 forward"
  reference: Hagen-Poiseuille and Colebrook, by hand
  test: TRANSFORMTest.Fluid.Pipes.Friction_DefaultFlowModel
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: pipe-flow-models
- kind: code
  what: Pressure drop by loss coefficients, water at 3 kg/s in both directions
  reference: "$\\pm\\sum K\\,\\dot m^2/(2\\rho A^2)$ by hand"
  test: TRANSFORMTest.Fluid.Pipes.MinorLoss_Law
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: pipe-flow-models
- kind: code
  what: Pressure difference over 10 m of oil at rest while gravity doubles
  reference: "$\\rho g \\Delta z$ by hand"
  test: TRANSFORMTest.Fluid.Gravity.Gravity_Pipes
  vars: ["unitTests.x[2]"]
  scale: 100
  unit: "%"
  page: gravity
- kind: code
  what: Outlet minus inlet enthalpy of a horizontal pipe without heat loss, steady flow of 1 and 5 kg/s
  reference: "Energy balance: no change"
  test: TRANSFORMTest.Fluid.Pipes.MinorLoss_Heat
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]"]
  unit: J/kg
  page: pipe-energy-work
- kind: code
  what: "Pressure drop from loss coefficients and the change of velocity, `use_I_flows = true`: air that is heated on its way, forward, and backward in `GenericPipe`"
  reference: Momentum and energy balance of the whole pipe, by hand
  test: TRANSFORMTest.Fluid.Pipes.OpenEnds_MomentumFlux
  result: "21.4 and 15.0 kPa, within 0.1 %"
  page: pipe-energy-work
- kind: code
  what: "Mass and energy in a pipe with boiling water at 70 bar, slip ratio 2 and 1 to 1.8, `use_slipMass = true`"
  reference: Energy balance of each volume and saturated water of IAPWS-IF97, by hand
  test: TRANSFORMTest.Fluid.Pipes.SlipRatio_HeldMass
  result: "3.907 and 3.787 kg, 5.046 MJ, within 0.01 %"
  page: pipe-energy-work
- kind: code
  what: Heat and trace substance made in the fluid, four parallel pipes
  reference: Balance of one pipe, by hand
  test: TRANSFORMTest.Fluid.Pipes.nParallel_SourcesAndWalls
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  scale: 100
  unit: "%"
  page: parallel-components
- kind: code
  what: "Outlet temperature with a hot wall: 5, 10, 20 and 40 volumes"
  reference: Exact solution of the same number of fully mixed volumes in a row
  test: TRANSFORMTest.Fluid.Pipes.Refinement_HotWall
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]"]
  unit: K
  page: pipe-energy-work
- kind: calculation
  what: "Observed order of convergence of the outlet temperature with a hot wall, from 20 to 40 volumes"
  reference: "Order 1: twice the volumes, half the error"
  test: TRANSFORMTest.Fluid.Pipes.Refinement_HotWall
  vars: ["unitTests.x[5]"]
  show: value
  note: Outlet 0.74 K below the exact solution of the pipe with 20 volumes and 0.37 K below it with 40.
  unit: " "
  page: pipe-energy-work
- kind: validation
  level: system
  what: "Oil driven by heat alone through two loops with a heat exchanger, 25 steady states: flow of the upper loop"
  reference: Measured flow [Zou2019]
  test: TRANSFORMTest.Experiments.CoupledLoops_NaturalCirculation
  vars: [m_flow_upper]
  page: experiments/coupled-loops
- kind: validation
  level: system
  what: "The same: flow of the lower loop"
  reference: Measured flow [Zou2019]
  test: TRANSFORMTest.Experiments.CoupledLoops_NaturalCirculation
  vars: [m_flow_lower]
  page: experiments/coupled-loops
- kind: validation
  level: system
  what: "Water driven by heat alone around a glass loop, 49 steady states: temperature rise in the heater, 0.6 to 6.5 K"
  reference: Measured rise [BARC2001]. The thermometers are good to 1.1 K, so a small rise proves little.
  tests: [TRANSFORMTest.Experiments.WaterLoop_HHHC, TRANSFORMTest.Experiments.WaterLoop_HHVC, TRANSFORMTest.Experiments.WaterLoop_VHHC, TRANSFORMTest.Experiments.WaterLoop_VHVC]
  vars: [dT]
  unit: K
  page: experiments/water-loop
- kind: validation
  what: "Surface temperature of rods cooled by steam, `Nus_SinglePhase_2Region`, six steady states"
  reference: Measured temperature [Anklam1982]
  test: TRANSFORMTest.Experiments.RodBundle_SteamCooling
  result: "Within 135 K at 13 to 30 kg/(m²·s). 255 to 618 K too hot at 3 and 5 kg/(m²·s)."
  page: experiments/rod-bundle-steam
- kind: validation
  what: "Void fraction (share of the cross section filled by steam) in seven heated tubes, 3.0 to 14.7 MPa, calculated from the enthalpy of the pipe with liquid and vapor at one velocity"
  reference: Measured void fraction, good to 0.04 [Bartolomei1982]
  test: TRANSFORMTest.Experiments.SubcooledBoiling_SteamShare
  result: "Average enthalpy below boiling: 0 where up to 0.36 was measured. Steam quality 0 to 0.03: up to 0.26 too low. Above: 0.08 root mean square."
  page: experiments/subcooled-boiling
not_covered: |
  - Pressure waves and fast valve closures, against an exact solution or a measurement.
  - A change of temperature that travels through the pipe, against a measurement.
  - Condensing flow, against a measurement.
  - Heat conduction in the fluid and side ports have tests, but no result listed here.
references:
- {key: Zou2019, text: "L. Zou, R. Hu, A. Charpentier. *SAM Code Validation Using the Compact Integral Effects Test (CIET) Experimental Data.* ANL/NSE-19/11, Argonne National Laboratory, 2019. [Report](https://www.osti.gov/servlets/purl/1571236). One value of the lower loop: L. Zou, G. Hu, D. O'Grady, R. Hu. *Code Validation of SAM Using Natural-Circulation Experimental Data from the Compact Integral Effects Test (CIET) Facility*, Table 4."}
- {key: BARC2001, text: "P. K. Vijayan and others. *Investigations on the effect of heater and cooler orientation on the steady state, transient and stability behaviour of single-phase natural circulation in a rectangular loop.* BARC/2001/E/034, Bhabha Atomic Research Centre, 2001. [Report](https://www.osti.gov/etdeweb/servlets/purl/20975221)"}
- {key: Anklam1982, text: "T. M. Anklam, R. J. Miller, M. D. White. *Experimental Investigations of Uncovered-Bundle Heat Transfer and Two-Phase Mixture-Level Swell Under High-Pressure Low-Heat-Flux Conditions.* NUREG/CR-2456, Oak Ridge National Laboratory, 1982."}
- {key: Bartolomei1982, text: "F. J. Collado, C. Monné, A. Pascau. *A New Heat Balance for Flow Boiling.* University of Zaragoza. Measurements of G. G. Bartolomei and others, Thermal Engineering 29, 132-135, 1982."}
---
## Choosing

| Case | Class |
| --- | --- |
| A new model | `GenericPipe_MultiTransferSurface` |
| An older model that already contains it | `GenericPipe`: one heat transfer surface, no side ports and no heat conduction in the fluid. It is to be removed. |

## Equations

The pipe is a row of `nV` volumes. Volume $i$ has the mass $m_i$, the specific internal energy $u_i$ and the pressure $p_i$. Between two volumes, a flow model gives the mass flow rate $\dot m$. The equations are written here for one pipe without side connections, with $\dot m_i$ the flow into volume $i$.

### Mass and energy

$$\frac{d m_i}{d t} = \dot m_i - \dot m_{i+1}$$

$$\frac{d (m_i u_i)}{d t} = \dot m_i h_i^{in} - \dot m_{i+1} h_{i+1}^{in} + Q_i + W_i$$

$h_i^{in}$ is the specific enthalpy of the volume that the flow $\dot m_i$ comes from. $Q_i$ is the heat from the surfaces plus heat made in the fluid. $W_i$ is the work of pressure, friction and height on the moving fluid. Mixtures and trace substances add one balance for each substance.

### Pressure

$$p_i - p_{i+1} = \Delta p_{friction} + \sum K\,\frac{\dot m \lvert\dot m\rvert}{2 \rho A^2} + \rho g \Delta z$$

$K$ is a loss coefficient, $\rho$ the density, $A$ the cross section and $\Delta z$ the rise in height. `Ks_ab` and `Ks_ba` give $K$ for the two directions of flow, with density and cross section of the volume upstream. Each has one value for each flow calculation of the pipe (see [Connections](#connections)), so the loss of a fitting belongs to one of them only. Both are 0 by default. Below about 1 Pa the loss becomes linear in the flow. It is up to 0.25 Pa larger than the equation, which matters only where a few Pa drive the flow.

The flow follows a change of pressure at once. With a dynamic `momentumDynamics` the inertia of the fluid is added. The pressure change from the change of velocity along the pipe is added with `use_I_flows = true`, the default when `momentumDynamics` is dynamic.

## Assumptions and limits

- **One temperature across the flow.** Hot fluid above cold fluid in a horizontal pipe needs another model.
- **Liquid and vapor in balance.** They share one temperature and, unless the slip ratio of the flow model is changed, one velocity. Steam appears only when the average enthalpy passes that of boiling liquid.
- **Fully mixed volumes.** A sudden change of temperature is smeared out while it travels. More volumes reduce this.
- **Developed flow** in the default heat transfer formulas. Close behind an inlet the real heat transfer is higher.
- **Change of cross section between two components.** The change of pressure from the change of velocity is left out. A fitting such as `SharpEdgedAdaptor` adds only the loss.
- **Heat conduction along the fluid** is off. For liquid metals at little or no flow, choose `Conduction` as `FluidConduction`. It is for single-phase fluids and ends at the ports, so model a column at rest as one pipe.

## Use

### Number of volumes

{{figure pipe-volumes | Water with constant properties in a pipe of 10 m and 20 mm. Hot wall: 80 °C, 1000 W/(m²·K), steady. Hot water arrives: 40 °C enters a pipe at 20 °C without heat loss. The figure solves the equations of the model in the browser.}}

- **Hot or cold wall:** in this example, doubling the number of volumes about halves the error of the outlet temperature.
- **Given heat flow,** such as an electric heater: with the same total power and flow, the steady outlet temperature does not depend on the number of volumes.
- **A change that travels:** use many volumes if its arrival matters, or `TransportDelayPipe` if only the delay does.

To choose `nV` (a parameter of `Geometry`), run your case with `nV`, `2*nV` and `4*nV` and compare the quantity you need. When each difference is about half of the one before, the error of the last run is about as large as the last difference. If the differences do not shrink steadily, use more volumes.

### Connections

At each connection one side gives the pressure and the other the flow. `exposeState_a` and `exposeState_b` choose what each end of the pipe gives.

{{figure pipe-ends | What the ends of a pipe with four volumes give, and what to connect to them.}}

- Two pipes in a row work with the default settings.
- **Pressure to pressure:** switch one `exposeState` off. Two pressures that are tied together are hard to solve, and a pressure boundary that jumps cannot be connected to such an end.
- **Flow to flow** works, but the pressure in between needs good start values.
- **Side ports:** `iVs = {2,5,5}` adds one port on volume 2 and two on volume 5. A side port has the pressure of its volume and no resistance, so put a valve or resistance behind it. Make one connection for each port; with more, the run stops with a message. A model of your own that passes the ports on needs the same check with a limit of 2, because the pipe sees only the connection inside your model: `assert(cardinality(fluidPorts[q]) <= 2, "...")`. The number of a port is its place in the list: check the connections after a change of `iVs`.
- **Parallel pipes:** `nParallel` equal pipes are calculated as one. Flows and heat at the ports are those of all pipes together; the geometry is that of one.

### Heat transfer

Set `use_HeatTransfer = true` and choose `HeatTransfer`:

| Case | Choice |
| --- | --- |
| Wall as hot as the fluid, or only a heat flow is given | `Ideal` (default) |
| The coefficient is known | `Alphas` |
| Liquid or gas in a smooth round tube | `Nus_SinglePhase_2Region` |
| Boiling, also after the wall dries out | `Alphas_TwoPhase_4Region` |

- **`Nus_SinglePhase_2Region`:** the turbulent default is for a fluid that is heated, at Reynolds numbers above about 10 000. For a fluid that is cooled, set `Nus_turb` with the exponent 0.3 for the Prandtl number. The laminar default, 4.36, is for a uniform heat flux.
- **More than one surface:** set `nSurfaces` and the area of each surface in `Geometry` (`surfaceArea` in `StraightPipe`). By default only the first has an area. Unless the model is `Ideal`, the heat ports of a surface without area carry no heat, and a warning names this.
- **Slow steam between rods:** do not use these defaults below a Reynolds number of about 4000. The rods come out hundreds of kelvin too hot. The [analysis of the experiment](https://github.com/WyrdLab/TRANSFORM-UnitTests/blob/main/docs/validation/experiments/rod-bundle-steam/README.md#what-to-use-instead) gives settings that work better.
- **`Alphas_TwoPhase_4Region`:** set `x_CHF` to the steam quality at which the wall dries out, less `dx_CHF` (0.1). The change is spread over `dx_CHF` on each side of `x_CHF`, so it is then complete at dryout. For dryout below a quality of 0.2, make `dx_CHF` smaller too, because `x_CHF` acts as at least `dx_CHF`. The default of `x_CHF` is for water in tubes at 500 kW/m². In a rod bundle it can come too late, and the rods come out hundreds of kelvin too cold. The default formula after dryout is for water in upward flow; in a rod bundle the rods come out too hot on average. The change to a steam film at low quality (departure from nucleate boiling) is not calculated.
- **Electric heater:** for even heating, keep `Ideal` and connect one `HeatFlow` source to each `heatPorts[i,1]`, with the total power divided by `nV`.

### Pressure drop

| Case | Choice of `FlowModel` |
| --- | --- |
| Liquid or gas | `SinglePhase_Developed_2Region_NumStable` (default) |
| Boiling or condensing | `TwoPhase_Developed_2Region_NumStable` |
| Flow driven by heat, or flow that stops and turns around | the same models with `useUpstreamScheme = false` |
| Bends, valves and other losses in the pipe | either, with the loss coefficients `Ks_ab` and `Ks_ba` |

- **Slip ratio other than 1** in the two-phase model: also set `use_slipMass = true` (Advanced tab) in the pipe. The volumes then hold the mass and energy that go with the slip. Without it they hold those of a mixture at one velocity, and a warning says so.
- **Water that starts or ends to boil in the pipe:** the run can stand still or stop when a volume passes the boiling line. A tighter tolerance often does not help. With the default steady momentum balance (`momentumDynamics = SteadyState`), two settings do:
  1. Give all components the medium `Modelica.Media.Water.StandardWater(smoothModel=true)`. The solver then no longer restarts each time a volume passes the line, so the run is also faster. The results stay the same.
  2. In a pipe that rises or falls, also set `useUpstreamScheme = false` in the `FlowModel`. Friction and static head then use the mean of two neighbouring volumes, which changes the pressure drop. The boundary at the outlet counts as a neighbour: give it the temperature or enthalpy of the fluid that leaves.
- **Boiling pipe whose flow stops or turns around:** the simulation can stall there. In Dymola choose the solver Esdirk45a; with Dassl a tighter tolerance often does not help. In OpenModelica a tolerance of 1e-6 or less can help.
- **`use_I_flows = true`:** set `momentumDynamics = FixedInitial`, or the run can stop in the first moments. The [two-phase flow models](../ClosureRelations/PressureLoss/Models/DistributedPipe_1D/TwoPhase_Developed_2Region_NumStable.html#heated-and-cooled-pipes) explain why.

### Start

Start temperatures and pressures are guesses that the tool may replace. With `energyDynamics = FixedInitial` the run begins exactly with the start temperatures, or with `hs_start` where you set the enthalpy. The pressure is fixed in the same way by `massDynamics`, except for a fluid whose density does not depend on the pressure.

## Example

Water at 20 °C passes a wall that is held at 80 °C. Copy the model into a new file and run it.

{{code pipe.mo}}

After 200 s the water leaves at 75.9 °C, and the pressure drop is 2.80 kPa.

## Implementation

- **Upstream values.** Each flow carries the enthalpy of the volume it leaves. This keeps the solution free of oscillations and causes the smearing.
- **Staggered grid.** Flows are calculated at the borders between volumes. A pipe with one end that gives the pressure has `nV` flow calculations; with two such ends it has one less and needs at least two volumes. With `useLumpedPressure = true` the volumes share one pressure, or two if both ends give it, and only one or two flow calculations are left.
- **Side flows.** With `use_I_flows = true`, a flow that enters through a side port brings no momentum along the pipe, and one that leaves takes that of its volume with it.
- **Near zero flow** friction and losses pass smoothly through zero, so that the flow can stop and turn around.
