---
title: Free convection at surfaces and in gas layers
class: TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.FreeConvection
kind: component
summary: These models give the heat that passes between a surface and a fluid, or between two surfaces, when only the temperature difference moves the fluid. Use them for a hot wall in still air, a gas space above a pool or the gap between two plates.
limit: Each correlation holds for one shape in a fluid without forced flow. There is no message outside its range. In a gas, radiation often passes more heat than the convection and needs a model of its own.
scope:
  code: Ra 10 to 8e8, gas and water; two textbook examples
not_applicable:
  calculation: Each surface is one formula. Dividing a surface into segments changes the result, because the size of the surface is part of the formula.
none:
  validation: No measurement has been compared with these classes. The correlations are fits to measurements by their authors.
checks:
- kind: code
  what: "Nusselt numbers of a vertical plate, a horizontal cylinder and a sphere in a gas, for Rayleigh numbers from 10 to 8e8 (logarithm)"
  reference: "Python package `ht` (plate and cylinder) and the equation of the source (sphere), outside Modelica"
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.FreeConvection_Functions
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  unit: " "
  page: free-convection
- kind: code
  what: "Nusselt numbers of a horizontal plate in water, hot side up and hot side down (logarithm)"
  reference: "Equation (8.35) and those around it in [Lienhard2020] and the Python package `ht`, outside Modelica"
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.FreeConvection_Functions
  vars: ["unitTests.x[4]", "unitTests.x[5]"]
  unit: " "
  page: free-convection
- kind: code
  what: "Nusselt numbers of a horizontal layer of a gas and of water, and of vertical layers of a gas 20 and 5 times as high as thick"
  reference: "Python package `ht` and the equations of [ISO15099], outside Modelica"
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.FreeConvection_Functions
  vars: ["unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]", "unitTests.x[9]"]
  page: free-convection
- kind: code
  what: "Heat from a glass door and a steam pipe in air, `FreeConvection`"
  reference: "Correlations with the properties of CoolProp, outside Modelica. The start is that of examples 9.2 and 9.4 of [Incropera2007]"
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.FreeConvection_Surfaces
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: free-convection
- kind: code
  what: "Heat between argon and a surface that faces up, one that faces down and a sphere, each warmer and colder than the gas in turn, `FreeConvection`"
  reference: Correlations with the properties of CoolProp, outside Modelica
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.FreeConvection_Surfaces
  vars: ["unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]"]
  page: free-convection
- kind: code
  what: "Heat between water of 0.5 °C, which is lighter where it is colder, and a surface that faces up"
  reference: Correlations with the properties of CoolProp, outside Modelica
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.FreeConvection_Surfaces
  vars: ["unitTests.x[6]"]
  page: free-convection
- kind: code
  what: "Heat through a horizontal and a vertical layer of argon of 50 mm, one of 4 mm and a vertical one of 0.25 m height, with either side the warmer one, and temperature difference for a given heat flow, `GasLayer`"
  reference: Correlations with the properties of CoolProp, outside Modelica
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.GasLayer_Orientations
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]"]
  page: free-convection
not_covered: |
  - A measurement of a whole gas space with several surfaces.
  - Liquid metals: the Prandtl number of the checks is 0.67 to 13.
references:
- {key: Churchill1975a, text: "S. W. Churchill, H. H. S. Chu. *Correlating Equations for Laminar and Turbulent Free Convection from a Vertical Plate.* International Journal of Heat and Mass Transfer 18 (11), 1975, 1323-1329."}
- {key: Churchill1975b, text: "S. W. Churchill, H. H. S. Chu. *Correlating Equations for Laminar and Turbulent Free Convection from a Horizontal Cylinder.* International Journal of Heat and Mass Transfer 18 (9), 1975, 1049-1053."}
- {key: Churchill1983, text: "S. W. Churchill. *Free Convection around Immersed Bodies.* In: Heat Exchanger Design Handbook, section 2.5.7. Hemisphere, 1983."}
- {key: Raithby1998, text: "G. D. Raithby, K. G. T. Hollands. *Natural Convection.* In: Handbook of Heat Transfer, 3rd edition, chapter 4. McGraw-Hill, 1998."}
- {key: Lienhard2020, text: "J. H. Lienhard IV, J. H. Lienhard V. *A Heat Transfer Textbook*, 5th edition, 2020. Chapter 8."}
- {key: Hollands1975, text: "K. G. T. Hollands, G. D. Raithby, L. Konicek. *Correlation Equations for Free Convection Heat Transfer in Horizontal Layers of Air and Water.* International Journal of Heat and Mass Transfer 18 (7-8), 1975, 879-884."}
- {key: Wright1996, text: "J. L. Wright. *A Correlation to Quantify Convective Heat Transfer Between Vertical Window Glazings.* ASHRAE Transactions 102 (1), 1996, 940-946."}
- {key: ISO15099, text: "ISO 15099:2003. *Thermal Performance of Windows, Doors and Shading Devices - Detailed Calculations.* Section 5.3.3."}
- {key: Incropera2007, text: "F. P. Incropera, D. P. DeWitt, T. L. Bergman, A. S. Lavine. *Fundamentals of Heat and Mass Transfer*, 6th edition, 2007. Chapter 9."}
---
## Choosing

