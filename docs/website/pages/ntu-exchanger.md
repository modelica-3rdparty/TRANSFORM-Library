---
title: Heat exchanger with given conductance, effectiveness method
class: TRANSFORM.HeatExchangers.EffectivenessNTU_HX
kind: component
summary: "These classes calculate the heat flow of a steady heat exchanger from its conductance, both flows and both inlet temperatures. The flow arrangement can be counter, parallel or cross flow, or a shell with tubes. One model has fluid ports; another finds the area or the temperatures without ports."
limit: "You give the conductance `UA`. It stays the same when the flows change, unless you make it a function of them."
scope:
  code: Heat flow in all arrangements, with rest and reversed flow in three of them. Outlet temperatures in some cases
  validation: No measurement compared yet
not_applicable:
  calculation: The exchanger is one formula. Nothing is divided in space or time.
none:
  validation: No measurement has been compared yet. The error in the heat flow is mostly that of the conductance you give; compare it with data of your exchanger at more than one flow.
checks:
- kind: code
  what: "Heat flow and outlet temperature of a double pipe in counter flow"
  reference: Temperature equations along the exchanger, solved outside Modelica; data of [Cengel], Example 11-8
  test: TRANSFORMTest.HeatExchangers.EffectivenessNTU_HX_WorkedExamples
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: log-mean-and-effectiveness
- kind: code
  what: "Both outlet temperatures of an exchanger with one shell pass"
  reference: The same equations for two tube passes; data of [Cengel], Example 11-9
  test: TRANSFORMTest.HeatExchangers.EffectivenessNTU_HX_WorkedExamples
  vars: ["unitTests.x[3]", "unitTests.x[4]"]
  page: log-mean-and-effectiveness
- kind: code
  what: "Heat flow in counter and parallel flow and with one and two shell passes, while the larger heat capacity rate changes sides"
  reference: Temperature equations along the exchanger, solved outside Modelica
  test: TRANSFORMTest.HeatExchangers.EffectivenessNTU_HX_Arrangements
  vars: ["unitTests.x[1]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]"]
  page: log-mean-and-effectiveness
- kind: code
  what: "Heat flow in cross flow with one stream mixed"
  reference: Temperature equations of the two streams, solved outside Modelica
  test: TRANSFORMTest.HeatExchangers.EffectivenessNTU_HX_Arrangements
  vars: ["unitTests.x[7]", "unitTests.x[8]"]
  page: log-mean-and-effectiveness
- kind: code
  what: "Heat flow in cross flow with both streams unmixed"
  reference: Formula of the source [Incropera2007], calculated outside Modelica
  test: TRANSFORMTest.HeatExchangers.EffectivenessNTU_HX_Arrangements
  vars: ["unitTests.x[6]"]
  page: log-mean-and-effectiveness
  note: The formula itself is an approximation, see the limits above.
- kind: code
  what: "Heat flow while one stream stops and reverses: counter flow, parallel flow, one shell pass"
  reference: Temperature equations in the actual direction, solved outside Modelica
  test: TRANSFORMTest.HeatExchangers.EffectivenessNTU_HX_RestAndReversal
  vars: ["unitTests.x[1]", "unitTests.x[3]", "unitTests.x[6]", "unitTests.x[7]"]
  page: log-mean-and-effectiveness
- kind: code
  what: "Heat flow into wet steam that evaporates, with 1e10 for its heat capacity"
  reference: Approach of the other fluid to the saturation temperature, by formula
  test: TRANSFORMTest.HeatExchangers.EffectivenessNTU_HX_RestAndReversal
  vars: ["unitTests.x[9]"]
  page: log-mean-and-effectiveness
- kind: code
  what: "NTU of two shell passes from a given effectiveness"
  reference: Temperature equations of two shells in series, solved outside Modelica
  test: TRANSFORMTest.HeatExchangers.ShellAndTube_ShellPasses
  vars: ["unitTests.x[4]", "unitTests.x[6]"]
  page: log-mean-and-effectiveness
- kind: code
  what: "`Sizing_EffectivenessNTU`: outlet temperature and heat flow for a known area"
  reference: Temperature equations along the exchanger, solved outside Modelica
  test: TRANSFORMTest.HeatExchangers.Sizing_AreaAndConductance
  vars: ["unitTests.x[5]", "unitTests.x[6]"]
  page: log-mean-and-effectiveness
