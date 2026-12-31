---
title: Conduction and contact resistances
class: TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Plane
kind: component
summary: These models give the heat that passes through a wall, a tube, a ball or a contact between two parts, from the temperatures at both sides. Connect them in a row for several layers and side by side for parallel paths.
limit: A resistance stores no heat. The heat flow follows a change of temperature at once, in a thick wall much too early. Use `Conduction_1D` or `SimpleWall` when the wall has to warm up.
scope:
  code: All classes, hollow shapes
not_applicable:
  calculation: Each model is one formula. Nothing is divided in space or time.
none:
  validation: No measurement has been compared yet. The formulas are exact for a constant conductivity, so the error of a real case lies in the conductivity, the contact and the heat that takes another way.
checks:
- kind: code
  what: "Heat flow through a plate whose conductivity rises during the run, into a gas in a pipe and into a gas in a volume, `Plane`"
  reference: Conduction through a plate, by hand
  test: TRANSFORMTest.Fluid.ClosureRelations.WallHeat_OneSurface
  vars: ["unitTests.x[8]", "unitTests.x[9]"]
  page: wall-heat-transfer-models
- kind: code
  what: "Heat flow while the temperature difference changes its sign, `Specified_Resistance`"
  reference: Temperature difference over resistance, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.Sensors_HeatAndTemperature
  vars: ["unitTests.x[1]"]
  page: utilities-and-sensors
- kind: code
  what: "Heat flow and resistance 50.001 and 100.001 s after a step of the surface temperature by 100 K, `SemiInfinitePlane`"
  reference: Exact solution for a semi-infinite solid
  test: TRANSFORMTest.HeatAndMassTransfer.Resistances.SemiInfinitePlane_Start
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: given-coefficients
- kind: code
  what: "Heat flow and temperatures with a joint of 0 K/W, a contact whose resistance falls to 0, a tube layer without thickness and convection in a row"
  reference: Resistances in a row, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.Resistances.Resistances_NoResistance
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: resistances
- kind: code
  what: "Sum of the temperatures of four bodies that cool through a plane, a tube wall, a shell and a semi-infinite solid while the conductivity falls to 0"
  reference: Exponential solutions, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.Resistances.Resistances_NoTransfer
  vars: ["unitTests.x[4]"]
  page: resistances
not_covered: |
  - `Cylinder` and `Sphere` without a hole.
references:
- {key: Incropera2007, text: "F. P. Incropera, D. P. DeWitt, T. L. Bergman, A. S. Lavine. *Fundamentals of Heat and Mass Transfer*, 6th edition, 2007. Chapters 3 and 5."}
---
## Choosing

| Case | Class |
| --- | --- |
| Flat wall or layer | `Plane` |
| Tube wall or insulation, heat along the radius | `Cylinder` |
| Shell of a ball, heat along the radius | `Sphere` |
| Gap or joint between two solids that touch | `Contact` |
| You know the resistance in K/W | `Specified_Resistance` |
| Thick solid shortly after its surface changed its temperature | `SemiInfinitePlane` |

For a surface and a fluid see [convection](Convection.html), for [fins](../../FinEfficiency/StraightRectangular.html) and [radiation](Radiation.html) their pages. A wall that stores heat is a [solid volume](../../Volumes/SimpleWall.html) or a [solid divided into volumes](../../DiscretizedModels/Conduction_1D.html).

## Equations

All models have the same balance. $Q$ is the heat flow from `port_a` to `port_b` and $R$ the resistance in K/W:

$$Q\, R = T_a - T_b$$

| Class | Resistance [Incropera2007] |
| --- | --- |
| `Plane`, thickness $L$, area $A$ | $R = \dfrac{L}{\lambda A}$ |
| `Cylinder`, length $L$, radii $r_i$ and $r_o$ | $R = \dfrac{\ln(r_o/r_i)}{2 \pi \lambda L}$ |
| `Cylinder`, solid, $r_i = 0$ | $R = \dfrac{1}{4 \pi \lambda L}$ |
| `Sphere` | $R = \dfrac{1}{4 \pi \lambda}\left(\dfrac{1}{r_i} - \dfrac{1}{r_o}\right)$ |
| `Sphere`, solid, $r_i = 0$ | $R = \dfrac{1}{8 \pi \lambda r_o}$ |
| `Contact`, resistance of 1 m² $R''$ (`Rc_pp`), area $A$ | $R = \dfrac{R''}{A}$ |
| `SemiInfinitePlane`, time $t$, thermal diffusivity $a$ (`alpha_d`) | $R = \dfrac{\sqrt{\pi a t}}{\lambda A}$ |

$\lambda$ is the thermal conductivity.

## Assumptions and limits

- **No storage.** The heat flow is the same at both ports at every moment.
- **One direction.** Heat flows straight through the wall or along the radius. Edges and supports need a path of their own.
- **A solid cylinder or sphere** joins the temperature at its center to that of its surface, for heat that is made evenly inside. It is not a resistance for heat that passes through.
- **`SemiInfinitePlane`** is exact for a surface temperature that changes once and then stays. It does not remember what happened before. It holds until the heat reaches the far side of the solid, at a depth of about $4\sqrt{a t}$: 89 mm after 100 s in steel with $a$ = 5·10⁻⁶ m²/s. The run goes on after that without a message.
- **Limits of the sizes.** An area or a conductivity of 0 passes no heat. An outer radius below the inner one stops the run with a message.
- **A resistance of 0** joins both ports at one temperature. It needs another resistance in the row: the model does not start with a resistance of 0 alone between two fixed temperatures, or between two bodies that both start at a given temperature.

## Use

- **Conductivity that depends on the temperature:** give `lambda` as an expression with the mean of the two port temperatures, for example `lambda = 10 + 0.015*0.5*(wall.port_a.T + wall.port_b.T)` in a component named `wall`. For a conductivity that changes in proportion to the temperature this is exact, in a plane, a tube and a ball. With other laws it is close as long as the change across the wall is small.
- **Sizes and properties are inputs.** They can change during the run, for example a layer that grows.
- **`Contact`** needs `Rc_pp` in m²K/W, for 1 m². `Specified_Resistance` needs `R_val` in K/W, for the whole area.
- **`SemiInfinitePlane`** has the surface at one port. Keep the other port at the temperature that the solid had at the start. The model counts the time from the time 0 of the run. For a step at another time `t_step` set `t = max(0, time - t_step) + 1e-3`. The added millisecond (`t_0` in the default) keeps the first heat flow finite.
- **Several equal walls** side by side: multiply the area, or the length of a `Cylinder`, by their number.

{{figure insulation-loss | Pipe at 500 K in air at 293 K. A `Cylinder` for the insulation and a `Convection` outside, in a row. Insulation also makes the outer surface larger, so a thin layer of a poor insulator around a thin pipe raises the loss.}}

## Example

Steam at 450 K in 10 m of steel pipe with 50 mm of insulation. A contact resistance stands for the gap below the insulation. Copy the model into a new file and run it.

{{code heat-resistances.mo}}

The pipe loses 463.6 W and the insulation is at 304.7 K outside. By hand, the resistances of steel, gap, insulation and air are 0.0002, 0.0011, 0.3122 and 0.0249 K/W, and 156.85 K over their sum of 0.3383 K/W is 463.6 W.
