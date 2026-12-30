---
title: Friction factors of pipes and ducts
class: TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.fRe2_SinglePhase_2Region
kind: correlation
summary: These functions calculate the friction factor of developed flow in a pipe from the Reynolds number. One covers laminar and turbulent flow in a round pipe, two are for turbulent flow alone, and two for laminar flow, also in ducts that are not round. The result is the friction factor times the square of the Reynolds number, so that the pressure loss can be calculated down to zero flow.
limit: Between laminar and turbulent flow the result is only a smooth join, not a prediction.
scope:
  code: Serghides against Colebrook, laminar flow in three shapes of duct
  validation: No measurement compared yet beyond those behind the formulas
not_applicable:
  calculation: The functions evaluate formulas. Nothing is divided in space or time.
none:
  validation: No measured friction has been compared yet. If the friction of your pipe is known from a test, compare it, because the roughness of a used pipe is rarely known.
checks:
- kind: code
  what: "Turbulent friction factor by `fRe2_Turbulent_Local_Developed_Serghides`, relative roughness of 0, 0.0001 and 0.01, Reynolds numbers from 10 000 to 10 000 000"
  reference: Equation of Colebrook, solved by iteration outside Modelica [Colebrook1939]
  test: TRANSFORMTest.Fluid.ClosureRelations.Friction_Serghides
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: pipe-flow-models
- kind: code
  what: "Laminar friction factor times Reynolds number of rectangles and ellipses, sides or axes from 1:1 to 1:8"
  reference: "Exact laminar flow: Fourier series and elliptic integral"
  test: TRANSFORMTest.Fluid.ClosureRelations.Friction_SectionShapes
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: pipe-flow-models
- kind: code
  what: "The same for triangles with two equal sides, 10° to 150° between them"
  reference: Laminar flow calculated with finite elements
  test: TRANSFORMTest.Fluid.ClosureRelations.Friction_SectionShapes
  vars: ["unitTests.x[4]", "unitTests.x[6]"]
  page: pipe-flow-models
not_covered: |
  - `fRe2_Turbulent_Local_Developed_SwameeJain` and `fRe2_SinglePhase_2Region` as functions on their own. They are used in tests of [pipes with a given friction factor](../../../Models/DistributedPipe_1D/SinglePhase_Developed_2Region_NumStable.html).
  - The range between laminar and turbulent flow.
  - Measured friction in rough or used pipes.
references:
- {key: Swamee1976, text: "P. K. Swamee, A. K. Jain. *Explicit equations for pipe-flow problems.* Journal of the Hydraulics Division, ASCE 102(5), 657-664, 1976."}
- {key: Serghides1984, text: "T. K. Serghides. *Estimate friction factor accurately.* Chemical Engineering 91(5), 63-64, 1984."}
- {key: Colebrook1939, text: "C. F. Colebrook. *Turbulent flow in pipes, with particular reference to the transition region between the smooth and rough pipe laws.* Journal of the Institution of Civil Engineers 11, 133-156, 1939."}
- {key: Shah1978, text: "R. K. Shah, A. L. London. *Laminar Flow Forced Convection in Ducts.* Academic Press, 1978."}
---
## Choosing

| Case | Class |
| --- | --- |
| Round pipe, any flow from rest to turbulent | `fRe2_SinglePhase_2Region` |
| Turbulent flow, one short formula | `fRe2_Turbulent_Local_Developed_SwameeJain` |
| Turbulent flow, closer to the equation of Colebrook | `fRe2_Turbulent_Local_Developed_Serghides` |
| Laminar flow in a round pipe | `fRe2_Laminar_Local_Developed_Circular` |
| Laminar flow in a rectangle, an ellipse or a triangle | `fRe2_Laminar_Local_Developed_MultipleShapes` |
| Along the rods of a hexagonal bundle with a wire wound around each rod | `fRe2_WireWrappedRodBundle` with `coefficients_WireWrappedRodBundle` |

In a pipe model, choose a [flow model](../../../Models/DistributedPipe_1D/SinglePhase_Developed_2Region_NumStable.html) instead; it holds the friction already.

## Equations

$f$ is the friction factor of Darcy, four times that of Fanning. The functions return $f\,Re^2$. The pressure loss of a pipe with the length $L$ and the diameter $D$ is then

$$\Delta p = f\, \frac{L}{D}\, \frac{\rho v^2}{2} = f\,Re^2\; \frac{L\, \mu^2}{2\, \rho\, D^3}, \qquad Re = \frac{\rho\, |v|\, D}{\mu}$$

