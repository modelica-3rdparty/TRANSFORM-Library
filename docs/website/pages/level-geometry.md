---
title: Shape of a vessel with a level
class: TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder
kind: component
summary: These parameter sets describe a closed vessel that holds liquid below vapor. It is a cylinder with flat ends, upright or lying, or for the liquid alone also with round ends or any shape from a table. From the volume of the liquid they find the level and the areas that liquid, vapor and wall share.
limit: The level is that of a calm, flat surface. Bubbles in the liquid do not raise it.
scope:
  code: Level, areas and wall volume, upright and lying
  validation: Does not apply, the shape is given
not_applicable:
  calculation: The level follows from an equation. Nothing is divided in space or time.
none:
  validation: A shape has no measurement of its own.
checks:
- kind: code
  what: "Upright vessel that fills: level and wetted wall"
  reference: Hand calculation
  test: TRANSFORMTest.Fluid.Volumes.Geometry_CylinderVessels
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: vessel-shapes
- kind: code
  what: "Lying vessel that fills: level, wetted wall and liquid surface"
  reference: Segment of a circle, solved for the level outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.Geometry_CylinderVessels
  vars: ["unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]"]
  page: vessel-shapes
- kind: code
  what: "Outer surface and volume of the wall"
  reference: Hand calculation
  test: TRANSFORMTest.Fluid.Volumes.Geometry_CylinderVessels
  vars: ["unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]"]
  page: vessel-shapes
- kind: code
  what: "Sphere, upright cylinder with hemispheres, lying cylinder, and a cone below a cylinder from the table: level while they fill"
  reference: Cross-section integrated over the height and solved for the level outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.Tank_Shapes
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]"]
  page: vessel-shapes
- kind: code
  what: "The same: wetted wall of the table shape, and liquid surface of the cylinder with hemispheres"
  reference: Integral over the height, outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.Tank_Shapes
  vars: ["unitTests.x[5]", "unitTests.x[6]"]
  page: vessel-shapes
- kind: code
  what: "Lying vessel with tubes inside: level, wetted wall and liquid surface, volume of the vapor that belongs to `level_start`, outer area of the tubes"
  reference: Segment of a circle, solved for the level outside Modelica, and hand calculation
  test: TRANSFORMTest.Fluid.Volumes.Geometry_Cylinders
  vars: ["unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]", "unitTests.x[9]"]
  page: vessel-shapes
- kind: code
  what: "Inner area of the tubes in a vessel"
  reference: Hand calculation
  test: TRANSFORMTest.Fluid.Volumes.Geometry_CylinderVessels
  vars: ["unitTests.x[9]"]
  page: vessel-shapes
- kind: code
  what: "`level_meas_percentage` from 5 to 95 % of the volume: upright vessel with `level_0` at a quarter of the height, and lying vessel with a lower limit above the bottom"
  reference: Filled height by hand, and segment of a circle solved outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.Vessels_AreasAndLevels
  result: "Within 10<sup>−5</sup> of the value"
  page: vessel-shapes
not_covered: |
  - The stops at an empty and at a full vessel.
  - Wall volume and outer surface of the shapes with round ends and from a table.
references: []
---
## Choosing

| Vessel | Class |
| --- | --- |
| Liquid and vapor below and above a level, as in `BoilerDrum` and `Deaerator` | `TwoVolume_withLevel.Cylinder` |
| The same with straight tubes inside, as in `Condenser` | `Cylinder_wInternalPipe` |
| The liquid alone, as in `Tank` or a model of your own | `Volume_withLevel.Cylinder` |
| The same with a hemisphere at each end, upright, or a sphere | `Cylinder_hemisphericalHeads` |
| The same for any other shape | `AreaTable` |
| Base for a shape of your own | `GenericVolume` of either package; with internals also `PartialWithInternals` and `PartialInternal` |

## Equations

The vessel model gives the liquid volume $V_l$. An upright cylinder of the inner radius $r$ (`r_inner`) then has the level

$$z = \frac{V_l}{\pi r^2}$$

For a lying cylinder of the length $L$ the level follows from the segment of a circle:

$$V_l = L \left[ r^2 \arccos\frac{r - z}{r} - (r - z) \sqrt{z\, (2r - z)} \right]$$

| Area | Upright | Lying |
| --- | --- | --- |
| Surface of the liquid | $\pi r^2$ | $2 L \sqrt{z\, (2r - z)}$ |
| Wall below the level, with the ends | $2 \pi r z + \pi r^2$ | $2 r L \arccos\frac{r - z}{r} + 2 V_l/L$ |

`Cylinder_hemisphericalHeads` has a lower and an upper hemisphere of the radius $r$ and a straight part between them. Below $z = r$ and in the upper hemisphere, with the depth $s$ from its base,

$$V_l = \pi z^2 \left(r - \frac{z}{3}\right), \qquad V_l = V_{below} + \pi s \left(r^2 - \frac{s^2}{3}\right)$$

The wall below the level is $2 \pi r z$ at every height. `AreaTable` takes the cross-section as linear between the heights you give, and integrates it exactly. Its wall has the slant surface of a round vessel with this cross-section.

The wall above the level is the rest of the inner surface. `level` is $z$, counted from the bottom. `level_meas` is counted from `level_0`:

$$level\_meas = level - level\_0$$

## Assumptions and limits

- **Flat ends,** except in the two shapes named above. A vessel with dished ends holds more than the cylinder. A longer cylinder can have the right volume, but the level and the wetted wall are then wrong where the liquid stands in the ends.
- **Empty or full:** the run stops with a message when there is more liquid than the vessel holds, and when the level falls below the bottom, in a lying vessel as soon as it reaches it.
- **Tubes inside** take room from the vapor. When liquid and tubes together fill the vessel, a vessel that uses the vapor space stops the run (`BoilerDrum`, and the condensers and the deaerator with `use_VaporMass = true`); the others give a warning. Tubes that alone need more than the vessel always stop the run. Tubes do not change the level. It is right as long as the liquid stays below them. `V_vapor` is the space that is left for the vapor.
- **Level of liquid without bubbles.** The volume of vapor bubbles below the surface is not part of the level.

## Use

{{figure vessel-level | The two orientations with their sizes. The dashed line is `level_0`, at half the height. The wall is drawn thicker than it is.}}

- **Set `length`:** its default is 0. `r_inner` is 1 m by default. The length is the height of an upright vessel.
- **`orientation`** is `"Vertical"` or `"Horizontal"`.
- **`level_start` of the vessel model** is counted from the bottom, like `level`. Its default is `level_0`: set it if you change `level_0`. `Tank` has no default, give it always. The vessel begins there with `energyDynamics = FixedInitial`, in `BoilerDrum` and `Tank` with `massDynamics = FixedInitial`. With the default, `DynamicFreeInitial`, it is a start value that the tool may change. `level_meas` is zero in a cylinder that is half full, unless `level_0` is set. In `Cylinder_hemisphericalHeads` and `AreaTable` `level_0` is 0, so `level_meas` equals `level`.
- **Signal for a controller:** `level_meas_percentage` runs from 0 % at `level_meas_min` to 100 % at `level_meas_max`. By default these are the bottom and the top of the vessel. Give other limits as values of `level_meas`, counted from `level_0`. They change only this value, not where the run stops, and beyond them it goes below 0 % or above 100 %. In a lying vessel this is not the share of the volume: at a quarter of the height it reads 25 %, with 19.6 % of the volume filled.
- **Wall:** `th_wall` is 0 by default, so the wall stores no heat. The flat ends have the same thickness.
- **Areas for heat transfer** follow from the level: in a lying vessel the surface of the liquid is largest at half height, and shrinks to nothing at the bottom and the top.

## Example

A lying vessel of 2 m diameter and 5 m length is filled at 5 kg/s with water at its boiling point, at 2 bar. The level begins at 0.5 m.

{{code level-geometry.mo}}

After 20 minutes the level is 1.159 m, and `level_meas` 0.159 m. The surface of the liquid has grown from 8.66 m² to 9.87 m². By hand, the 6000 kg of added water take 6.36 m³, which raises the volume from 3.07 m³ to 9.43 m³; the segment of a circle with this area is 1.159 m high.
