---
title: Pressure drop and flow of a pipe
class: TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarTurbulent_MSLDetailed.dp_DP
kind: correlation
summary: These functions calculate the friction pressure drop of a pipe from its mass flow rate, or the flow from the pressure drop, with or without static head. There are three families with different laws of friction. The flow models of pipes use them.
limit: For developed flow of a liquid or a gas. Between laminar and turbulent flow the result is only a smooth join, not a prediction.
scope:
  code: Pressure drop and flow, both directions, with static head
  validation: No measurement compared yet beyond those behind the formulas
not_applicable:
  calculation: The functions evaluate formulas for one piece of pipe. Nothing is divided in space or time.
none:
  validation: No measured pressure drop has been compared with these functions alone. The [flow models of pipes](../../../../Models/DistributedPipe_1D/SinglePhase_Developed_2Region_NumStable.html) that use them are compared with two loops driven by heat.
checks:
- kind: code
  what: "Detailed family through a pipe model: pressure drop at Reynolds numbers 955 and 19 000 in both directions, 6400 and 64 000 forward"
  reference: Hagen-Poiseuille and Colebrook, by hand
  test: TRANSFORMTest.Fluid.Pipes.Friction_DefaultFlowModel
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: pipe-flow-models
- kind: code
  what: "Quadratic family: pressure drop without static head at Reynolds numbers 3056 and 3820, `Re_turbulent = 2300`, both directions"
  reference: Quadratic law by hand
  test: TRANSFORMTest.Fluid.ClosureRelations.Friction_SectionShapes
  vars: ["unitTests.x[5]"]
  page: pipe-flow-models
- kind: code
  what: "Quadratic family with static head: pressure drop and flow of water in a rough pipe that rises by 3 m, both directions, other density and viscosity at each end"
  reference: Law of rough pipes and the weight of the fluid that enters, by hand
  test: TRANSFORMTest.Fluid.ClosureRelations.Friction_StaticHead
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: pipe-flow-models
- kind: code
  what: "The same for laminar oil in a pipe that falls by 2 m"
  reference: Hagen-Poiseuille and the weight of the oil that enters, by hand
  test: TRANSFORMTest.Fluid.ClosureRelations.Friction_StaticHead
  vars: ["unitTests.x[3]", "unitTests.x[4]"]
  page: pipe-flow-models
- kind: code
  what: "Reynolds relation with static head: pressure drop and flow with Blasius friction and a form loss of 2, both directions"
  reference: Blasius, the loss and the weight of the fluid that enters, by hand
  test: TRANSFORMTest.Fluid.ClosureRelations.Friction_StaticHead
  vars: ["unitTests.x[5]", "unitTests.x[6]"]
  page: pipe-flow-models
- kind: code
  what: "Reynolds relation: rate of change of the Reynolds number with the loss, in flow"
  reference: Roots found numerically
  test: TRANSFORMTest.Fluid.ClosureRelations.Friction_StaticHead
  vars: ["unitTests.x[7]", "unitTests.x[8]"]
  page: pipe-flow-models
- kind: code
  what: "The same at rest, laminar"
  reference: "Limit of the equation, by hand"
  test: TRANSFORMTest.Fluid.ClosureRelations.Friction_StaticHead
  vars: ["unitTests.x[9]"]
  page: pipe-flow-models
- kind: code
  what: "Reynolds relation: flow to pressure drop and back, six sets of coefficients, both directions, level and with static head"
  reference: The flow at the start. This checks the inverse only.
  test: TRANSFORMTest.Fluid.ClosureRelations.ReynoldsRelation_RoundTrip
  vars: ["unitTests.x[1]", "unitTests.x[5]"]
  scale: 100
  unit: "%"
  page: reynolds-relation
- kind: code
  what: "Detailed family, `dp_DP` in a flow model that adds the static head itself: pressure drop from the flow between water of 20 °C below and 90 °C 4 m above, up and down"
  reference: Swamee and Jain and the weight of the water that enters, by hand
  test: TRANSFORMTest.Fluid.ClosureRelations.Friction_ColdAndWarmEnd
  result: Within 0.01 %
  page: pipe-flow-models
- kind: code
  what: "The same pipe with `dp_MFLOW`: flow from the pressure drop, up and down"
  reference: Colebrook and the weight of the water that enters, by hand
  test: TRANSFORMTest.Fluid.ClosureRelations.Friction_FlowFromPressure
  result: Within 0.02 % outside the join of the two directions
  page: pipe-flow-models
