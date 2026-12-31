---
title: Finite difference cylinder
class: TRANSFORM.HeatAndMassTransfer.DiscretizedModels.ClassicalMethod.Cylinder_FD
kind: component
summary: This model calculates the temperatures at nodes along the radius and the length of a rod or tube. Boundary conditions for rows of nodes, and connectors to pipes and reactor models, belong to it. The fuel models of the library use it.
limit: For a new model take `Conduction_2D`. Outside the temperature range of the material this model only warns and goes on with extrapolated properties, where `Conduction_2D` stops.
scope:
  code: Rods and tubes, end faces, connectors
  calculation: Cooling tubes with 5 and 20 nodes
  validation: No measurement compared yet
none:
  validation: No measurement has been compared yet. For a fuel rod, compare the temperature at the center with data for your fuel and your gap.
checks:
- kind: code
  what: "Steady temperatures and heat flows of the four one-dimensional methods, 3 to 9 nodes, 0 to 8 MW/m³"
  reference: Exact solutions for a constant conductivity
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.ClassicalCylinder_SteadyMethods
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]"]
  page: conduction-parts
- kind: code
  what: "Temperatures of tubes that cool from the surface, and of a profile along the axis that fades, one-dimensional methods, 4 to 20 nodes"
  reference: Independent solution of the same balances
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.ClassicalCylinder_TransientMethods
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]", "unitTests.x[9]"]
  page: conduction-parts
- kind: code
  what: "Center temperature of a uranium dioxide rod after a power pulse of 0.1 s, `Cylinder_FD` with 6 nodes"
  reference: Independent solution of the same balances
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.FixedMass_UO2Pulse
  vars: ["unitTests.x[3]"]
  page: wall-heat-storage
- kind: code
  what: "Areas of the nodes and average temperatures at the end faces of a rod, heat flow through an end face of a rod and a ring"
  reference: Formulas, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.ClassicalCylinder_EndFaces
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]"]
  page: conduction-parts
- kind: code
  what: "Power, temperatures and heat flows through `AxialPowToNodeVolHeat_2DCyl`, `NodeToVolumeHeatPort` and `ScalePower`"
  reference: Mean values and heat balances, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.Classical_Interfaces
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]", "unitTests.x[9]"]
  page: conduction-parts
- kind: code
  what: "Heat flows between zones with a moving border and fixed wall areas, `VariableArea`"
  reference: Independent calculation of the overlaps
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.VariableArea_Balance
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]"]
  page: conduction-parts
- kind: code
  what: "Heat flows and temperatures while one of two or three zones is empty, `VariableArea`"
  reference: Independent calculation of the overlaps
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.VariableArea_EmptyZone
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  page: conduction-parts
- kind: code
  what: "Temperature of an insulated tube of 0.7 to 3.1 m radius and of a rod of 24 volumes with an even source, heat made in the tube, `Cylinder_FD`"
  reference: Heat source over heat capacity, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.ClassicalCylinder_LargeTube
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: conduction-parts
- kind: calculation
  what: "Temperature at the inner surface of tubes that cool from the outside, 5 and 20 nodes along the radius"
  reference: Exact solution
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.ClassicalCylinder_TransientMethods
  result: "within 0.4 K with 5 nodes and 0.02 K with 20, of a fall of up to 142 K"
  page: conduction-parts
- kind: code
  what: "Temperatures at the axis and at node 10 of 20 in a heated steel rod, `Cylinder_FD`, conductivity that rises with temperature"
  reference: Exact solution
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.ClassicalCylinder_VariableConductivity
  vars: ["unitTests.x[3]", "unitTests.x[4]"]
  page: conduction-parts
not_covered: |
  - Heat flow along the radius and the length at the same time, against an exact solution.
  - Nodes at unequal distances along the radius, or along the axis with heat flow along it.
  - `AxPowTOAxVolHeat`.
---
## Choosing

**For a new model take [`Conduction_2D`](../Conduction_1D.html) with the geometry `Cylinder_2D_r_z`.** It covers the same rod or tube and also has parallel rods, ports for a given heat flow and a choice of methods for few volumes. Take `Cylinder_FD` when you build on the fuel models of the library, or when you need the temperature at the center and at the surface as a node of its own.

| Case | Class |
| --- | --- |
| Rod or tube | `Cylinder_FD` |
| Its method, set as `SolutionMethod_FD`: nodes on the end faces | `NodeCentered_2D` (default), or `NodeCentered_1DRadial` and `NodeCentered_1DAxial` for heat along one direction only |
| Its method: nodes at the centers of axial volumes, to connect a pipe volume to each | `AxVolCentered_2D`, `AxVolCentered_1DRadial`, `AxVolCentered_1DAxial` |
| Insulated face | `Adiabatic_FD` |
| Face with a given temperature | `FixedTemperature_FD` |
| Face with a heat transfer coefficient | `Convection_FD`, or `Convection_constantArea_2DCyl` for evenly spaced nodes |
| Power of axial sections, for example from a reactor model | `AxialPowToNodeVolHeat_2DCyl` for the `NodeCentered` methods, `AxPowTOAxVolHeat` for the `AxVolCentered` ones |
| Surface nodes to the volumes of a pipe | `NodeToVolumeHeatPort` for the `NodeCentered` methods |
| One rod stands for many | `ScalePower`. For a new model `BoundaryConditions.Heat.ParallelFlow` does the same for one port. |
| Zones that change their size, such as water and steam, along a wall of fixed areas | `VariableArea` |

