---
title: Pipe friction without a volume
class: TRANSFORM.Fluid.FittingsAndResistances.PipeLoss
kind: component
summary: This model calculates the friction, the loss of fittings and the weight of the fluid in a straight pipe with a round or another cross section, without a fluid volume. The class is under construction; any release may change or remove it.
limit: "The whole pipe has the density and the viscosity of the fluid that flows in. Use a pipe with volumes if the fluid is heated on its way, or for a gas with a large pressure drop."
scope:
  code: Friction in five sections, losses of fittings, pipes that rise
  validation: No measurement compared yet
not_applicable:
  calculation: The model has one friction factor for the whole pipe. It is not divided in space.
none:
  validation: No measured pressure drop has been compared yet. The friction factor of the turbulent flow is a fit to a published formula.
checks:
- kind: code
  what: "Laminar pressure drop in a slot of 20 x 2 mm"
  reference: Exact solution of the flow in the section
  test: TRANSFORMTest.Fluid.FittingsAndResistances.PipeLoss_Shapes
  vars: ["unitTests.x[4]"]
  page: fitting-losses
- kind: code
  what: "Laminar pressure drop in a sector of a circle of 60°, forward and backward"
  reference: Exact solution of the flow in the section
  test: TRANSFORMTest.Fluid.FittingsAndResistances.PipeLoss_OtherShapes
  vars: ["unitTests.x[5]"]
  page: fitting-losses
- kind: code
  what: "Laminar pressure drop in an ellipse of 8 x 20 mm and in a section with all sizes and factors given, forward and backward"
  reference: "Exact solution of the flow in the ellipse; for the given section the formula with its given factor"
  test: TRANSFORMTest.Fluid.FittingsAndResistances.PipeLoss_OtherShapes
  vars: ["unitTests.x[6]", "unitTests.x[7]"]
  page: fitting-losses
- kind: code
  what: "Turbulent pressure drop in a round pipe of 20 mm with a correction factor of 2, both directions"
  reference: Twice the friction with the factor of Colebrook, calculated outside Modelica
  test: TRANSFORMTest.Fluid.FittingsAndResistances.PipeLoss_Shapes
  vars: ["unitTests.x[7]"]
  page: fitting-losses
- kind: code
  what: "Turbulent pressure drop in the slot of 20 x 2 mm"
  reference: Friction factor of Colebrook times the factor of the shape from the table
  test: TRANSFORMTest.Fluid.FittingsAndResistances.PipeLoss_Shapes
  vars: ["unitTests.x[6]"]
  page: fitting-losses
- kind: code
  what: "Loss of a fitting with different coefficients for the two directions, water at 1 kg/s through 50 mm"
  reference: "$K\\,\\dot m^2/(2\\rho A^2)$ by hand"
  test: TRANSFORMTest.Fluid.FittingsAndResistances.PipeLoss_MinorLoss
  vars: ["unitTests.x[1]"]
  page: fitting-losses
- kind: code
  what: "Pressure drop and static head of a pipe of 40 mm that rises by 4 m, water of 350 K up and 300 K down"
  reference: "Friction factor of Swamee and Jain, losses of fittings and the weight of the arriving water, by hand"
  test: TRANSFORMTest.Fluid.FittingsAndResistances.StaticHead_Reversal
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: fitting-losses
- kind: code
  what: "Flow in a pipe of 2 mm that rises by 5 m, water of 300 K below water of 350 K: up, at rest and down"
  reference: "The same equations by hand; no flow between the two static heads"
  test: TRANSFORMTest.Fluid.FittingsAndResistances.StaticHead_ZeroFlow
  vars: ["unitTests.x[4]"]
  unit: g/s
  page: fitting-losses
- kind: code
  what: "The same in a pipe of 500 mm, 415 kg/s up, at rest and 520 kg/s down"
  reference: "The same"
  test: TRANSFORMTest.Fluid.FittingsAndResistances.StaticHead_ZeroFlow
  vars: ["unitTests.x[5]"]
  unit: kg/s
  page: fitting-losses
