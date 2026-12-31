---
title: Choosing models for walls, heat resistances and heat boundaries
class: TRANSFORM.HeatAndMassTransfer
kind: package
group: Heat and mass transfer in solids
summary: This group holds walls and rods that store heat, resistances that do not, and boundaries that set a temperature or a heat flow. The same parts exist for trace substances such as tritium.
---
## Choosing

**Start with `Conduction_1D`** for a wall or a rod, and with a resistance for a layer whose stored heat does not matter.

| Case | Take | Reason |
| --- | --- | --- |
| Temperature inside a wall or a rod | [`Conduction_1D`](../HeatAndMassTransfer/DiscretizedModels/Conduction_1D.html) | Volumes along the path of the heat |
| Tube wall along a pipe | [`Conduction_2D`](../HeatAndMassTransfer/DiscretizedModels/Conduction_1D.html) | One row of volumes for each pipe volume |
| Thin wall that has to warm up | [`SimpleWall`](../HeatAndMassTransfer/Volumes/SimpleWall.html) | Enough below a Biot number of 0.1 |
| Insulation, layer without stored heat | [`Plane`](../HeatAndMassTransfer/Resistances/Heat/Plane.html), `Cylinder` | Follows a change at once |
| Gap or joint between two solids | [`Contact`](../HeatAndMassTransfer/Resistances/Heat/Plane.html) | You give the resistance for 1 m² |
| Surface and fluid | [`Convection`](../HeatAndMassTransfer/Resistances/Heat/Convection.html) | You give the coefficient |
| The same, coefficient from the flow | [`ConvectionMedia_singleNode`](../HeatAndMassTransfer/Resistances/Heat/Convection.html) | You choose fluid and formula; the default has no resistance |
| Hot surface to the room | [`Radiation`](../HeatAndMassTransfer/Resistances/Heat/Radiation.html) | Connect it beside `Convection` |
| Finned surface | [`Fin`](../HeatAndMassTransfer/FinEfficiency/StraightRectangular.html) | Takes the efficiency from a model of the fin |
| Tritium or hydrogen through a wall | [`HMTransfer_1D`](../HeatAndMassTransfer/DiscretizedModels/HMTransfer_1D.html) | Heat and diffusion in one wall |
| Given temperature or heat flow | [`Temperature`](../HeatAndMassTransfer/BoundaryConditions/Heat/Temperature.html), `HeatFlow` | Constant, or from a signal |
| Given concentration | [`Concentration`](../HeatAndMassTransfer/BoundaryConditions/Mass/Concentration.html) | Constant, or from a signal |

### What fits together

- **Conduction model:** a [geometry](../HeatAndMassTransfer/ClosureRelations/Geometry/Models/Cylinder_1D_r.html) with the same number of dimensions, such as `Cylinder_1D_r`, and a `Material` from [Media.Solids](overview-materials.html). The default material does not translate.
- **Wall and [pipe](../Fluid/Pipes/GenericPipe_MultiTransferSurface.html):** `Conduction_2D` with `Cylinder_2D_r_z`, and `nZ` equal to `nV` of the pipe. Connect `heatPorts[:,1]` to `port_a1`, with `use_HeatTransfer = true` and a heat transfer model in the pipe.
- **Wall and a fixed temperature:** put a resistance in between, or the start can fail.
- **Fluid and metal with tritium:** [`SolubilityInterface`](../HeatAndMassTransfer/Resistances/Mass/Plane.html) in between. Give the solubilities and the diffusion coefficient of the wall; by default practically nothing diffuses.
- **One part for many equal ones:** [`ParallelFlow`](../HeatAndMassTransfer/BoundaryConditions/Heat/Temperature.html), unless the component has its own `nParallel`.

### Not in this group

[Pipe with its wall](../Fluid/Pipes/GenericPipe_withWall.html), [wall between two fluids](overview-exchangers.html), [fuel rod](../Nuclear/FuelModels/Regions_3_FD2DCyl.html), and [formulas for heat transfer coefficients](overview-correlations.html). The packages `ClassicalMethod` and `ModelicaMethod` hold older conduction models; do not take them for a new model.