## Equations

A node stands for the material up to halfway to its neighbors, with the `AxVolCentered` methods for its axial volume. With the volume $V$, its mass $m$, the heat capacity $c_p$ and the heat source $q'''$:

$$m\, c_p \frac{dT}{dt} = \sum_{neighbors} \lambda\, A\, \frac{T_n - T}{\Delta} + q''' V + Q_{port}$$

The mass is the volume at the start times the density at the reference temperature of the material, 25 °C for most. $A$ is the area halfway to the neighbor $n$, and $\Delta$ the distance to it. $\lambda$ is the mean of the conductivities of the two nodes. $Q_{port}$ is the heat that enters through a port, for nodes on a face.

`VariableArea` gives each zone the mean temperature of the wall it covers, and spreads its heat evenly over its area.

## Assumptions and limits

- **Uniform heat, constant conductivity.** The steady temperatures of a solid rod cooled at its surface only are then exact at the nodes, also with few nodes. In other cases the error falls as the number of nodes rises.
- **Fixed mass.** A size that changes during the run does not change the mass. Give the cold size.
- **Range of the material.** Outside it the run goes on with a warning, and the properties are extrapolated.
- **Ports have the temperature of a node.** A node at a corner belongs to two rows of ports. Fix its temperature in only one of them.
- **AxVolCentered:** the bottom and top ports are at the centers of the first and the last volume. The half volumes up to the faces do not conduct along the axis.
- **`NodeToVolumeHeatPort`** gives half of the heat of the first volume to the first node. This is an approximation where the heat flux changes along the first two nodes. A profile and its mirror image give slightly different results.
- **`VariableArea`** stops the run if zones and wall do not have the same total area. An empty zone has the temperature of the wall at its border, and heat given to it goes there.

## Use

### Position of the nodes

{{figure cylinder-nodes | Right half of a rod with its nodes, and a pipe beside it. Dashed lines divide the material between the nodes.}}

- `rs` holds the radii and `zs` the heights of the nodes. By default they are evenly spaced from the inner to the outer radius, and from 0 to `length`.
- **`NodeCentered`:** `zs` has to start at 0 and end at `length`, within 1 % of the length. Otherwise the run stops with a message.
- **`AxVolCentered`:** set `zs` to the centers of the volumes, for $n$ equal ones from `length`/(2n) to `length` − `length`/(2n). The volumes have to add up to `length` within 1 %. Otherwise the run stops with a message, also with the default `zs`.
- Both numbers of nodes are at least 2. Heat only along the radius still needs two axial nodes. `AxialPowToNodeVolHeat_2DCyl` and `NodeToVolumeHeatPort` need at least 3.
- The connectors for power take the power of equal axial sections, `nZ` − 1 for the `NodeCentered` methods and `nZ` for the `AxVolCentered` ones.

### Heat source and start

- Set `use_q_ppp = true` to get the input `q_ppp_input[nR, nZ]`, in W/m³ for each node. The first index counts from the inside outward, the second from the bottom up.
- The start temperature is `Tref`, 0 °C by default. Set it, or `Ts_start` for each node. `energyDynamics = FixedInitial` holds the nodes at it.

### Convection

Give `Convection_FD` the area of each node, for example `Areas = rod.solutionMethod.A_outer`. Without `Areas` the run stops with a message. `Convection_constantArea_2DCyl` calculates the areas from `r_inner`, `r_outer` and `length`, which are 1 m by default: a value left out can give a wrong area without a message. Its switches select the outer surface with `NodeCentered` nodes; `isVolCentered`, `isInner` and `isAxial` select the others.

## Example

A rod of 20 mm diameter and 1 m length is heated with 50 MW/m³ and cooled by water of 300 K. It is the rod of the page on [heat conduction](../Conduction_1D.html). Copy the model into a new file and run it.

{{code cylinder-finite-differences.mo}}

After 100 s the surface is at 350.0 K and the axis at 412.5 K. By hand: the film takes 50 K, and the rise inside is $q''' R^2/(4 \lambda)$ = 62.5 K.

## Implementation

- **Average temperature.** `solutionMethod.T_effective` weights each node with its volume. With few nodes it is a little below the average of the exact profile: 380.3 K for 381.3 K in the example.
