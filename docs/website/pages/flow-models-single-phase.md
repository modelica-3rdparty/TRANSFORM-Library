---
title: Pressure drop in pipe models, single phase
class: TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable
kind: correlation
summary: A flow model is the part of a pipe that relates the pressure difference between two neighboring volumes to the mass flow rate. It adds friction, static head and loss coefficients. The five models of this page are for a liquid or a gas and differ in how they calculate friction.
limit: For developed flow. In a duct that is not round, laminar friction is that of a round pipe and can be off by a third.
scope:
  code: Friction in both directions, given friction factor, Reynolds relation, loss coefficients
  validation: Two natural circulation loops, water and oil
none:
  calculation: No refinement of the number of volumes has been recorded with a limit. In two heated pipes, 5 and 10 volumes differed by at most 20 Pa of 20 kPa. With constant properties the friction of the segments adds up to that of the pipe, whatever their number. Where density or viscosity change along the pipe, repeat the run with twice the volumes and compare the pressure drop.
checks:
- kind: code
  what: "Pressure drop by friction with the default flow model: Reynolds numbers 955 and 19 000 in both directions, 6400 and 64 000 forward, 4 and 7 volumes"
  reference: Hagen-Poiseuille and Colebrook, by hand
  test: TRANSFORMTest.Fluid.Pipes.Friction_DefaultFlowModel
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: pipe-flow-models
- kind: code
  what: Pressure drop by loss coefficients, water at 3 kg/s in both directions
  reference: "$\\pm\\sum K\\,\\dot m^2/(2\\rho A^2)$ by hand"
  test: TRANSFORMTest.Fluid.Pipes.MinorLoss_Law
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: pipe-flow-models
- kind: code
  what: "`SinglePhase_Developed_2Region_Simple` with a given friction factor: friction plus static head of a molten salt in a rising pipe, 2 and 7 volumes, both directions, one temperature"
  reference: Blasius and the weight of the salt, by hand
  test: TRANSFORMTest.Fluid.ClosureRelations.Friction_GivenFactor
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: pipe-flow-models
- kind: code
  what: "The same with the default friction factor, turbulent, 3 volumes"
  reference: Swamee-Jain and the weight of the salt, by hand
  test: TRANSFORMTest.Fluid.ClosureRelations.Friction_GivenFactor
  vars: ["unitTests.x[3]"]
  page: pipe-flow-models
- kind: code
  what: "The same with the default friction factor, laminar, 3 volumes"
  reference: Hagen-Poiseuille and the weight of the salt, by hand
  test: TRANSFORMTest.Fluid.ClosureRelations.Friction_GivenFactor
  vars: ["unitTests.x[4]"]
  page: pipe-flow-models
- kind: code
  what: "`SinglePhase_ReynoldsRelation_NumStable`: laminar mass flow rate in both directions, 2, 5 and 10 volumes, upstream and mean properties, in % of the largest flow"
  reference: Hagen-Poiseuille
  test: TRANSFORMTest.Fluid.ClosureRelations.ReynoldsRelation_Pipe
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]"]
  scale: 100
  unit: "%"
  page: reynolds-relation
- kind: code
  what: "The same: turbulent pressure drop with a constant loss, Reynolds numbers up to 11 000, in % of the largest pressure drop. 5 volumes with upstream properties, compared above 10 Pa, and 10 volumes with mean properties."
  reference: Blasius and the loss, by hand
  test: TRANSFORMTest.Fluid.ClosureRelations.ReynoldsRelation_Pipe
  vars: ["unitTests.x[5]", "unitTests.x[6]"]
  scale: 100
  unit: "%"
  page: reynolds-relation
- kind: code
  what: "Friction and static head between cold and warm water, 0.2 kg/s up to 0.16 kg/s down, `continuousFlowReversal = true`; friction alone in `SinglePhase_Developed_2Region_Simple`. All models but `Nominal_Linear`"
  reference: Swamee-Jain, fully rough flow, the given Reynolds relation and the weight of the water, by hand
  test: TRANSFORMTest.Fluid.ClosureRelations.Friction_ColdAndWarmEnd
  result: "Within 0.01 %"
  page: pipe-flow-models
