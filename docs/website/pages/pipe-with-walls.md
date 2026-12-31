---
title: Pipe with walls and insulation
class: TRANSFORM.Fluid.Pipes.GenericPipe_withWall
kind: component
summary: These models put one or two round walls around the pipe with heat transfer. They calculate how heat passes through the walls and is stored in them. One model also calculates trace substances that diffuse into the wall, such as tritium into a metal.
limit: One radial node is the default. With a film coefficient, a wall half as thick as its inner radius then conducts 22 % too much heat between given face temperatures. Set `nR` for thick walls.
scope:
  code: Size of the walls, heat through them, static head, parallel pipes
  calculation: No refinement recorded
  validation: No measurement compared yet
none:
  calculation: No refinement of the wall has been recorded. The error of the steady heat flow for a given number of radial nodes is shown in the figure under [Radial nodes](#radial-nodes). For a transient, repeat the run with twice the nodes and compare.
  validation: No measurement of a wall around a pipe has been compared yet. Comparisons for the fluid in the pipe are on the page of `GenericPipe_MultiTransferSurface`.
checks:
- kind: code
  what: "Radius of the wall, inside and outside, around volumes of 1 and 3 m"
  reference: Circle with the circumference of the bore, by hand
  test: TRANSFORMTest.Fluid.Pipes.WallRadius_UnequalVolumes
  vars: ["unitTests.x[1]", "unitTests.x[7]"]
  page: pipe-wall-geometry
- kind: code
  what: "Volume of a wall of 2 mm, and of a second wall of 5 mm around another one of 2 mm"
  reference: Volume of the rings, by hand
  test: TRANSFORMTest.Fluid.Pipes.WallRadius_UnequalVolumes
  vars: ["unitTests.x[2]", "unitTests.x[4]"]
  page: pipe-wall-geometry
- kind: code
  what: "Steady heat flow through a wall of 2 mm with 4 radial nodes, and through two walls of 2 and 5 mm with 2 and 4 nodes, `GenericPipe_withWall` and `GenericPipe_withWallx2`"
  reference: Exact conduction through round walls, by hand
  test: TRANSFORMTest.Fluid.Pipes.WallRadius_UnequalVolumes
  vars: ["unitTests.x[3]", "unitTests.x[5]"]
  page: pipe-wall-geometry
- kind: code
  what: "Steady water temperatures, and temperature steps of 29 and 14 K at the contact between two walls with one radial node each, two volumes with different contact resistances, `GenericPipe_withWallx2`"
  reference: Resistances in series and heat balance of the two volumes, by hand
  test: TRANSFORMTest.Fluid.Pipes.WallContact_OneNode
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]"]
  unit: K
  page: pipe-wall-geometry
- kind: code
  what: "Steady heat flow of 5.5 and 16.9 kW through two walls whose thickness changes along the pipe, with a contact resistance in the first part only, `GenericPipe_withWallx2`"
  reference: Resistances in series, by hand
  test: TRANSFORMTest.Fluid.Pipes.TwoWalls_UnequalThickness
  result: "Within 0.5 %"
  page: pipe-wall-geometry
- kind: code
  what: "Temperature and concentration of an evenly heated wall that is insulated from the fluid, from start values given for the inner face only, `GenericPipe_withWall` and `GenericPipe_wWall_wTraceMass`"
  reference: Start value plus constant rate, by hand
  test: TRANSFORMTest.Fluid.Pipes.StartValues_PipeWalls
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: conduction-closures
- kind: code
  what: "Steady outlet enthalpy of water, 1 kg/s, with 100 kW on the outside of a wall without heat storage"
  reference: Energy balance, inlet enthalpy plus heat over mass flow
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.SteadyWall_States
  vars: ["unitTests.x[2]"]
  unit: J/kg
  page: steady-conduction-volumes
- kind: code
  what: "Steady outlet temperature of four insulated pipes in parallel, `GenericPipe_withWallAndInsulation`"
  reference: The same model with one pipe
  test: TRANSFORMTest.Fluid.Pipes.nParallel_SourcesAndWalls
  vars: ["unitTests.x[3]"]
  unit: K
  page: parallel-components
- kind: code
  what: "Steady temperature step at the contact between two walls, four pipes in parallel, `GenericPipe_withWallx2`"
  reference: The same model with one pipe
  test: TRANSFORMTest.Fluid.Pipes.nParallel_SourcesAndWalls
  vars: ["unitTests.x[4]"]
  unit: K
  page: parallel-components
