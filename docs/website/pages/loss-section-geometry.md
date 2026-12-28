---
title: Section of a pipe with friction only
class: TRANSFORM.Fluid.ClosureRelations.Geometry.Models.PipeLossResistance.Circle
kind: component
summary: These parameter sets give the pressure loss model `PipeLoss` its cross section. For rectangles, trapezoids, ellipses, ring gaps, triangles and sectors of a circle they also give the factors by which friction differs from that in a round pipe.
limit: The turbulent factors depend on the shape only, not on the Reynolds number. For a trapezoid with flat sides the laminar factor is too high.
scope:
  code: Laminar factors of six shapes, turbulent pressure loss of a slot
  validation: Does not apply to a shape
not_applicable:
  calculation: The factors are formulas and tables. Nothing is divided in space or time.
none:
  validation: The tables of the source rest on theory and measurements [Idelchik2007]. No measurement has been compared here.
checks:
- kind: code
  what: "Laminar factor of a rectangle, 2 by 1"
  reference: Exact solution for laminar flow
  test: TRANSFORMTest.Fluid.FittingsAndResistances.PipeLoss_Shapes
  vars: ["unitTests.x[1]"]
  page: fitting-losses
- kind: code
  what: "Laminar factor of a flat triangle, with `beta` = 88°"
  reference: Numerical solution for laminar flow, finite elements outside Modelica
  test: TRANSFORMTest.Fluid.FittingsAndResistances.PipeLoss_Shapes
  vars: ["unitTests.x[3]"]
  page: fitting-losses
- kind: code
  what: "Laminar factor of a trapezoid, 40 and 50 mm wide and 10 mm high"
  reference: Numerical solution for laminar flow, finite elements outside Modelica
  test: TRANSFORMTest.Fluid.FittingsAndResistances.PipeLoss_Shapes
  vars: ["unitTests.x[2]"]
  page: fitting-losses
- kind: code
  what: "Laminar factor of a sector of a circle"
  reference: Exact solution for laminar flow
  test: TRANSFORMTest.Fluid.FittingsAndResistances.PipeLoss_OtherShapes
  vars: ["unitTests.x[1]"]
  page: fitting-losses
- kind: code
  what: "Laminar factor and pressure loss of an ellipse"
  reference: Exact solution for laminar flow
  test: TRANSFORMTest.Fluid.FittingsAndResistances.PipeLoss_OtherShapes
  vars: ["unitTests.x[3]", "unitTests.x[6]"]
  page: fitting-losses
- kind: code
  what: "Laminar factor of a ring gap, diameter ratio from 0.001 to 0.79"
  reference: Exact solution for laminar flow [Shah1971]
  test: TRANSFORMTest.Fluid.FittingsAndResistances.PipeSections_Factors
  vars: ["unitTests.x[1]"]
  page: fitting-losses
- kind: code
  what: "Laminar and turbulent factor of a ring gap with diameters of 12 and 30 mm, the inner wall 7 mm off center to either side and 3.5 mm to one side"
  reference: Exact laminar factor and the corrections of the source [Idelchik2007], by hand
  test: TRANSFORMTest.Fluid.FittingsAndResistances.Annulus_OffCenter
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: fitting-losses
- kind: code
  what: "Trapezoid: perimeter without given angles, and hydraulic diameter with one given angle"
  reference: Sides of the section, by hand
  test: TRANSFORMTest.Fluid.FittingsAndResistances.PipeSections_Factors
  vars: ["unitTests.x[4]", "unitTests.x[5]"]
  page: fitting-losses
- kind: code
  what: "Turbulent factor of a triangle and of a sector of a circle, half angles of 80° and 90°"
  reference: "Value read from the curve of the source [Idelchik2007]"
  test: TRANSFORMTest.Fluid.FittingsAndResistances.PipeSections_Factors
  vars: ["unitTests.x[2]", "unitTests.x[3]"]
  page: fitting-losses
- kind: code
  what: "Laminar factor of a ring gap with diameters of 10 and 20 mm, the inner wall halfway off center"
  reference: Numerical solution for laminar flow, finite elements outside Modelica
  test: TRANSFORMTest.Fluid.FittingsAndResistances.PipeLoss_Shapes
  vars: ["unitTests.x[8]"]
  page: fitting-losses
- kind: code
  what: "Turbulent pressure loss of a slot"
  reference: Colebrook equation with the factor of the table [Idelchik2007]
  test: TRANSFORMTest.Fluid.FittingsAndResistances.PipeLoss_Shapes
  vars: ["unitTests.x[6]"]
  page: fitting-losses
not_covered: |
  - The laminar factor of a ring gap whose inner wall is below one tenth of the outer one in diameter and lies off center.
  - The turbulent factors against a second source. Their checks use the same source.
  - Measurements of any of the shapes.
references:
- {key: Idelchik2007, text: "I. E. Idelchik, A. S. Ginevskii. *Handbook of Hydraulic Resistance.* Begell House, 2007. Diagrams 2.6 to 2.8."}
- {key: Shah1971, text: "R. K. Shah, A. L. London. *Laminar flow forced convection heat transfer and flow friction in straight and curved ducts.* 1971. Equation 187."}
---
## Choosing