- kind: code
  what: "`Sizing_EffectivenessNTU`: area and flow for four given temperatures, stream 1 as the hot one, parallel flow"
  reference: The same equations
  test: TRANSFORMTest.HeatExchangers.Sizing_AreaAndConductance
  vars: ["unitTests.x[7]", "unitTests.x[8]"]
  page: log-mean-and-effectiveness
- kind: code
  what: "The same with stream 2 as the hot one, counter flow"
  reference: The same equations
  test: TRANSFORMTest.HeatExchangers.Sizing_InletTemperatures
  vars: ["unitTests.x[5]", "unitTests.x[6]"]
  page: log-mean-and-effectiveness
- kind: code
  what: "Outlet temperature of wet steam that loses 3 bar in the exchanger, on either side and in both directions"
  reference: Saturation temperature at the outlet pressure, IAPWS-IF97
  test: TRANSFORMTest.HeatExchangers.EffectivenessNTU_HX_PressureLoss
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]"]
  unit: K
  page: log-mean-and-effectiveness
not_covered: |
  - Measurements of a heat exchanger.
  - The warning for a fluid that boils or condenses in a part of the exchanger.
  - More than two tube passes in a shell. By calculation outside Modelica, eight passes transfer 0.04 % less heat than two in the example of one shell pass.
  - Several shell passes with one stream reversed.
references:
- {key: Incropera2007, text: "F. P. Incropera, D. P. DeWitt, T. L. Bergman, A. S. Lavine. *Fundamentals of Heat and Mass Transfer*, 6th edition, 2007. Chapter 11, Tables 11.3 and 11.4, pages 689-690."}
- {key: Cengel, text: "Y. A. Cengel. *Heat and Mass Transfer: A Practical Approach.* Chapter 11."}
---
## Choosing

| Case | Class |
| --- | --- |
| Exchanger in a fluid circuit, all arrangements | `EffectivenessNTU_HX` |
| Calculation without a circuit | `Sizing_EffectivenessNTU` |
| In it: area known, find temperatures and heat flow | `Option1` |
| In it: four temperatures known, find area and one flow | `Option2` |

| Arrangement | Class |
| --- | --- |
| Counter or parallel flow | `ConcentricTube` |
| One or more shell passes, each with an even number of tube passes | `ShellAndTube` |
| Cross flow | `Crossflow` |

These models store no heat. If the change with time matters, use an [exchanger with volumes](Simple_HX.html); if the geometry is known, one [divided along its length](GenericDistributed_HX.html).

## Equations

For each side, with the mass flow rate $\dot m$ and the specific heat capacity $c_p$, the heat capacity rate is $C = |\dot m|\, c_p$. $C_{min}$ is the smaller, $C_{max}$ the larger of the two. With the conductance $UA$ [Incropera2007]:

$$NTU = \frac{UA}{C_{min}}, \qquad C_r = \frac{C_{min}}{C_{max}}, \qquad Q = \varepsilon\, C_{min}\, (T_{1,in} - T_{2,in})$$

In the model with ports, $Q$ is positive when heat goes from side 1 to side 2. In `Sizing_EffectivenessNTU` it is the heat from the hot to the cold stream, and both flows must be above zero. The effectiveness $\varepsilon$ depends on the arrangement:

| Arrangement | Effectiveness |
| --- | --- |
| Counter flow | $\dfrac{1 - e^{-NTU (1 - C_r)}}{1 - C_r\, e^{-NTU (1 - C_r)}}$, and $\dfrac{NTU}{1 + NTU}$ for $C_r = 1$ |
| Parallel flow | $\dfrac{1 - e^{-NTU (1 + C_r)}}{1 + C_r}$ |
| One shell pass, with $S = \sqrt{1 + C_r^2}$ | $\varepsilon_1 = \dfrac{2}{1 + C_r + S\, \dfrac{1 + e^{-NTU\, S}}{1 - e^{-NTU\, S}}}$ |
| $n$ shell passes | $\dfrac{F - 1}{F - C_r}$ with $F = \left(\dfrac{1 - \varepsilon_1 C_r}{1 - \varepsilon_1}\right)^n$ and $NTU/n$ in $\varepsilon_1$. For $C_r = 1$: $\dfrac{n \varepsilon_1}{1 + (n - 1)\, \varepsilon_1}$ |
| Cross flow, both unmixed | $1 - \exp\left(\dfrac{NTU^{0.22}}{C_r} \left(e^{-C_r NTU^{0.78}} - 1\right)\right)$ |
| Cross flow, larger rate mixed | $\dfrac{1}{C_r} \left(1 - e^{-C_r (1 - e^{-NTU})}\right)$ |
| Cross flow, smaller rate mixed | $1 - \exp\left(-\dfrac{1}{C_r} \left(1 - e^{-C_r NTU}\right)\right)$ |

