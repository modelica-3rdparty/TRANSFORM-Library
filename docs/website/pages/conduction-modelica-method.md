---
title: Heat conduction built from volumes and resistances (older models)
class: TRANSFORM.HeatAndMassTransfer.DiscretizedModels.ModelicaMethod.Conduction_1D
kind: component
summary: These older models join lumped volumes and plane resistances into a wall, a cylinder or a sphere. They give the temperature of each volume. They stay in the library for existing models.
limit: Take `DiscretizedModels.Conduction_1D` to `Conduction_3D` for a new model. In `Conduction_12D` and `Conduction_123D` only dimension 1 conducts until you set `use_dim2` and `use_dim3`.
scope:
  code: Plates, blocks, layers of steel, rings, stored heat
  calculation: No refinement recorded
  validation: No measurement compared yet
none:
  calculation: No refinement has been recorded. The step from volume to volume is that of the default method of [`Conduction_1D`](../Conduction_1D.html), where a figure shows the error for a heated wall. Repeat your run with twice the volumes and compare.
  validation: No measurement has been compared yet.
checks:
- kind: code
  what: "Temperature at a corner while a profile fades in a plate of 4 x 3 and 8 x 6 volumes and in a block of 3 x 2 x 4 and 4 x 4 x 6, `Conduction_12D` and `Conduction_123D`"
  reference: Exact solution on the same volumes
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.ModelicaMethod_Conduction
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]"]
  page: conduction-closures
- kind: code
  what: "Heat flow and temperature of the second layer in three parallel steel walls with unequal layers, conductivity that rises with temperature, `Conduction_12D` and `Conduction_123D`"
  reference: Integral of the conductivity, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.ModelicaMethod_Conduction
  vars: ["unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]"]
  page: conduction-closures
- kind: code
  what: "Temperature of the second layer with heat made in each layer and constant conductivity, `Conduction_12D`"
  reference: Resistances of the layers, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.ModelicaMethod_Conduction
  vars: ["unitTests.x[9]"]
  page: conduction-closures
- kind: code
  what: "Lowest and highest temperature of insulated solids, two of them cylinders, with volumes of different sizes, heated with 1 kW/kg for 200 s, all three classes"
  reference: Energy balance, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.FixedMass_GivenPower
  vars: ["unitTests.x[11]", "unitTests.x[12]", "unitTests.x[13]", "unitTests.x[14]", "unitTests.x[15]", "unitTests.x[16]"]
  page: wall-heat-storage
- kind: code
  what: "Temperatures in closed rings of five unequal sectors, heated in one and cooled in two, and in a shell from pole to pole, with the state at either side of the seam, all three classes"
  reference: Network of the sectors, solved independently
  tests: [TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.ModelicaMethod_Ring, TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels.ModelicaMethod_RingStates]
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  page: conduction-closures
not_covered: |
  - Heat that flows along the radius of cylinders and spheres.
---
## Choosing

**For a new model take [`DiscretizedModels.Conduction_1D`](../Conduction_1D.html), `Conduction_2D` or `Conduction_3D`.** They use the same geometry models and add a choice of methods, several kinds of heat sources, and a solid that moves. The classes of this page are for existing models.

| Case | Class |
| --- | --- |
| One dimension divided | `Conduction_1D` |
| Two dimensions divided | `Conduction_12D` |
| Three dimensions divided | `Conduction_123D` |

To replace one of them, change these names. Set `Ts_start` in both, because the newer models spread the start temperatures differently. With constant properties the results are then the same. They differ where the conductivity does not follow a straight line over the temperature: the older models take it at the mean temperature of two volumes, the newer ones take the mean of both conductivities.

| Here | In `DiscretizedModels.Conduction_1D` to `Conduction_3D` |
| --- | --- |
| Input `Q_gen` | `InternalHeatModel = GenericHeatGeneration` with `Q_gens` |
| `Material`, stainless steel 316 by default | `Material` has no usable default. Set `Media.Solids.SS316` or your own |
| `use_dim2 = false` in 2-D | `adiabaticDims = {false, true}`, `exposeState_a2 = true` and `exposeState_b2 = true`. With one volume in that dimension change nothing: open ports pass no heat. In 3-D the array has three values |
| `use_HeatTransfer = true` and `heatPort_external` | `port_external`, always there in 1-D and 2-D |
| `d`, `cp` and `lambda` given | A material with constant values from `Media.Solids.CustomSolids` |
| `unitCell[i].T` | `materials[i].T` |

## Equations

Each volume stores heat with its mass $m = V \rho(T_{ref})$ and heat capacity $c_p$:

$$m\, c_p \frac{dT}{dt} = \sum Q + \frac{Q_{gen}}{N}$$

$Q_{gen}$ is the heat made in the volume, in all $N$ (`nParallel`) solids together. $\sum Q$ is the heat from the neighbors and the ports for one solid. Between two neighbors, with the area $A$ of the face between them and their distance $l$:

$$Q = \lambda\, A\, \frac{T_1 - T_2}{l}$$

$\lambda$ is the conductivity at the mean of the two temperatures.

## Assumptions and limits

- **Fixed mass** with the size at the start and the density at the reference temperature of the material, or the value of `d` at the start with `use_Density = true`.
- **Curved bodies and heated walls** have an error that falls as the number of volumes rises. The steady heat flow is exact in a plane wall without a source and with constant conductivity.
- **Rings** of a cylinder divided around its axis are closed only if you connect the `port_a` of that dimension with its `port_b`. Otherwise no heat passes from the last to the first sector.
- **Range of the material:** outside it the run goes on with a warning, and the properties are extrapolated. The newer [`Conduction_2D`](../Conduction_1D.html) stops there. Nothing is checked when density, heat capacity and conductivity are all your own values.

## Use

- Connect a signal to every element of `Q_gen`, with zeros if there is no source.
- In `Conduction_12D` and `Conduction_123D` set `use_dim1`, `use_dim2` and `use_dim3` for the directions that conduct. A direction that is off has no ports.
- `use_Density`, `use_HeatCapacity` and `use_Lambda` replace a property of the material by `d`, `cp` or `lambda`. Their default is 1: give all values you switch on.
- Every volume starts at the mean of the start temperatures of all ends. Set `T_a1_start`, and `T_b1_start` if the other end differs. The ends of the other dimensions take the mean of the two. Or give all values in `Ts_start`. By default they are a first guess for the solver; `energyDynamics = FixedInitial` holds them.

## Example

A plate of 10 mm and 1 m² with 500 kW, held at 350 K on one side, with the older class and with its replacement. Copy the model into a new file and run it.

{{code conduction-modelica-method.mo}}

After 100 s both have 482.8 K in the first volume and 381.3 K in the last one. The exact peak is 350 K + $q''' L^2/(2\lambda)$ = 475 K. The excess of 7.8 K comes from the four volumes and falls with their number.