- kind: code
  what: "Pressure difference over 10 m of oil at rest while gravity doubles, all four classes"
  reference: "$\\rho g \\Delta z$ by hand"
  test: TRANSFORMTest.Fluid.Gravity.Gravity_Pipes
  vars: ["unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  scale: 100
  unit: "%"
  page: gravity
not_covered: |
  - Trace substances that pass through the wall of `GenericPipe_wWall_wTraceMass`.
  - The heat loss of one insulated pipe against a hand calculation.
  - Heat stored in the wall during a change, against an exact solution.
  - Heat through the wall of a pipe whose bore changes. The wall then has one mean radius.
  - Heat conduction in the fluid and side ports have tests, but no result listed here.
---
## Choosing

| Case | Class |
| --- | --- |
| One wall, with its temperature profile and heat ports on the outside | `GenericPipe_withWall` |
| Two walls, such as a clad pipe, or a wall with insulation and heat ports on the outside | `GenericPipe_withWallx2` |
| Wall and insulation that lose heat to the ambient, with one temperature for each layer | `GenericPipe_withWallAndInsulation` |
| One wall into which trace substances diffuse | `GenericPipe_wWall_wTraceMass`. It has no side ports and no heat conduction in the fluid. |

Use the [pipe without a wall](GenericPipe_MultiTransferSurface.html) if the temperature or the heat flow at the inner face is known. The fluid is calculated in the same way there and in all four classes.

## Equations

### Walls divided into nodes

In `GenericPipe_withWall`, `GenericPipe_withWallx2` and `GenericPipe_wWall_wTraceMass`, each wall is a ring with `nR` nodes along the radius and one node along the pipe for each fluid volume. A node has the mass $m$, the specific heat capacity $c_p$ and one temperature $T$:

$$m\, c_p \frac{dT}{dt} = \sum Q + Q_{gen}$$

$Q$ is the heat that comes from a neighbor, along the radius or along the pipe, and $Q_{gen}$ the heat made in the node. Between the nodes $i$ and $i+1$:

$$Q = \frac{\lambda_i + \lambda_{i+1}}{2}\, A\, \frac{T_i - T_{i+1}}{l}$$

$\lambda$ is the thermal conductivity, $A$ the area of the face between the nodes and $l$ their distance. At the inner face the wall gives its heat to the fluid through the film of the chosen `HeatTransfer` model.

The two walls of `GenericPipe_withWallx2` may have a contact resistance $R_c$ (`Rc_pps` plus its change `dRc_pps`) for each unit of area. $A_1$ is the outer face of the inner wall:

$$T_{wall,1} - T_{wall,2} = \frac{R_c\, Q}{A_1}$$

### Wall and insulation of one temperature

In `GenericPipe_withWallAndInsulation` each layer is a ring from $r_1$ to $r_2$ over the length $L$ of a volume. The heat flow from its inner to its outer face, and from the insulation to the ambient, is

$$Q = \frac{2 \pi L \lambda}{\ln(r_2/r_1)}\,(T_1 - T_2), \qquad Q = \alpha\, 2 \pi r_o L\, (T_o - T_{ambient})$$

$r_o$ and $T_o$ are radius and temperature of the outside of the insulation, and $\alpha$ is `alphas_ambient`. No heat flows along the layers.

### Trace substances in the wall

In `GenericPipe_wWall_wTraceMass` the substances diffuse through the wall by Fick's law. The flow between two nodes has the form of the heat flow, with the concentration $C$ in place of $T$ and the diffusion coefficient in place of $\lambda$. A node of volume $V$ stores the amount $C V$. At the inner face the concentration jumps:

$$\frac{C_{fluid}}{K_a} = \left(\frac{C_{wall}}{K_b}\right)^{n_b}$$

$C_{fluid}$ and $C_{wall}$ are the concentrations on the two sides of the face in mol/m³. $K_a$, $K_b$ and $n_b$ are `Ka`, `Kb` and `nb`. With $n_b = 2$ the wall follows Sieverts' law, as for hydrogen in metals.

## Assumptions and limits

- **Round walls.** The inner radius is the wetted perimeter divided by $2\pi$. In `GenericPipe_withWallAndInsulation` it follows from the area of the first heat transfer surface. A channel that is not round gets a round wall of the same circumference.
- **One mean inner radius** in the three classes with nodes, also where the bore of the pipe changes. The second wall begins where the first one ends, at each position along the pipe.
- **Ends without heat flow.** No heat flows along the wall into the next pipe.
- **One temperature around the pipe.** A wall that is heated from one side needs another model.
- **Heat stored in thick insulation.** In `GenericPipe_withWallAndInsulation` a layer stores heat at the temperature of its inner face. This is too much heat for a thick layer. The steady state does not depend on it.
- **No heat radiation** at the outside. Connect a model of it to `heatPorts`.

## Use

### Radial nodes

{{figure pipe-wall-nodes | Steady heat flow through a wall with constant conductivity, 100 °C inside and 20 °C outside. The figure solves the equations of the wall in the browser.}}

`nR` is a parameter of `Geometry`; the second wall has `nR_2`. With a film coefficient the first node lies on the inner face. The error of the steady heat flow is then:

| Wall thickness over inner radius | 0.1 | 0.2 | 0.5 | 1 | 2 |
| --- | --- | --- | --- | --- | --- |
| Too much heat, `nR = 1` | 5 % | 9 % | 22 % | 39 % | 65 % |
| Too much heat, `nR = 5` | 0.2 % | 0.4 % | 1 % | 2 % | 4 % |

- The error is smaller where the film or the outside limits the heat flow, because the wall is then only a part of the whole resistance.
- With `Ideal`, and always in `GenericPipe_wWall_wTraceMass`, the first node lies in the middle of its ring. The error is then smaller and has the other sign.
- The first node of the second wall of `GenericPipe_withWallx2` always lies on its inner face. With a contact resistance in every volume, the last node of the inner wall lies on its outer face; with `Ideal` this is also so for a single node.
- `GenericPipe_withWallAndInsulation` has no nodes to choose. Its conductivity is that at the mean of the two face temperatures. The steady heat flow is exact for any thickness if the conductivity is constant or changes linearly with the temperature. The heat `Q_gen` enters at the inner face of the wall.

### Inside and outside

- **Film inside:** the default of `HeatTransfer` is `Ideal`, with the wall as hot as the fluid. Choose another model if the temperature of the wall matters. The [page of the pipe](GenericPipe_MultiTransferSurface.html#heat-transfer) names the choices.
- **Outside,** in the three classes with nodes: the wall is insulated by default. Set `use_HeatTransferOuter = true` to get `heatPorts`, one for each volume. For a heat loss, connect a `Convection` resistance to them, with the outer area of all parallel pipes.
- **Two pipes in counterflow:** set `counterCurrent = true` in one of them, or the volumes meet in the wrong order.
- **Parallel pipes:** the heat flow at `heatPorts`, and all heat made in the walls, is that of all `nParallel` pipes together.
- **Tube heated by a current:** choose a model for `InternalHeatModel_wall`. The heat `Q_gen` of the default model is that of one node, so the total grows with the number of nodes. `TotalHeatGeneration` takes the total. `GenericPipe_withWallAndInsulation` has the input `Q_gen` for each volume instead.

### Thickness

- In `GenericPipe_withWall` and `GenericPipe_wWall_wTraceMass` the thickness belongs to `Geometry`. In `StraightPipe` it is `th_wall`, or `dr` for nodes of unequal thickness. The second wall of `GenericPipe_withWallx2` has `th_wall_2` and `dr_2`.
- `GenericPipe_withWallAndInsulation` takes `ths_wall` and `ths_insulation` itself, one value for each volume.
- `Rc_pps` has one value for each volume. The walls touch where it is zero. If it is zero in all volumes, a change during the run (`dRc_pps`) has no effect: for a gap that opens later, give one of them a small value.

### Start

The walls do not take over the start temperature of the fluid. A hot pipe with a wall at 25 °C first cools the fluid, without a message.

- In the three classes with nodes, set `T_a1_start`, the temperature of the inner face. The other start temperatures follow it, also those of the second wall. Its default is 25 °C for steel. The values are exact with `energyDynamics_wall = FixedInitial`, and otherwise a guess that the tool may replace.
- In `GenericPipe_withWallAndInsulation`, set `T_wall_start`. The insulation follows it.
- If the heat stored in the wall does not matter, `energyDynamics_wall = SteadyState` leaves it out. The insulation has its own `energyDynamics_insulation`, and the substances in a wall have `traceDynamics_wall`, which follows the setting for heat unless you set it.

### Trace substances

- Name the substances in the medium (`extraPropertiesNames`), and set `DiffusionCoeff_wall`. With its default, practically nothing enters the wall.
- The fluid counts a substance per mass of fluid, the wall in mol/m³. Set `MMs` in `TraceMassTransfer` to the molar mass; its default is 1 kg/mol.
- `use_TraceMassTransferOuter = true` adds `massPorts` on the outside. Without it the outer face is tight.

## Example

Water flows through a steel tube of 20 mm with a wall of 5 mm. Heaters on the outside give 10 kW. Copy the model into a new file and run it.

{{code pipe-with-walls.mo}}

After 200 s the water leaves at 32.0 °C. At that end the inner face of the tube is at 56.3 °C and the outer face at 76.6 °C. With `nR = 1` the outer face would be at 73.2 °C.

## Implementation

- **Place of the nodes.** With a film coefficient the first node lies on the inner face, so its temperature is the one that the film sees. This causes most of the error shown under [Radial nodes](#radial-nodes).
- **Method.** The walls use `ForwardDifference_1O`. The pipe models do not pass on the choice of another `ConductionModel`.