| Section | Class |
| --- | --- |
| Round, or treated as round | `Circle`, the default |
| Rectangle | `Rectangle` |
| Trapezoid | `Trapezoid` |
| Ellipse | `Ellipse` |
| Gap between two round walls, also off center | `Annulus` |
| Triangle with two equal sides | `Triangle` |
| Sector of a circle | `CircleSector` |
| Any other, with factors of your own | `Generic` |

These shapes are for `PipeLoss`, a pressure loss without a fluid volume, which is under construction. A pipe with volumes takes other shapes: see [shape of a pipe](../DistributedVolume_1D/StraightPipe.html).

## Equations

Each shape gives its flow area $A$, wetted perimeter $P$ and hydraulic diameter $D_h = 4A/P$. The friction factor is that of a round pipe with the diameter $D_h$ times a factor, one for laminar and one for turbulent flow: `ks[1]` and `ks[2]`.

| Shape | Laminar factor | Turbulent factor |
| --- | --- | --- |
| `Rectangle` | Table over the short side divided by the long one: 0.89 to 1.5 | Table: 1 to 1.1 |
| `Trapezoid` | As a rectangle with the mean width and the same height | The same |
| `Ellipse` | $D_h^2/8\, (1/a_0^2 + 1/b_0^2)$, exact | 1 |
| `Annulus` | $(1 - \kappa)^2 / (1 + \kappa^2 + (1 - \kappa^2)/\ln\kappa)$ with $\kappa = d_0/d_1$, exact [Shah1971]: 1 to 1.5. Divided by $1 + B \bar{e}^2$ | $1.066 - 0.057\, (d_0/d_1 - 1)^2$, times $1 - 0.9\, (1 - \frac{2}{3} \bar{e})\, \bar{e}^2$ |
| `Triangle`, `CircleSector` | Tables over the half angle: 0.75 to 0.83, 0.75 to 1 | One table for both: 0.75 to 1 |
| `Circle`, `Generic` | `k_lam`, 1 by default | `k_turb`, 1 by default |

$\bar{e}$ is the distance between the centers of the two walls, divided by the mean gap: 0 for a gap that is even all around, 1 where the walls touch. $B$ is a table over $d_0/d_1$ from 0 to 1.48. All tables are those of [Idelchik2007], with straight lines between the points.

## Assumptions and limits

- **Trapezoid:** the flatter the sides, the more the laminar factor is too high: by 13 % for a section about twice as wide as high, and by half for sides that slope by 11°. Give a factor of your own with `Generic` there.
- **Sector:** the table ends at the half circle. A larger sector takes the factors of the half circle, without a message.
- **Ring gap off center, turbulent:** the correction for the distance of the centers does not depend on `d0/d1`. With an inner wall of small diameter, such as a wire, which hardly disturbs the flow, it is too low by up to 30 %.
- The flow is developed: no allowance is made for the entrance of the pipe.

## Use

{{figure loss-sections | The sizes of the sections and the two factors, from the equations and tables of the classes. The gap of the annulus is even all around.}}

- **Ellipse:** `a0` and `b0` are **half** the axes. Either may be the longer one. The sides of a rectangle, too, may be given in either order.
- **Triangle:** `beta` is **half** the angle between the equal sides. In `CircleSector`, `theta` is the whole angle.
- **Trapezoid:** `theta1` and `theta2` are the angles at the long side `a2`. Leave them out for a section with equal sides. With `theta1` alone, `theta2` follows from `a1`, `a2` and `h`. A warning says so if both are given and do not fit the other sizes.
- **Annulus:** `d0` and `d1` are the diameters of the inner and the outer wall. The run stops with a message if `d0` is not smaller than `d1`. Give the distance of the centers as `e_abs`, or with `use_e_abs = false` as the share `e_rel`. It also stops if `e_abs` is larger than the mean gap, $(d_1 - d_0)/2$, where the walls would cut each other.
- **Circle with an area and a perimeter:** set `use_Dimension = false`. Both factors stay 1 unless you give them.
- **Generic:** give `dimension`, `crossArea` and `perimeter`. Calculate `dimension` as $4A/P$ yourself: it is 10 mm by default and goes into the friction. With `dimension` and `perimeter` alone the area is that of a circle, and a warning says so.
- `dlength` is the length, `angle` or `dheight` the rise from `port_a` to `port_b`, and `roughness` 0.025 mm by default. The rise adds the weight of the fluid to the pressure difference.

## Example

A heat transfer oil at 95 °C flows with 0.01 kg/s through a slot of 30 by 3 mm. Behind it, the same flow passes a pipe that has the same area and perimeter and is treated as round.

{{code loss-section-geometry.mo}}

Both have a hydraulic diameter of 5.45 mm and a Reynolds number of 590. The slot loses 330 Pa, the pipe treated as round 246 Pa. The ratio is 1.34, the laminar factor of the slot. By hand, $\Delta p = \frac{64}{Re} \frac{L}{D_h} \frac{\rho v^2}{2}$ gives 246.3 Pa for the round pipe.