For $C_r = 0$, a fluid that boils or condenses, all of them give $1 - e^{-NTU}$.

{{figure ntu-effectiveness | Effectiveness of each arrangement. The figure uses the equations of the classes.}}

## Assumptions and limits

- **Steady state.** No heat and no mass is stored, in the fluids or in a wall.
- **One heat capacity per fluid,** that at its inlet, unless you give `cp_1` or `cp_2`.
- **Phase change** must take place from inlet to outlet or not at all. If a fluid starts or ends to boil or condense inside, the heat flow is wrong. A warning appears when the mean heat capacity is more than about a factor of 2 from the one used.
- **Both streams unmixed:** the formula is an approximation. A calculated temperature field gives up to 1 % less or 0.6 % more heat for NTU 1.4 to 2.3 and $C_r$ from 0.6 to 1.
- **Shell passes** are equal and in counter flow with each other. More than two tube passes in a shell use the formula for two. One shell pass cannot reach every effectiveness: the bound is $2/(1 + C_r + S)$, which is 0.586 for $C_r = 1$.
- **One reversed stream** turns counter flow into parallel flow. With several shell passes there is no formula for this; that of the design direction is used, with a warning.
- **At rest** the heat flow is zero.

## Use

### Exchanger with ports

- Choose the arrangement as `EffectivenessNTU`. The default is counter flow. If you choose `ConcentricTube` yourself, set `counterflow = true`; without it, the class is parallel flow.
- `port_a1` and `port_a2` are the inlets in the design direction in every arrangement.
- Give `UA`, or `U` and `surfaceArea`. The defaults are 1000 W/(m²·K) and 1 m². `UA` is an input: you can write it as an equation of the flows.
- Give the pressure losses as `R_1` and `R_2`, loss over flow in Pa/(kg/s). The default is 1, almost no loss. For a loss that grows with the square of the flow, keep them small and connect a [`NominalLoss`](../Fluid/FittingsAndResistances/NominalLoss.html) in front of the exchanger, with the pressure loss of that side at a known flow through all its tubes.
- `Crossflow` asks whether the stream with the larger or the smaller rate is mixed, not which side. If the rates change places during a run, the other fluid counts as the mixed one.
- For a fluid that boils or condenses in the whole exchanger, set its `cp_1` or `cp_2` to 1e10. Check that its flow is large enough: the model does not check whether all of it has boiled.

### Sizing without ports

Choose `Option1` or `Option2` as `CalcType` and give its values:

```modelica
TRANSFORM.HeatExchangers.Sizing.Sizing_EffectivenessNTU sizing(
  redeclare model EffectivenessNTU =
      TRANSFORM.HeatExchangers.ClosureRelations.Models.EffectivenessNTU_Relations.ConcentricTube (counterflow=true),
  redeclare record CalcType =
      TRANSFORM.HeatExchangers.Sizing.Records.EffectivenessNTU_CalcType.Option1 (
        T_1_hot=360, m_flow_1=1, cp_1=4184,
        T_2_cold=290, m_flow_2=2, cp_2=4184,
        U=500, surfaceArea=10));
```

- The default arrangement here is parallel flow.
- `T_1_hot` and `T_1_cold` are the warm and the cold end of stream 1, not its inlet and outlet.
- In parallel flow the hot stream must leave hotter than the cold one, otherwise the run stops. The default temperatures of `Option2` are for counter flow or cross flow.
- If stream 2 is the hotter one, set `hotStream1 = false`. The given temperatures of `Option1` are then the outlets. To give the inlets, copy the record and make `T_2_hot` and `T_1_cold` the parameters. If they do not fit, the run stops with a message, except where the outlet temperatures cross: $\varepsilon (1 + C_r)$ above 1.

## Example

Hot water with 1 kg/s is cooled by cold water with 2 kg/s in an exchanger with one shell pass.

{{code ntu-exchanger.mo}}

| | Model | By hand |
| --- | --- | --- |
| Effectiveness | 0.5856 | 0.5856 |
| Heat flow | 171.50 kW | 171.50 kW |
| Hot water leaves at | 319.01 K | 319.01 K |
| Cold water leaves at | 310.50 K | 310.50 K |

With $C_{min}$ = 1 × 4184 = 4184 W/K: NTU = 5000 / 4184 = 1.195, $C_r$ = 0.5. In counter flow the heat flow would be 181.7 kW, in parallel flow 162.7 kW.
