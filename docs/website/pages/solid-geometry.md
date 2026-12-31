---
title: Geometry of divided solids
class: TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.Cylinder_1D_r
kind: component
summary: These models divide a plane wall, a cylinder or a sphere into volumes. They give the conduction models the size of each volume, the areas of its faces and its lengths. Sizes may differ from volume to volume and may change in time.
limit: "The default is one volume with a size of 1 m, solid and with the full angle. Angles are in radians: a small angle in degrees, such as 3, gives no message."
scope:
  code: Volumes, areas, lengths, closed rings
not_applicable:
  calculation: The sizes are exact formulas. The error of the division into volumes is that of the conduction model.
  validation: The classes contain geometry only. Nothing in them can be measured.
checks:
- kind: code
  what: "Volumes and all face areas of six cylinder shapes, part of a circle with edges at uneven positions; cut faces also for a whole circle"
  reference: "Formulas for rings and sectors, by hand"
  test: TRANSFORMTest.HeatAndMassTransfer.Geometry.FaceAreas_Cylinder
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]"]
  page: geometry-face-areas
- kind: code
  what: "Volumes and all face areas of the six sphere shapes, part of a sphere with edges at uneven positions; cut faces also for a whole circle"
  reference: "Formulas for pieces of a shell, by hand"
  test: TRANSFORMTest.HeatAndMassTransfer.Geometry.FaceAreas_Sphere
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]"]
  page: geometry-face-areas
- kind: code
  what: "Volumes, areas and lengths of `Cylinder_3D` with 3 x 2 x 4 unequal volumes while its height doubles"
  reference: "Formulas, by hand"
  test: TRANSFORMTest.HeatAndMassTransfer.Geometry.Cylinder_3D_Sizes
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]", "unitTests.x[9]"]
  page: geometry-face-areas
- kind: code
  what: "Lengths of the volumes, and side areas, in cylinder shapes while the sector grows"
  reference: "Formulas, by hand"
  test: TRANSFORMTest.HeatAndMassTransfer.Geometry.Distances_Cylinder
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]"]
  page: geometry-face-areas
- kind: code
  what: "Lengths of the volumes in sphere shapes while the sector grows"
  reference: "Formulas, by hand"
  test: TRANSFORMTest.HeatAndMassTransfer.Geometry.Distances_Sphere
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]", "unitTests.x[9]"]
  page: geometry-face-areas
- kind: code
  what: "Side areas of `Plane_1D` and `Plane_2D`"
  reference: "Products of the lengths, by hand"
  test: TRANSFORMTest.HeatAndMassTransfer.Geometry.Plane_SideAreas
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]"]
  page: geometry-face-areas
- kind: code
  what: "Which shapes count as closed around the axis and from pole to pole, with angles of a full circle and 1e-5 rad less"
  reference: "Count, by hand"
  test: TRANSFORMTest.HeatAndMassTransfer.Geometry.ClosedRings
  vars: ["unitTests.x[7]", "unitTests.x[8]", "unitTests.x[9]", "unitTests.x[10]"]
  page: geometry-face-areas
- kind: code
  what: "Temperature difference in rings of 6 to 24 sectors, heated in one and cooled in the opposite one, and the part of the heat that takes each way"
  reference: "Resistances in parallel, by hand"
  test: TRANSFORMTest.HeatAndMassTransfer.Geometry.ClosedRings
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  page: geometry-face-areas
not_covered: |
  - Volumes and cross-sections of `Plane_1D`, `Plane_2D` and `Plane_3D`, which are products of their lengths.
  - The error of conduction near a pole or around a thick ring that is not divided along the radius.
---
## Choosing

| Body | Divided along | Classes |
| --- | --- | --- |
| Plane wall, bar, block | x, y, z | `Plane_1D`, `Plane_2D`, `Plane_3D` |
| Rod, tube, disk, or a sector of one | radius r, angle theta around the axis, length z | `Cylinder_1D_r`, `Cylinder_1D_theta`, `Cylinder_1D_z`, `Cylinder_2D_r_theta`, `Cylinder_2D_r_z`, `Cylinder_2D_theta_z`, `Cylinder_3D` |
| Ball, shell, or a part of one | radius r, angle theta around the axis, angle phi from the pole | `Sphere_1D_r`, `Sphere_1D_theta`, `Sphere_2D_r_theta`, `Sphere_2D_r_phi`, `Sphere_2D_theta_phi`, `Sphere_3D` |

Set the class as `Geometry` in a [conduction model](../../../DiscretizedModels/Conduction_1D.html) of the same number of dimensions. The dimensions of the conduction model are those in the class name, in the same order: with `Cylinder_2D_r_z`, `port_a1` is at the inner radius and `port_a2` at the lower end.

## Equations

A volume of a cylinder lies between the radii $r_a$ and $r_b$, over the angle $\Delta\theta$ and the length $\Delta z$. The middle radius is $r_m$.

