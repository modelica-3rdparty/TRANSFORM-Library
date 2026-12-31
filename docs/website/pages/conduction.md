---
title: Heat conduction in a solid
class: TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D
kind: component
summary: These models divide a plane wall, a cylinder or a sphere into volumes along one, two or three dimensions. They calculate the temperature of each volume from conduction, stored heat and heat sources. Use them for walls, rods, fuel and structures.
limit: The default is one volume in a cube of 1 m. Set the geometry and the number of volumes. For a uniformly heated wall that is cooled on one side, the default gives a peak temperature rise that is 11 % too high with 3 volumes and 1 % too high with 10.
scope:
  code: Stored heat, moving material, sources, rings, parallel solids
  calculation: Sphere of 3 and 24 layers
  validation: Wall of a small pressurizer, as part of the whole tank
checks:
- kind: code
  what: "Temperature along each dimension, a ring and a sector with volumes of unequal size and density, 2-D and 3-D"
  reference: Averages by mass, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels.Conduction_TemperatureProfiles
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  unit: K
  page: wall-heat-storage
- kind: code
  what: "Heat that entered a wall over the heat it took up, at four times between 300 and 900 K, 1-D, 2-D and 3-D"
  reference: Energy balance; the ratio is 1
  test: TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels.FixedMass_HeatBalance
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  scale: 100
  unit: "%"
  page: wall-heat-storage
- kind: code
  what: "Total heat to bring the walls from 300 to 900 K"
  reference: Mass times rise of the enthalpy, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels.FixedMass_HeatBalance
  vars: ["unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  page: wall-heat-storage
- kind: code
  what: "Temperatures of a steel strip that moves through ten volumes, both directions, 1-D"
  reference: Independent solution of the same balances
  test: TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels.FixedMass_HeatBalance
  vars: ["unitTests.x[7]", "unitTests.x[8]", "unitTests.x[9]"]
  page: wall-heat-storage
- kind: code
  what: "Temperatures of the innermost and the outermost of 5 volumes of a uranium dioxide rod after a power pulse of 0.1 s, 1-D"
  reference: Independent solution of the same balances
  test: TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels.FixedMass_UO2Pulse
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: wall-heat-storage
- kind: code
  what: "Temperatures in tubes with rings, slices and sectors of unequal size and a given total heat, 1-D, 2-D and 3-D"
  reference: Resistances in series, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels.TotalHeat_UnequalVolumes
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[7]"]
  page: conduction-closures
- kind: code
  what: "Temperature difference in rings that are heated in one sector and cooled on the other side, 6 to 24 sectors, 1-D"
  reference: Resistances in parallel, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.Geometry.ClosedRings
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]"]
  page: geometry-face-areas
- kind: code
  what: "The same for five unequal sectors with each choice of the exposed states, mean of two rings in 2-D and of three in 3-D"
  reference: Resistances in parallel, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.Geometry.ClosedRings_States
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]"]
  page: geometry-face-areas
- kind: code
  what: "Temperature of one volume and mean temperature of heated plates with start values for dimension 1 only, 2-D"
  reference: Mean of the given values and a constant rate, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels.StartValues_OneDirection
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: conduction-closures
- kind: code
  what: "Heat flow through a steel sphere of 3 layers, conductivity that rises with temperature, 1-D"
  reference: The steps between the layers in series, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels.BackwardDifference_HeatAndMass
  vars: ["unitTests.x[8]"]
  page: conduction-closures
- kind: calculation
  what: "Heat flow through the same sphere with 24 layers"
  reference: Exact conduction through a sphere
  test: TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels.BackwardDifference_HeatAndMass
  vars: ["unitTests.x[9]"]
  note: With 3 layers the heat flow is 2.7 % below the exact one.
  page: conduction-closures
- kind: code
  what: "Fading of a temperature pattern between the poles of a thin shell, 6 volumes, `ParabolicFlux`, 2-D"
  reference: Exact solution
  test: TRANSFORMTest.HeatAndMassTransfer.Geometry.Shell_Poles
  vars: ["unitTests.x[6]", "unitTests.x[7]"]
  page: geometry-face-areas
- kind: validation
  what: "Pressure in a steel tank with steam and water while cold water is pushed in. Its wall is a `Conduction_1D` with 10 layers"
  reference: Measured pressure
  test: TRANSFORMTest.Experiments.Pressurizer_Surge
  vars: ["insurge.p"]
  scale: 1.0e-6
  unit: MPa
  level: system
  page: experiments/pressurizer
not_covered: |
  - A measured temperature inside a solid.
  - A size that changes its shape while `ParabolicFlux` is used.
  - Sudden changes against an exact solution with a limit of its own. Repeat such a run with twice the volumes and compare.