- kind: code
  what: "Detailed family: Reynolds number from the pressure drop at the end of the transition, both directions, `dp_MFLOW` and `dp_MFLOW_staticHead`"
  reference: Cubic transition and equation of Colebrook, solved outside Modelica
  test: TRANSFORMTest.Fluid.ClosureRelations.Friction_JoinedLaws
  result: Within 0.0001 %
  page: pipe-flow-models
- kind: code
  what: "Quadratic family, functions with static head in a level pipe: pressure drop at Reynolds numbers from 1000 to 8000, flow at pressure drops from 2 to 10 Pa, relative roughness of 0.000001 and 0.001"
  reference: Laws of Hagen-Poiseuille and of rough pipes and the cubic transition, calculated outside Modelica
  test: TRANSFORMTest.Fluid.ClosureRelations.Friction_QuadraticSmoothPipe
  result: Within 0.0001 %. The pressure drop never falls while the flow rises.
  page: pipe-flow-models
- kind: code
  what: "All three families and the detailed one for two phases, functions with static head near zero flow in level pipes: flow from the pressure drop and pressure drop from the flow, laminar"
  reference: Law of Hagen-Poiseuille at the edges of the smooth curve and cubic polynomials between them, by hand
  test: TRANSFORMTest.Fluid.ClosureRelations.Friction_LaminarNearRest
  result: Within 0.01 %
  page: pipe-flow-models
not_covered: |
  - Detailed family: `dp_DP_staticHead` beyond the smooth curve near zero flow.
  - The range between laminar and turbulent flow, against a measurement.
  - The smooth curve near zero flow where the flow at its edges is turbulent.
  - Measured pressure drop.
references:
- {key: Swamee1976, text: "P. K. Swamee, A. K. Jain. *Explicit equations for pipe-flow problems.* Journal of the Hydraulics Division, ASCE 102(5), 657-664, 1976."}
- {key: Colebrook1939, text: "C. F. Colebrook. *Turbulent flow in pipes, with particular reference to the transition region between the smooth and rough pipe laws.* Journal of the Institution of Civil Engineers 11, 133-156, 1939."}
---
## Choosing

| Case | Family |
| --- | --- |
| Any pipe, any flow | `LaminarTurbulent_MSLDetailed`, called detailed here |
| Round, rough pipe at high Reynolds numbers | `LaminarAndQuadraticTurbulent_MSL`, called quadratic here |
| The loss coefficient is known over the Reynolds number | `LaminarTurbulent_ReynoldsRelation` |

Each family has the same functions:

| You know | You want | Without static head | With static head |
| --- | --- | --- | --- |
| Mass flow rate | Pressure drop | `dp_DP` | `dp_DP_staticHead` |
| Pressure drop | Mass flow rate | `dp_MFLOW` | `dp_MFLOW_staticHead` |

The records `dp_IN_con` (geometry) and `dp_IN_var` (density and viscosity) hold the inputs. The functions in `Internal` are parts of the others and also return the slope.

In a pipe model, choose a [flow model](../../../../Models/DistributedPipe_1D/SinglePhase_Developed_2Region_NumStable.html) instead. For the friction factor alone see [friction factors](../fRe2_SinglePhase_2Region.html).

## Equations

$$\Delta p = f\, \frac{L}{D}\, \frac{\dot m\, \lvert\dot m\rvert}{2\, \rho A^2}, \qquad Re = \frac{\lvert\dot m\rvert\, D}{A\, \mu}$$

$\dot m$ is the mass flow rate from `port_a` to `port_b`, $L$ the length, $D$ the diameter, $A$ the cross section, $\rho$ the density, $\mu$ the viscosity and $\varepsilon$ the roughness. $D$, $A$ and $\varepsilon$ are the means of the two ends. $\rho$ and $\mu$ are those of the end that the fluid comes from.

### Detailed

Laminar flow has $f = 64/Re$ up to

$$Re_1 = 745\, \exp \left( \min \left( 1,\; 0.0065\, \frac{D}{\varepsilon} \right) \right)$$

which is 2025 in a smooth pipe. The functions that give the flow use $Re_1^{0.97}$, 1612 in a smooth pipe. The limit is never above `Re_turbulent`. From `Re_turbulent` on, `dp_DP` uses [Swamee1976]. From the pressure drop that belongs to this point on, `dp_MFLOW` uses [Colebrook1939], which gives the flow without iteration:

$$f = \frac{0.25}{\left[ \log_{10} \left( \dfrac{\varepsilon}{3.7\, D} + \dfrac{5.74}{Re^{0.9}} \right) \right]^2}, \qquad Re = -2 \sqrt{\lambda}\, \log_{10} \left( \frac{2.51}{\sqrt{\lambda}} + 0.27\, \frac{\varepsilon}{D} \right), \qquad \lambda = f\,Re^2 = \frac{2\, \rho D^3\, \lvert\Delta p\rvert}{L\, \mu^2}$$

Between the two ranges a cubic polynomial joins the logarithms.

### Quadratic

From `Re_turbulent` on, the friction factor is that of an infinite Reynolds number:

$$f = \left[ 2 \log_{10} \left( 3.7\, \frac{D}{\varepsilon} \right) \right]^{-2}$$

Below, a smooth curve leads to the laminar slope at zero flow. There, density and viscosity are the means of the two ends. The functions with static head are laminar up to $Re_1$. In smooth pipes they start the quadratic law later than `Re_turbulent`, so that the pressure drop rises with the flow everywhere. With `Re_turbulent = 4000` this acts below a relative roughness of 0.00007; at 0.000001 the law starts at 6238.

### Reynolds relation

$$\Delta p = \left( A_R + B\, Re^{-C} \right) \frac{\dot m\, \lvert\dot m\rvert}{2\, \rho A^2}$$

The parameters `A` ($A_R$), `B` and `C` hold for the whole path, length included. Laminar flow in a pipe is `A = 0`, `B = 64*L/D`, `C = 1`.

### Static head

$$p_a - p_b = \Delta p + \rho\, g\, (z_b - z_a)$$

The product of gravity $g$ and the rise in height is the input `g_times_height_ab`. It is positive if `port_b` is higher.

## Assumptions and limits

| Quantity | Range | Outside |
| --- | --- | --- |
| Reynolds number, laminar to turbulent | About 2000 to 4000 | A smooth join, not a prediction |
| Reynolds number, quadratic | High enough that friction depends on the roughness alone | Friction too low: by 18 % at 100 000, for a relative roughness of 0.0005. No warning. |
| Relative roughness | Up to 0.05 | The formulas go on, without a warning |
| Roughness, quadratic | Above 0.1 nm | The run stops with a message |
| `C` | Below 2 | The run stops with a message |
| `A`, `B` | Not negative, not both 0 | The run stops with a message: `dp_MFLOW` always, the others at the latest where the loss coefficient comes out negative |

- **Duct that is not round.** The detailed family keeps the laminar factor 64. The quadratic family does not read the cross section and is wrong for any shape but a round one.
- **Rough pipes in the quadratic family.** Between laminar and turbulent flow, the flow that `dp_MFLOW_staticHead` gives falls over a part of the range while the pressure drop rises. This happens above a relative roughness of about 0.02 with `Re_turbulent = 4000`. Use the detailed family there.

## Use

{{figure friction-laws | Friction factor over the Reynolds number, both on logarithmic scales, with `Re_turbulent = 4000`. The figure uses the equations of the functions.}}

- **Fill the records** with one value for each end. For a pipe of constant size, enter the same value twice. The cross section is that of a round pipe unless you give it.
- **There and back.** In the Reynolds relation, `dp_MFLOW` is the exact inverse of `dp_DP`. In the detailed family it is so only in laminar flow, because the two use different equations. Use one direction only where the exact value matters.
- **`m_flow_small` and `dp_small`.** With static head, a smooth curve replaces the law near zero flow: for flows up to `m_flow_small`, or for pressure differences up to `dp_small` beyond the two static heads. If the fluid at the upper end is denser, the curve reaches beyond `m_flow_small`. Keep both well below the values that matter. Without static head, only the quadratic family reads them, and its law starts at the larger of `Re_turbulent` and `m_flow_small` (or `dp_small`).

## Example

Water in a steel pipe of 25 mm and 10 m that rises by 2 m. The flow goes from -0.5 to 0.5 kg/s.

{{code friction-functions.mo}}

At 0.5 kg/s the friction is 5590 Pa, and 25 168 Pa with static head. The way back from 5590 Pa gives 0.5017 kg/s, 0.3 % more than the start.

## Implementation

- **Source.** The detailed and the quadratic family follow the functions `Detailed` and `LaminarAndQuadraticTurbulent` of `Modelica.Fluid.Pipes.BaseClasses.WallFriction`, with diameter, cross section and roughness given at both ends.
- **Inverse of the Reynolds relation.** Newton's method on the logarithm of the Reynolds number, from a start that always converges. With `A = 0` or `B = 0` the solution is explicit.