| Case | Class | Setting | Function for your own model |
| --- | --- | --- | --- |
| Vertical wall or the side of a wide vertical cylinder | `FreeConvection` in a [convection resistance](../../../Resistances/Heat/Convection.html) | `surface = Vertical` | `Nu_ChurchillChu_VerticalPlate` |
| Surface of a pool, floor, top of a plate | the same | `HorizontalFacingUp` | `Nu_RaithbyHollands_HorizontalPlate_Unstable` if it is warmer than the fluid, else `Nu_RaithbyHollands_HorizontalPlate_Stable` |
| Ceiling, roof, bottom of a plate | the same | `HorizontalFacingDown` | The same two, the other way round |
| Horizontal pipe, from outside | the same | `HorizontalCylinder` | `Nu_ChurchillChu_HorizontalCylinder` |
| Sphere, from outside | the same | `Sphere` | `Nu_Churchill_Sphere` |
| Narrow gas gap between two surfaces | [`GasLayer`](../../../Resistances/Heat/GasLayer.html) | `isHorizontal` | `Nu_Hollands_HorizontalLayer`, `Nu_Wright_VerticalLayer` |

The functions are in `Functions.SinglePhase.FreeConvection`. With a forced flow, use [another correlation](Nus_SinglePhase_2Region.html) unless $Gr/Re^2$ is much above 1.

## Equations

$$Ra = Gr\, Pr, \qquad Gr = \frac{g\, \beta\, |T_{wall} - T_{fluid}|\, L^3 \rho^2}{\mu^2}, \qquad \alpha = Nu\, \frac{\lambda}{L}$$

$Ra$ is the Rayleigh number, $Gr$ the Grashof number, $Pr$ the Prandtl number, $g$ gravity, $L$ the size of the surface (`dimension`) and $\alpha$ the heat transfer coefficient. The expansion coefficient $\beta$, the density $\rho$, the viscosity $\mu$ and the conductivity $\lambda$ belong to the mean of the temperatures of surface and fluid.

| Function | Size $L$ | Average Nusselt number |
| --- | --- | --- |
| `Nu_ChurchillChu_VerticalPlate` [Churchill1975a] | Height | $\left(0.825 + \dfrac{0.387\, Ra^{1/6}}{[1 + (0.492/Pr)^{9/16}]^{8/27}}\right)^2$ |
| `Nu_ChurchillChu_HorizontalCylinder` [Churchill1975b] | Diameter | $\left(0.60 + \dfrac{0.387\, Ra^{1/6}}{[1 + (0.559/Pr)^{9/16}]^{8/27}}\right)^2$ |
| `Nu_Churchill_Sphere` [Churchill1983] | Diameter | $2 + \dfrac{0.589\, Ra^{1/4}}{[1 + (0.469/Pr)^{9/16}]^{4/9}}$ |
| `Nu_RaithbyHollands_HorizontalPlate_Unstable` [Raithby1998] | Area over perimeter | $(Nu_l^{10} + Nu_t^{10})^{1/10}$ |
| `Nu_RaithbyHollands_HorizontalPlate_Stable` [Raithby1998] | Area over perimeter | $\dfrac{2.5}{\ln(1 + 2.5/Nu_s)}$ |

A hot plate that faces up and a cold one that faces down set the fluid in motion (unstable). In water below 4 °C it is the other way round, because there the colder water is the lighter one. The other two hold it in layers (stable):

$$Nu_l = \frac{1.4}{\ln(1 + 1.4/Nu_c)}, \qquad Nu_c = \frac{0.560\, Ra^{1/4}}{[1 + (0.492/Pr)^{9/16}]^{4/9}}, \qquad Nu_t = 0.14\, Ra^{1/3}\, \frac{1 + 0.0107\, Pr}{1 + 0.01\, Pr}$$