---
## Choosing

| Case | Class |
| --- | --- |
| Heat flows along one dimension: through a wall, along the radius of a rod, around a ring | `Conduction_1D` |
| Two dimensions, such as radius and length of a rod, or the cross-section of a bar | `Conduction_2D` |
| Three dimensions | `Conduction_3D` |

The library has three ways to calculate conduction in a divided solid. **Take the classes on this page for a new model.** They cover planes, cylinders and spheres, parallel solids, moving material and several choices for the heat flow between volumes.

| Folder in `DiscritizedModels` | When to take it |
| --- | --- |
| The folder itself: `Conduction_1D` to `Conduction_3D`, and `HMTransfer_1D` to `HMTransfer_3D` [with trace substances](HMTransfer_1D.html) | Every new model |
| `ClassicalMethod`: [`Cylinder_FD`](ClassicalMethod/Cylinder_FD.html), a rod or tube calculated at nodes instead of volumes | When you work with the fuel models of the library that contain it |
| `ModelicaMethod`: [older models](ModelicaMethod/Conduction_1D.html), built from lumped volumes and resistances | Only to keep an existing model running |

If one temperature is enough for the whole wall, use a [wall with one temperature](../Volumes/SimpleWall.html).

## Equations

Volume $i$ keeps the mass $m_i$ for the whole run. Its specific internal energy $u$ follows from its temperature $T_i$:

$$m_i \frac{du_i}{dt} = \sum Q + \frac{Q_{gen,i} + Q_{ext,i}}{N}, \qquad m_i = V_i\, \rho(T_{ref})$$

$\sum Q$ is the heat that comes from the neighbors and the ports, for one solid. $Q_{gen}$ is the heat made in the volume, $Q_{ext}$ the heat that enters at `port_external`, both for all $N$ (`nParallel`) solids together. The size $V_i$ is that at the start. The density $\rho$ is taken at the reference temperature of the material, 25 °C for most; `ds_reference` changes it.

Between the volumes $i$ and $i+1$, with the default `ForwardDifference_1O`:

$$Q = \frac{\lambda_i + \lambda_{i+1}}{2}\, A\, \frac{T_i - T_{i+1}}{l}$$

$\lambda$ is the thermal conductivity, $A$ the area of the face between the volumes and $l$ the distance between their nodes. A node is at the center of its volume. The node of an end volume with an exposed state is at the face, except in a closed ring and at the poles of a sphere. The [geometry](../ClosureRelations/Geometry/Models/Cylinder_1D_r.html) gives volumes, areas and distances.

`ParabolicFlux` lets the heat flow vary inside a volume, and $T_i$ is then the average of the volume. A volume with an exposed state has the temperature of its face instead. In the steady state and with constant conductivity, `ParabolicFlux` is exact for a wall, tube or shell without a source, and for a solid rod or ball with uniform heating and no exposed state.

In `Conduction_1D` the solid may move with the velocity $w$ (`velocity_1`). It then carries $w\, \rho(T_{ref})\, A$ times its specific enthalpy from each volume into the next.

## Assumptions and limits

- **Fixed mass.** A solid that changes its size in time is stretched or pressed: its mass and its temperature stay. The geometry has the cold size; thermal expansion is not calculated.
- **Same conductivity in all directions**, one material in the whole component. Use one component for each layer. Connected faces have the same temperature; put `Resistances.Heat.Contact` between them for a gap or a contact.
- **Range of the material.** `SS316`, for example, stops the run outside 0 to 1500 °C. The constant materials in `CustomSolids` stop it only outside 0 to 1 000 000 K. Melting is not calculated.
- **Moving material** needs a cross-section and a density that do not vary along the dimension, and a size that does not change. Nothing reports the contrary.
- **`ParabolicFlux` and a size that changes.** It is exact only if the wall keeps its shape. A solid rod that gets a hole during the run gives a wrong result without a message.
- **Rings.** A cylinder that is divided around the axis is closed only if you connect `port_a` with `port_b` of that dimension. Otherwise it has a slit: no heat passes from the last to the first sector.
- **States on both ends** (`exposeState_a1` and `exposeState_b1`) need at least two volumes. The run stops otherwise.

## Use

### Material

Redeclare `Material` with a solid from `Media.Solids`. The default is only a template, and the model does not translate with it.

### Volumes and exposed states

{{figure conduction-volumes | Wall 10 mm thick, insulated on the left, held at 350 K on the right, with 50 MW/m³ and a conductivity of 20 W/(m K). Steady state.}}