| Cylinder | Formula |
| --- | --- |
| Volume | $\frac{1}{2}(r_b^2 - r_a^2)\, \Delta\theta\, \Delta z$ |
| Face at a constant radius | $r\, \Delta\theta\, \Delta z$ |
| Face at a constant angle | $(r_b - r_a)\, \Delta z$ |
| Face at a constant height | $\frac{1}{2}(r_b^2 - r_a^2)\, \Delta\theta$ |
| Length along r, theta and z | $r_b - r_a, \quad r_m \Delta\theta, \quad \Delta z$ |

A volume of a sphere lies between the angles $\varphi_a$ and $\varphi_b$ from the pole, with the middle $\varphi_m$.

| Sphere | Formula |
| --- | --- |
| Volume | $\frac{1}{3}(r_b^3 - r_a^3)\, \Delta\theta\, (\cos\varphi_a - \cos\varphi_b)$ |
| Face at a constant radius | $r^2\, \Delta\theta\, (\cos\varphi_a - \cos\varphi_b)$ |
| Face at a constant theta | $\frac{1}{2}(r_b^2 - r_a^2)\, \Delta\varphi$ |
| Face at a constant phi | $\frac{1}{2}(r_b^2 - r_a^2)\, \Delta\theta\, \sin\varphi$ |
| Length along r, theta and phi | $r_b - r_a, \quad r_m \sin\varphi_m\, \Delta\theta, \quad r_m \Delta\varphi$ |

Volumes and areas in a plane wall are products of the lengths. The conduction model gets the distances between its temperatures from these lengths.

## Assumptions and limits

- **Ways around the axis** are arcs at the middle radius. In a thick ring the inner part is shorter and carries more heat: divide it along the radius too.
- **Volumes next to a pole** of a sphere give a rough value for the heat around the axis. No heat passes a pole. Leave ports at a pole open.
- **Volumes of different cross-section.** The face between two volumes has the area that belongs to the volume with the higher number. A step in the cross-section is not smoothed.
- **Sizes.** The run stops with a message if a volume is negative, for example with an outer radius below the inner one. It also stops if the angle around the axis is larger than a full circle, or the angle from the pole larger than half a circle. A smaller number typed in degrees, such as 3, gives no message.

## Use

### Numbers and ports

{{figure solid-grid | Cross-section with the volumes of `Cylinder_2D_r_theta`. Outer radius 40 mm, length 1 m.}}

- Dimension 1 starts at the inner radius, at the angle 0, at the pole or at the low end. The volume `[1, 1]` is there.
- Equal thickness gives unequal volumes: the outer rings of a rod hold more material than the inner ones, and more power if the heat source is uniform.

### Sizes

- Give the overall size and the number of volumes, for example `r_inner`, `r_outer`, `length_z` and `nR`. All volumes then have the same thickness.
- For volumes of different thickness set the arrays, for example `nR = 4` and `drs = {0.004, 0.003, 0.002, 0.001}` in `Cylinder_1D_r`. In 2-D and 3-D they have one value for every volume. They replace the overall size: with `drs` given, `r_outer` has no effect. `Cylinder_2D_r_z` also takes an inner radius for each height, `rs_inner`. The volumes at each height then reach from there to `r_outer`, unless you give `drs`.
- A solid body has `r_inner = 0`, the default. Use exactly 0, not a small number, and leave the port at the axis open.
- For half a tube set `angle_theta = Modelica.Constants.pi`. By symmetry this can halve the number of volumes.

### Rings

If the angles around the axis add up to a full circle within 10⁻⁶ rad at the start of the run, the ring is closed. Connect its `port_a` with its `port_b`, as in the example below. Without the connection the tube has a slit.

### Side areas

A body that is divided along r still has a surface at its ends. The variables `surfaceAreas_2a` to `surfaceAreas_3b` hold the areas of the sides that are not divided, for a heat loss through `port_external`. `surfaceArea_total` is their sum; it does not contain the end faces of the divided dimension. `Plane_3D`, `Cylinder_3D` and `Sphere_3D` have no such sides.

## Example

A steel tube of 40 mm inside and 48 mm outside diameter gets 100 W along one line and is cooled along the opposite one. The heat runs both ways around. Copy the model into a new file and run it.

{{code solid-geometry.mo}}

After 4000 s the heated sector is 43.2 K above the cooled one. By hand: each step of 11.52 mm through 4 mm of wall has the resistance 0.144 K/W, each way has 6 steps, and half of the heat takes each way: 6 · 0.144 · 50 = 43.2 K. Without the connection of the two ports it is 86.4 K.

## Implementation

- **States.** The formulas are equations, so that a tool can keep the temperature as the state. Write an own geometry in the same way: with an `algorithm` section the start temperatures can be lost without a message.