$$Nu_s = \frac{0.527\, Ra^{1/5}}{[1 + (1.9/Pr)^{9/10}]^{2/9}}$$

### Layer between two surfaces

`GasLayer` has the resistance $R = L/(Nu\, \lambda\, A)$ with the thickness $L$ and the area $A$. $Nu = 1$ is conduction alone. A horizontal layer that is warmer below follows [Hollands1975]; one that is warmer above is at rest:

$$Nu = 1 + \left[1 - \frac{1708}{Ra}\right]^+ \left(k_1 + 2\, r^{1 - \ln r}\right) + \left[\left(\frac{Ra}{5830}\right)^{1/3} - 1\right]^+$$

$$k_1 = \frac{1.44}{1 + 0.018/Pr + 0.00136/Pr^2}, \qquad r = \frac{Ra^{1/3}}{75\, e^{1.5/\sqrt{Pr}}}$$

$[\;]^+$ is 0 where the content is negative. A vertical layer of the height $H$ has the larger one of two values [Wright1996] [ISO15099], $0.242\, (Ra\, L/H)^{0.272}$ and

$$Nu = \begin{cases} 1 + 1.7597 \cdot 10^{-10}\, Ra^{2.2985} & Ra \le 10^4 \\ 0.028308\, Ra^{0.4134} & 10^4 < Ra \le 5 \cdot 10^4 \\ 0.067320\, Ra^{1/3} & Ra > 5 \cdot 10^4 \end{cases}$$

The factors of the second and third law are 0.028154 and 0.0673838 in the source. There the laws leave steps of 0.6 % where they meet, and a given heat flow in such a step has no solution.

## Assumptions and limits

- **One surface, one temperature.** The Nusselt number is the average over the whole surface.
- **Do not divide a surface.** `dimensions` is the size of the whole surface. Three segments of 1 m are not one wall of 3 m.
- **Fluid on all sides.** The correlations for a surface expect a fluid that is large and free at the edges. Between close walls the real heat flow is smaller, above all below a hot plate.
- **Ranges.** Vertical plate and cylinder: $Ra$ up to 1e12. Sphere: up to 1e11 and $Pr$ above 0.7. Horizontal plate: 1 to 2e11 unstable, 1e3 to 1e10 stable. Vertical layer: gases, height 5 to 110 times the thickness, $Ra$ up to 1e7.
- **Small temperature differences.** Below `dT_small` = 0.01 K the coefficient levels out. Around equal temperatures a horizontal surface goes from one correlation to the other within this width.
- **The medium** needs its isobaric expansion coefficient. Air, the ideal gases, water and the linear liquids of the library have it. A medium with a constant density, such as `ConstantPropertyLiquidWater`, has the value 0: almost no heat passes, without a message. Table-based media, such as the heat transfer oils, stop with a message about the function `isobaricExpansionCoefficient`.
- **Water near 4 °C** is heaviest there, and the correlations do not hold where surface and fluid lie on both sides of it.
- **No storage** of heat in the film or in the layer.

## Use

- **State of the fluid.** For a gas space take the state of its volume: `states = {gas.medium.state}`. The pressure counts: at a surface, twice the pressure of a gas gives up to 1.6 times the coefficient.
- **A gas space with several surfaces.** Use one volume and a `ConvectionMedia` for each surface, all connected to the heat port of the volume. `TRANSFORM.HeatAndMassTransfer.Examples.PoolBelowCoverGas` shows this for a sodium pool below argon with a roof of two plates.
- **Radiation** goes beside it: connect [`Radiation`](../../../Resistances/Heat/Radiation.html) between the surfaces that see each other, not to the gas.
- **Direction of a layer.** In a horizontal `GasLayer`, `port_a` is the lower surface.
- **Round gaps.** A gap between two cylinders counts as flat when it is thin against the diameter. Give the mean of both areas.

## Example

The glass door of a fireplace is 0.71 m high and 1.02 m wide and has 232 °C, the room 23 °C [Incropera2007]. Copy the model into a new file and run it.

{{code free-convection.mo}}

The door gives 1056.7 W to the air; the textbook has 1060 W. By hand, at the mean temperature of 400.5 K: the Rayleigh number is 1.877·10⁹ and the Prandtl number 0.705, which gives a Nusselt number of 149.2 and a coefficient of 6.98 W/(m² K). Times 0.7242 m² and 209 K this is 1056.7 W.

The door also radiates to the room: 2360 W with an emissivity of 1, more than twice as much.