`exposeState_a1 = true` (default) puts the node of the first volume on the face, so the port has the temperature of a state. This suits a face that touches a fluid: the solver then has no extra equation to solve there. The heat has a longer way through the wall, and the peak rise of a uniformly heated wall or solid rod with $n$ equal volumes, cooled at `port_b1` only, is too high by the part $1/n^2$. Three ways to a better value:

- More volumes. The cost is one state each.
- A wall: `exposeState_a1 = false`. In the wall of the figure the peak is then exact.
- `ParabolicFlux` with `exposeState_a1 = false`, at least 3 volumes and `r_inner = 0` for a solid rod. The peak temperature is at `port_a1`.

With the default `ForwardDifference_1O`, keep the exposed state at the axis of a solid rod: a face without area cannot set the temperature of its port.

### Heat sources

| `InternalHeatModel` | You give | Heat of a volume |
| --- | --- | --- |
| `GenericHeatGeneration` (default, 0 W) | `Q_gen` | `Q_gen` in **each** volume, not in all together |
| `TotalHeatGeneration` | `Q_gen`, the total | The same part for every volume, whatever its size |
| `VolumetricHeatGeneration` | `q_ppp`, W/m³ | In proportion to its size |
| `OhmicHeatGeneration` | `I`, the current along dimension 1. In 2-D and 3-D `I` flows through **each** row of volumes: divide the total by the number of rows, or set `Is` | $R I^2$ with the resistance $R$ of the volume |

For a uniformly heated rod take `VolumetricHeatGeneration`. `TotalHeatGeneration` heats thin and thick rings equally, which puts too much heat at the center. All heats and currents are those of all parallel solids together. `OhmicHeatGeneration` needs a material with an electrical resistivity, such as copper.

### Start values

- Set `T_a1_start`, 25 °C by default for most materials. `T_b1_start` takes the same value unless you set it, and the sides of dimensions 2 and 3 take the mean of the two. A volume where sides meet takes the mean of these sides. For another profile give all values in `Ts_start`. In 2-D this can be one temperature everywhere, or a field between the four corners:

```modelica
Ts_start=fill(500, solid.geometry.nX, solid.geometry.nY)
Ts_start=TRANSFORM.Math.linspace_2Dcorner(T_11, T_1n, T_m1, T_mn,
    solid.geometry.nX, solid.geometry.nY)
```

`solid` is the name of your wall and `T_1n` the temperature at the start of dimension 1 and the end of dimension 2. In a cylinder divided over radius and length the numbers are `nR` and `nZ`.

- `energyDynamics` leaves the start to the solver by default (`DynamicFreeInitial`). Take `FixedInitial` when the start temperatures must hold.

### Temperature along one direction

`materials[i,j].T` is the temperature of each volume. In two and three dimensions the wall also has the temperature along each dimension, averaged by mass over the others: `Ts_1`, `Ts_2` and `Ts_3`. Volumes that all have no mass count equally. The average hides differences across the other dimensions. In a cylinder divided in $r$ and $z$, for example, `Ts_1` is the profile over the radius and `Ts_2` the one along the axis.

### Connections

- The ports carry the heat of all parallel solids. An open port passes no heat.
- A fixed temperature at a port with an exposed state gives that state two start values. With `FixedInitial` the run then does not start. Set `exposeState` of that port to false, or put a film resistance between them.
- `Conduction_2D` and `Conduction_3D` have arrays of ports on each side. `adiabaticDims = {false, true}` stops the heat between volumes along the second dimension. Then set `exposeState_a2 = true` and `exposeState_b2 = true` and leave these ports open. A port without a state has no temperature there, and the model does not translate. This needs at least two volumes in that dimension; with one, leave `adiabaticDims` as it is, because open ports pass no heat.
- `port_external` heats each volume directly, for example with the power of a [reactor model](../../Nuclear/ReactorKinetics/PointKinetics_L1_powerBased.html). `Conduction_3D` does not have it.

## Example

A rod of 20 mm diameter and 1 m length is heated with 50 MW/m³ and cooled by water of 300 K. Copy the model into a new file and run it.

{{code conduction.mo}}

After 100 s the surface is at 350.0 K and the axis at 412.5 K. The rod gives 15 708 W to the water. By hand: 15 708 W over a film of 0.0628 m² with 5000 W/(m² K) take 50 K, and the rise inside is $q''' R^2 / (4 \lambda)$ = 62.5 K.

## Implementation

- **Cost of `ParabolicFlux`.** Each heat flow depends on all volumes of its line, so the cost grows with the square of their number. For a finely divided wall take `ForwardDifference_1O`.
- **Conductivity** is taken at the temperature of each node and averaged between two nodes.
