---
title: Convection between a surface and a fluid
class: TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Convection
kind: component
summary: These models give the heat that passes between a surface and a fluid. The heat transfer coefficient is a value you give, or it follows from the flow with a correlation chosen from a list.
limit: The heat ports carry only temperature and heat flow. In the classes with a correlation you have to give pressure, flow and size as well. The default pressure is 1 bar and the default flow is zero, without a message.
scope:
  code: Given coefficients down to 0, default areas, water in a tube
not_applicable:
  calculation: Each segment is one formula. How many segments a tube needs depends on the correlation.
none:
  validation: No measurement has been compared with these classes. The heat transfer coefficient decides the error; see the page of the correlation.
checks:
- kind: code
  what: "Temperature of a body that cools while the coefficient falls to 0, `Convection`"
  reference: Exponential solution, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.Resistances.Resistances_NoTransfer
  vars: ["unitTests.x[1]"]
  page: resistances
- kind: code
  what: "Heat flow with a given coefficient and the default area of a round tube, `ConvectionMedia` and `ConvectionMedia_singleNode`, and of a square duct"
  reference: Coefficient times area times temperature difference, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.Resistances.ConvectionMedia_Defaults
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: given-coefficients
- kind: code
  what: "Heat flow and resistance of `ConvectionMedia_singleNode` with the correlation `Nus_SinglePhase_2Region`, turbulent water of 300 K in a tube of 20 mm, wall at 350 K"
  reference: Equation for a smooth tube with properties of water from IAPWS-IF97, outside Modelica
  test: TRANSFORMTest.HeatAndMassTransfer.Resistances.ConvectionMedia_Water
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: given-coefficients
- kind: code
  what: "Heat flow, `ConvectionMediaSimple` with water"
  reference: Coefficient times area times temperature difference, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.Resistances.ConvectionMedia_Water
  vars: ["unitTests.x[3]"]
  page: given-coefficients
- kind: code
  what: "Wall temperature and heat flow with the default model `Ideal`, `ConvectionMedia_singleNode`"
  reference: Resistance of the wall in front, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.Resistances.Convection_GivenCoefficients
  vars: ["unitTests.x[8]", "unitTests.x[9]"]
  page: given-coefficients
- kind: code
  level: system
  what: "Heat out of two and of four hot zones into a wall, `Convection` on both sides"
  reference: Heat balance, solved outside Modelica
  test: TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels.VariableArea_Balance
  vars: ["unitTests.x[5]", "unitTests.x[8]"]
  page: conduction-parts
not_covered: |
  - `ConvectionMedia` with a correlation. The correlations have checks of their own on [their page](../../ClosureRelations/HeatTransfer/Models/Nus_SinglePhase_2Region.html).
---
## Choosing

| Case | Class |
| --- | --- |
| You know the heat transfer coefficient | `Convection` |
| The coefficient follows from the flow, one segment | `ConvectionMedia_singleNode` |
| The same for a tube or wall with several segments along the flow | `ConvectionMedia` |
| A given coefficient, in an existing model that uses this class | `ConvectionMediaSimple` |

Inside a pipe or a volume, use the heat transfer models of that component instead: they know the pressure and the flow. For substances see [mass transfer resistances](../Mass/Plane.html).

## Equations

$$Q = \alpha\, A\, (T_a - T_b), \qquad R = \frac{1}{\alpha A}$$

$Q$ is the heat flow from the surface (`port_a`) to the fluid (`port_b`), $\alpha$ the heat transfer coefficient, $A$ the area (`surfaceArea`) and $R$ the resistance. `ConvectionMedia` has these equations for each segment.

With a correlation, $\alpha$ comes from the model chosen in `HeatTransferCoeff`, usually from the Nusselt number $Nu$, the conductivity of the fluid $\lambda$ and the size $D$ (`dimension`), with the velocity $v$ from the mass flow $\dot m$, the density $\rho$ and the flow area $A_c$ (`crossArea`):

$$\alpha = Nu\, \frac{\lambda}{D}, \qquad v = \frac{\dot m}{\rho\, A_c}$$

The equations of the [heat transfer models](../../ClosureRelations/HeatTransfer/Models/Nus_SinglePhase_2Region.html) are on their own page.

## Assumptions and limits

- **No storage** in the film between surface and fluid.
- **One coefficient for the whole area** of a segment.
- **`Ideal`**, the default of `HeatTransferCoeff`, gives surface and fluid the same temperature. This holds for any flow and any area.
- **The range of the correlation** is that of the chosen model. The resistance adds no check.
- **No flow, no area or no coefficient:** with `alpha = 0` or an area of 0 no heat passes, except with `Ideal`. The correlations for a tube keep a lower limit at rest.

## Use

### What to give

{{figure convection-segments | Tube of 0.6 m in three segments of 0.2 m, with the hot wall above and the fluid below. The red ports carry temperature and heat flow. Flow, pressure and size are inputs.}}

| Quantity | `ConvectionMedia_singleNode` | `ConvectionMedia` | If you leave it out |
| --- | --- | --- | --- |
| Fluid | `Medium` | `Medium` | Moist air |
| State | `p`, or the whole `state` | `states` | 1 bar, at the temperature of `port_b` |
| Flow | `v` or `m_flow` | `m_flows` | At rest |
| Size | `dimension`, or `crossArea` and `perimeter` | `dimensions` | `ConvectionMedia_singleNode`: you have to give it, and no message names a forgotten size. `ConvectionMedia`: 1 m |
| Length along the flow | `dlength` | `dlengths` | 1 m each |
| Areas, when the channel is not round | From `crossArea` and `perimeter` | `crossAreas`, `surfaceAreas` | Those of a round tube |

- **The pressure matters for water.** At 400 K and the default of 1 bar the fluid is steam. In the tube of the example, with a wall at 420 K, 1.2 W pass in place of 1221 W at 10 bar. There is no message.
- **Take the values from the neighbor.** When the fluid is a volume, set `state = volume.medium.state` and its flow, so that both follow the run. The state must have the temperature of `port_b`: the properties come from the state, the temperature difference from the ports.
- **A channel that is not round** needs a laminar Nusselt number for its shape, too. The default belongs to a round tube.
- **Order of the segments:** segment 1 is at the inlet when the flow is positive.

### Free convection

When only the temperature difference moves the fluid, choose [`FreeConvection`](../../ClosureRelations/HeatTransfer/Models/FreeConvection.html) as `HeatTransferCoeff` and leave the flow at 0.

### Your own coefficient

In `Convection`, `alpha` can be any expression. It can contain the temperatures of the ports, for example `alpha = 1.3*max(0.1, abs(film.port_a.T - film.port_b.T))^0.25` in a component named `film`; use the constant of your own correlation. The lower limit keeps the slope finite when the temperatures meet.

`ConvectionMediaSimple` calculates the same heat flow. Its `Medium`, `p`, `state`, `v` and `dimension` have no effect and are deprecated: version 2.0.0 removes them. Take `Convection` for a new model.

## Example

Water at 350 K and 10 bar flows at 1 m/s through 0.1 m of a tube of 20 mm, whose wall is at 400 K. Copy the model into a new file and run it.

{{code convection-resistances.mo}}

The coefficient is 9145 W/(m² K) and 2873 W pass into the water. By hand: at the film temperature of 375 K the Reynolds number is 70 440 and the Prandtl number 1.718. The turbulent equation of the [model](../../ClosureRelations/HeatTransfer/Models/Nus_SinglePhase_2Region.html#equations) gives a Nusselt number of 269.4, 18 % more than far from the inlet: the middle of the segment is 2.5 diameters from the inlet. The area is 0.00628 m².