- kind: code
  what: "The same with the flow from the pressure drop, without `SinglePhase_Developed_2Region_Simple`"
  reference: Colebrook, fully rough flow, the given Reynolds relation and the weight of the water, by hand
  test: TRANSFORMTest.Fluid.ClosureRelations.Friction_FlowFromPressure
  result: "Within 0.02 % outside the join of the two directions"
  page: pipe-flow-models
- kind: code
  what: "Pressure drop from the change of velocity and a given loss coefficient, `use_I_flows = true`: air heated on its way through a pipe, both directions"
  reference: Momentum and energy balance of the whole pipe, by hand
  test: TRANSFORMTest.Fluid.Pipes.OpenEnds_MomentumFlux
  result: "21.4 and 15.0 kPa, within 0.1 %"
  page: pipe-energy-work
- kind: validation
  level: system
  what: "Oil driven by heat alone through two loops, 25 steady states, default flow model: flow of the upper loop"
  reference: Measured flow [Zou2019]
  test: TRANSFORMTest.Experiments.CoupledLoops_NaturalCirculation
  vars: [m_flow_upper]
  page: experiments/coupled-loops
- kind: validation
  level: system
  what: "The same: flow of the lower loop"
  reference: "Measured flow [Zou2019], one state from Table 4 of [Zou2018]"
  test: TRANSFORMTest.Experiments.CoupledLoops_NaturalCirculation
  vars: [m_flow_lower]
  page: experiments/coupled-loops
- kind: validation
  level: system
  what: "Water driven by heat alone around a glass loop, 49 steady states, default flow model: temperature rise in the heater, 0.6 to 6.5 K"
  reference: Measured rise [BARC2001]. The thermometers are good to 1.1 K, so a small rise proves little.
  tests: [TRANSFORMTest.Experiments.WaterLoop_HHHC, TRANSFORMTest.Experiments.WaterLoop_HHVC, TRANSFORMTest.Experiments.WaterLoop_VHHC, TRANSFORMTest.Experiments.WaterLoop_VHVC]
  vars: [dT]
  unit: K
  page: experiments/water-loop
not_covered: |
  - Friction alone against a measurement. In the two loops, bends, heat losses and buoyancy count as well.
  - `Nominal_Linear` against a hand calculation.
  - The laws of friction with a gas.
references:
- {key: Colebrook1939, text: "C. F. Colebrook. *Turbulent flow in pipes, with particular reference to the transition region between the smooth and rough pipe laws.* Journal of the Institution of Civil Engineers 11, 133-156, 1939."}
- {key: Swamee1976, text: "P. K. Swamee, A. K. Jain. *Explicit equations for pipe-flow problems.* Journal of the Hydraulics Division, ASCE 102(5), 657-664, 1976."}
- {key: Zou2019, text: "L. Zou, R. Hu, A. Charpentier. *SAM Code Validation Using the Compact Integral Effects Test (CIET) Experimental Data.* ANL/NSE-19/11, Argonne National Laboratory, 2019. [Report](https://www.osti.gov/servlets/purl/1571236)."}
- {key: Zou2018, text: "L. Zou, G. Hu, D. O'Grady, R. Hu. *Code Validation of SAM Using Natural-Circulation Experimental Data from the Compact Integral Effects Test (CIET) Facility.*"}
- {key: BARC2001, text: "P. K. Vijayan and others. *Investigations on the effect of heater and cooler orientation on the steady state, transient and stability behaviour of single-phase natural circulation in a rectangular loop.* BARC/2001/E/034, Bhabha Atomic Research Centre, 2001. [Report](https://www.osti.gov/etdeweb/servlets/purl/20975221)"}
---
## Choosing