with the density $\rho$, the viscosity $\mu$ and the mean velocity $v$. The second form has no division by the flow.

**Laminar flow** in a round pipe: $f\,Re^2 = 64\,Re$. In other ducts 64 is replaced by another constant, and $D$ is the hydraulic diameter, four times the cross section over the wetted perimeter [Shah1978]:

| Duct | $f\,Re$ |
| --- | --- |
| Round | 64 |
| Rectangle, sides 1:1, 1:2, 1:4, 1:8, 1:100 | 56.9, 62.2, 72.9, 82.3, 94.7 |
| Ellipse, axes 1:2, 1:4, 1:8 | 67.3, 73.0, 76.6 |
| Triangle with 30°, 60°, 90° between the equal sides | 52.3, 53.3, 52.6 |

**Turbulent flow** by [Swamee1976], with the roughness $\varepsilon$:

$$f = \frac{0.25}{\left[ \log_{10} \left( \dfrac{\varepsilon}{3.7\, D} + \dfrac{5.74}{Re^{0.9}} \right) \right]^2}$$

**Turbulent flow** by [Serghides1984]:

$$A = -2 \log_{10} \left( \frac{\varepsilon}{3.7\, D} + \frac{12}{Re} \right), \quad B = -2 \log_{10} \left( \frac{\varepsilon}{3.7\, D} + \frac{2.51\, A}{Re} \right), \quad C = -2 \log_{10} \left( \frac{\varepsilon}{3.7\, D} + \frac{2.51\, B}{Re} \right)$$

$$f = \left[ A - \frac{(B - A)^2}{C - 2 B + A} \right]^{-2}$$

Both replace the equation of [Colebrook1939], which has to be solved by iteration.

**Join.** `fRe2_SinglePhase_2Region` is laminar below `Re_center - Re_width`, follows Swamee and Jain above `Re_center + Re_width`, and passes smoothly from one to the other in between. `Re_width` is half the length of the join. Keep it above 0 and not above `Re_center`.

## Assumptions and limits

| Quantity | Range | Outside |
| --- | --- | --- |
| Reynolds number, turbulent functions | Above 4000 | The formulas go on, without a warning. Below 10 (Swamee and Jain) or 20 (Serghides) the result stays constant and does not go to zero with the flow. |
| Relative roughness $\varepsilon/D$ | 0 to 0.05 | The formulas go on, without a warning |
| Length of the pipe | Long enough for developed flow | The loss close behind an inlet is higher and is not included |
| Ratio of the sides `ab` | Above 0, long over short or short over long | 0 stops the run; a negative value gives a wrong result or stops it |
| Angle `theta` | 0 to 180°, given in radians | The value at the nearest end of the range, without a warning |
| `shape` | The four names of the list | The run stops with a message |

- **Distance from Colebrook** for Reynolds numbers from 4000 to 100 000 000 and a relative roughness up to 0.05: 3.4 % at most for Swamee and Jain, 0.004 % at most for Serghides, in a numerical comparison.
- **Properties** are those of the fluid in the pipe. A correction for a much hotter or colder wall is not included.
- **Turbulent flow in ducts that are not round** can be estimated with the hydraulic diameter. The library has no check of this.

## Use

{{figure friction-chart | Friction factor over the Reynolds number, both on logarithmic scales. The join goes from 2300 to 4000 (`Re_center = 3150`, `Re_width = 850`), as in the flow model `SinglePhase_Developed_2Region_Simple`. The figure uses the equations of the functions.}}

- Give the Reynolds number without a sign, and give the pressure loss the sign of the flow yourself.
- Give `dimension` and `roughness` in the same unit. Only their ratio counts.
- **Drawn or steel pipe:** 25 µm is the default roughness of the pipe models of the library.
- **`shape`** is a text, spelled as in the list: `"Circle"`, `"Rectangle"`, `"Ellipse"` or `"Isosceles Triangle"`. `ab` is read for the rectangle and the ellipse only, `theta` for the triangle only.
- **`theta`** is in radians: `Modelica.Units.Conversions.from_deg(60)` for a triangle with equal sides.

## Example

Water at 20 °C in a steel pipe of 25 mm and 10 m. The flow rises from rest to 0.5 kg/s.

{{code friction-factors.mo}}

At 0.5 kg/s the Reynolds number is 25 414 and the pressure loss 5590 Pa; Serghides gives 5556 Pa. At rest the first is 0, while the function for turbulent flow alone still gives 0.05 Pa.