- kind: code
  what: "Flow with the denser water on top, up in a pipe of 1 m and down in one of 40 mm, and flow in both directions over a height of 3 m without a length"
  reference: "The same equations by hand"
  test: TRANSFORMTest.Fluid.FittingsAndResistances.StaticHead_WarmBelow
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: fitting-losses
not_covered: |
  - Measurements of a pressure drop.
  - The turbulent factors of the shapes: they come from one handbook table without a second source.
  - The denser fluid on top with a pressure difference between the two static heads.
  - The flow between laminar and turbulent, two-phase flow, and gas with a large pressure drop.
references:
- {key: Swamee1976, text: "P. K. Swamee, A. K. Jain. *Explicit equations for pipe-flow problems.* Journal of the Hydraulics Division, ASCE 102(5), 657-664, 1976."}
- {key: Idelchik2007, text: "I. E. Idelchik, A. S. Ginevskiy. *Handbook of Hydraulic Resistance.* Begell House, 2007. Diagrams 2.6 and 2.8."}
---
## Equations

The pressure at `port_a` minus that at `port_b` is

$$\Delta p = \Delta p_f + \Delta p_K + \rho\, g_n\, \Delta z$$

Friction, with the mass flow $\dot m$, the length $L$ (`dlength`), the flow area $A$ and the hydraulic diameter $D = 4A/P$ from the wetted perimeter $P$:

$$\Delta p_f = c\, k\, f\, \frac{L}{D}\, \frac{\dot m\, |\dot m|}{2\, \rho\, A^2}, \qquad Re = \frac{|\dot m|\, D}{A\, \mu}$$

- $f$ is the friction factor of a round pipe: $64/Re$ below `Re_lam` and the equation of [Swamee1976] above `Re_turb`. Between them, the laminar and the turbulent friction, each with its own $k$ and $c$, pass smoothly from one to the other.
- $k$ corrects for the shape of the section, with one value for laminar and one for turbulent flow. It is 1 for a round pipe.
- $c$ is your own correction factor `CFs`, also with a laminar and a turbulent value.
- $\rho$ and $\mu$ are density and viscosity of the fluid that flows in.

Loss of fittings, with `K_ab` for flow from `port_a` to `port_b` and `K_ba` for flow back:

$$\Delta p_K = \pm K\, \frac{\dot m^2}{2\, \rho\, A^2}$$

The last term is the static head of the fluid in the pipe, with gravity $g_n$ and the height $\Delta z$ of `port_b` above `port_a`.

## Assumptions and limits

- **Denser fluid on top.** A pressure difference between the static heads of the two fluids can then drive a flow in either direction. The solver finds one of the two, or almost no flow, depending on the start. In a real pipe both can flow at the same time, one beside the other; the model does not know that.
- **Developed flow.** The larger friction near the entrance is not included.
- **Constant properties along the pipe.** A change of density on the way, by heat or by the pressure drop, is not seen.
- **No heat.** The fluid passes with the same enthalpy.

## Use

- **Height.** Give the angle or the height change `dheight` in `Geometry`. The default is a level pipe. Leave out an [elevation change](ElevationChange.html) for the same height, or the weight counts twice.
- **Another class.** The [pipe](../Pipes/GenericPipe_MultiTransferSurface.html) divides the path into volumes and is not under construction.
- **Shape.** Choose `Geometry`, and give its sizes there: circle, ring, rectangle, triangle, trapezoid, ellipse, sector of a circle, or a section with all values given (`Generic`). For `Generic`, enter `dimension` = 4 `crossArea`/`perimeter` yourself. The factors of the rectangle and the triangle are those of [Idelchik2007].
- **Length.** The default of `dlength` is 1 m and that of the diameter 10 mm. Set both.
- **Roughness** is part of the geometry too. Its default is 0.025 mm.

## Example

Oil flows at 0.5 kg/s through a level tube of 25 mm and 3 m. The coefficients of the two fittings at its ends, 0.5 and 1.0, add up to 1.5.

{{code pipe-loss.mo}}

The friction takes 1690 Pa and the fittings 780 Pa, together 2470 Pa, at a Reynolds number of 24 800.

## Implementation

- **At rest.** Friction is calculated with $f\,Re^2$, which has a value at zero flow.
- **Reversal.** The sign of the losses changes without an event. With the lighter fluid on top, the density goes over from one fluid to the other near zero flow, below `m_flow_blend`. That is about 0.3 % of the flow whose losses equal the difference between the two static heads, plus 0.001 kg/s for each m² of flow area.