| Case | Class |
| --- | --- |
| Pipe with liquid or gas, any flow | `SinglePhase_Developed_2Region_NumStable`, the default of the pipes |
| You have an equation for the friction factor | `SinglePhase_Developed_2Region_Simple` |
| You know the loss coefficient of the whole flow path over the Reynolds number, for example of a rod bundle or a packed bed | `SinglePhase_ReynoldsRelation_NumStable` |
| Liquid metal or another liquid along a hexagonal rod bundle with a wire wound around each rod | `SinglePhase_WireWrappedRodBundle` |
| Round, rough pipe at high Reynolds numbers | `SinglePhase_Turbulent_MSL` |
| Only one pair of pressure drop and flow is known, or friction does not matter | `Nominal_Linear` |

For boiling or condensing fluids see [two-phase flow models](TwoPhase_Developed_2Region_NumStable.html).

## Equations

A pipe is a row of volumes with a flow segment between neighbors. For the segment from volume $i$ to $i+1$, in steady flow:

$$p_i - p_{i+1} = \Delta p_f + \rho\, g\, \Delta z + \Delta p_K$$

$\Delta p_f$ is friction, $\rho$ the density, $g$ gravity and $\Delta z$ the rise in height. $\Delta p_K$ comes from the loss coefficients `Ks_ab` and `Ks_ba`, whose equation is on the [page of the pipe](../../../../Pipes/GenericPipe_MultiTransferSurface.html#pressure). A dynamic `momentumDynamics` adds the inertia of the fluid. `use_I_flows = true` adds the change of its velocity; it is the default where `momentumDynamics` is not `SteadyState`. Set `momentumDynamics = FixedInitial` with it, and the flow at the start in `m_flow_a_start`, 0 by default: with a steady momentum balance the run can stop at the start.

### Friction

| Model | Friction $\Delta p_f$ |
| --- | --- |
| `SinglePhase_Developed_2Region_NumStable` | $f\, \dfrac{L}{D}\, \dfrac{\dot m \lvert\dot m\rvert}{2\, \rho A^2}$ with $f = 64/Re$ in laminar flow and the equation of [Colebrook1939] or [Swamee1976] in turbulent flow |
| `SinglePhase_Developed_2Region_Simple` | The same, with $f\,Re^2$ as the input `fRe2` |
| `SinglePhase_ReynoldsRelation_NumStable` | $\left( A_R + B\, Re^{-C} \right) \dfrac{\dot m \lvert\dot m\rvert}{2\, \rho A^2}$ with the parameters `A`, `B` and `C`; $A_R$ is `A` |
| `SinglePhase_Turbulent_MSL` | As the first, with $f = \left[ 2 \log_{10}(3.7\, D/\varepsilon) \right]^{-2}$ in turbulent flow |
| `Nominal_Linear` | $\dfrac{\dot m}{\dot m_{nominal}}\, \dfrac{\Delta p_{nominal}}{n}$ with $n$ flow segments |

$L$ is the length of the segment, $D$ the hydraulic diameter, $A$ the cross section, $\varepsilon$ the roughness and $\dot m$ the mass flow rate of one pipe. $Re = \lvert\dot m\rvert D/(A \mu)$ with the viscosity $\mu$. $D$, $A$ and $\varepsilon$ are the means of the two volumes. The equations of the first, third and fourth model are described with the [friction functions](../../Functions/TubesAndConduits/SinglePhase/LaminarTurbulent_MSLDetailed/dp_DP.html).

### Density and viscosity

- `useUpstreamScheme = true` (default): friction and static head use the values of the volume that the fluid comes from.
- `useUpstreamScheme = false`: both use the mean of the two volumes.
- `SinglePhase_Developed_2Region_Simple` takes the upstream density and the mean viscosity for friction and the mean density for the static head. `Nominal_Linear` takes the mean density for the static head.

## Assumptions and limits

| Quantity | Range | Outside |
| --- | --- | --- |
| Shape of the duct | Round | Turbulent friction is estimated with the hydraulic diameter. Laminar friction keeps the factor 64, which is 57 for a square and 96 for a wide gap. `SinglePhase_Turbulent_MSL` ignores the cross section and is wrong for any other shape. No warning. |
| Reynolds number, laminar to turbulent | About 2000 to 4000 | In between, a smooth curve joins the two. It is not a prediction. |
| Reynolds number, `SinglePhase_Turbulent_MSL` | High enough that friction depends on the roughness alone | Friction too low: by 18 % at 100 000 and by 3 % at 1 000 000, for a relative roughness of 0.0005. No warning. |
| Roughness, `SinglePhase_Turbulent_MSL` | Above 0.1 nm | The run stops with a message |
| `A` and `B` | Not negative | Warning. The run stops with a message at the latest where the loss coefficient of the flow is negative, and always with `from_dp = true`, also with `A` and `B` both 0 |
| `C` | Below 2 | The run stops with a message |

- **Inlet.** The higher friction of flow that is not developed is not included.
- **Hot or cold wall.** The viscosity is that of the fluid, not that at the wall.

## Use

Choose the model in the pipe, with its parameters in the same place:

```
redeclare model FlowModel =
  TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable
    (useUpstreamScheme=false)
```

### Flow driven by heat, or flow that turns around

Set `useUpstreamScheme = false` where the flow is slow or turns around in a pipe that rises or falls. The pressure difference then has no jump at zero flow, at which a solver can stop.

{{figure static-head | Two volumes of water, the upper one 1 m above the lower one, joined by a 20 mm pipe. The lower one is at 20 °C. The figure uses the equations of the default flow model; at the jump the model joins the two lines by a smooth curve, through the mean of the two static heads at rest.}}

### Loss per flow segment

`A` and `B` of `SinglePhase_ReynoldsRelation_NumStable` belong to one flow segment, whatever its length. Divide the values of the whole pipe by the number of segments, `nFM` of the pipe. It is `nV` with the default settings; other choices of `exposeState_a`, `exposeState_b` and `useLumpedPressure` change it. Without the division the loss grows with `nV`, without a message.

### Your own friction factor

Extend `SinglePhase_Developed_2Region_Simple` and give `fRe2`, the friction factor of Darcy times the square of the Reynolds number `Res`:

```
model Blasius
  extends TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_Simple(
    fRe2=0.3164*Res.^1.75);
end Blasius;
```

### Other settings

- **`Re_turb`** is the start of turbulent flow. **`Re_lam`** acts only in `SinglePhase_Developed_2Region_Simple`; in the default model the roughness sets the end of laminar flow. `SinglePhase_ReynoldsRelation_NumStable` and `Nominal_Linear` read neither.
- **`Nominal_Linear`:** set `dp_nominal` and `m_flow_nominal`. Their defaults, 1 Pa at 1 kg/s, make friction almost nothing. `dp_nominal` is the friction of the whole pipe without static head.
- **`use_d_nominal = true`** fixes the density in the static head as well. A loop driven by heat then has no drive.
- **`m_flow_nominal`** shapes the first guess for the start in all models but `Nominal_Linear`. Set it near your flow if a steady start fails.

## Example

Water rises by 2 m through a smooth pipe, once with the default flow model and once with the friction factor of Blasius, $0.3164/Re^{0.25}$.

{{code flow-models-single-phase.mo}}

The pressure drop is 24 676 Pa with the default and 24 787 Pa with Blasius. The weight of the water makes up 19 579 Pa of it.

## Implementation

- **`from_dp`** chooses whether the flow follows from the pressure difference or the reverse. It is `true` where the momentum balance is steady. In the default model it also chooses the friction equation: Colebrook with `true`, Swamee and Jain with `false`. In turbulent flow the two pressure drops differ by up to about 3 %, between laminar and turbulent flow by more than 10 %.
- **Join at zero flow.** With upstream properties a smooth curve joins the two directions. It covers the pressure differences between the two static heads and `dp_small` divided by the number of segments beyond them, or, with `from_dp = false`, flows up to `m_flow_small`, and beyond it if the upper fluid is the denser one. Keep both well below the values that matter.
- **`continuousFlowReversal = true`** replaces this curve: the density of the static head changes within `m_flow_small` alone, so slow flow has the density of the upstream volume. With the lighter fluid below, several flows then belong to one pressure drop near zero flow.
