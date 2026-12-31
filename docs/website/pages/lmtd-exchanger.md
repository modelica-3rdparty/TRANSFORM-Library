---
title: Heat exchanger with log mean temperature difference
class: TRANSFORM.HeatExchangers.LMTD_HX_UA
kind: component
summary: "These classes connect the heat flow of a steady heat exchanger with its conductance and its four end temperatures. One finds the conductance for a given heat flow, one the area, one the heat flow. They hold for counter flow and parallel flow."
limit: "Conductance and heat capacities are constant along the exchanger. If a fluid starts to boil or condense inside it, the four end temperatures give a wrong conductance, without a message."
scope:
  code: Conductance, area, heat flow and temperatures, both arrangements, either direction of flow
  validation: No measurement compared yet
not_applicable:
  calculation: The exchanger is one formula. Nothing is divided in space or time.
none:
  validation: No measurement has been compared yet. The method is exact for constant properties; compare the conductance you use with data of your exchanger.
checks:
- kind: code
  what: "`LMTD_HX_A`: area and outlet temperature for a given heat flow of 8 to 17 kW, counter flow"
  reference: Temperature equations along the exchanger, solved outside Modelica
  test: TRANSFORMTest.HeatExchangers.Sizing_AreaAndConductance
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: log-mean-and-effectiveness
- kind: code
  what: "`LMTD_HX_UA`: conductance and outlet temperature in parallel flow, heat from side 2 to side 1"
  reference: The same equations
  test: TRANSFORMTest.HeatExchangers.Sizing_AreaAndConductance
  vars: ["unitTests.x[3]", "unitTests.x[4]"]
  page: log-mean-and-effectiveness
- kind: code
  what: "`LMTD_HX_Q`: heat flow and outlet temperature in counter flow with equal heat capacity rates"
  reference: Exact solution, effectiveness NTU/(1 + NTU)
  test: TRANSFORMTest.HeatExchangers.LMTD_HX_BalancedStreams
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]"]
  page: log-mean-and-effectiveness
- kind: code
  what: "`UAdT_lm`: heat transfer coefficient with the same temperature difference at both ends"
  reference: Hand calculation with that constant difference
  test: TRANSFORMTest.HeatExchangers.LogMean_EqualEnds
  vars: ["unitTests.x[2]"]
  page: log-mean-and-effectiveness
- kind: code
  what: "Function `LMTD` with equal and unequal end differences"
  reference: Log mean by hand
  test: TRANSFORMTest.HeatExchangers.LogMean_EqualEnds
  vars: ["unitTests.x[1]", "unitTests.x[3]"]
  page: log-mean-and-effectiveness
- kind: code
  what: "Function `logMean` with two negative differences"
  reference: Exact log mean
  test: TRANSFORMTest.HeatExchangers.LogMean_Signs
  vars: ["unitTests.x[1]"]
  page: log-mean-and-effectiveness
- kind: code
  what: "Function `logMean` while one difference falls to 0.01 K, and `LMTD` with the same differences"
  reference: Exact log mean; zero where the temperatures cross
  test: TRANSFORMTest.HeatExchangers.LogMean_SmallEnds
  vars: ["unitTests.x[1]", "unitTests.x[4]"]
  page: log-mean-and-effectiveness
- kind: code
  what: "`LMTD_HX_Q` with 1 to 30 transfer units: heat flow in counter flow, with both streams reversed, and with one reversed"
  reference: Effectiveness of counter and parallel flow
  test: TRANSFORMTest.HeatExchangers.LMTD_HX_SmallEnds
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[6]"]
  page: log-mean-and-effectiveness
- kind: code
  what: "`LMTD_HX_UA`: conductance for 60 to 99.9 % of the largest possible heat flow"
  reference: Effectiveness of counter flow
  test: TRANSFORMTest.HeatExchangers.LMTD_HX_SmallEnds
  vars: ["unitTests.x[4]"]
  page: log-mean-and-effectiveness
- kind: code
  what: "`LMTD_HX_Q` in parallel flow with 32 to 190 transfer units at the start, while flows and conductance change"
  reference: Effectiveness of parallel flow
  test: TRANSFORMTest.HeatExchangers.LMTD_HX_VaryingInputs
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: log-mean-and-effectiveness
not_covered: |
  - Measurements of a heat exchanger.
  - A stream that stops or turns around during a run.
  - The function `UA`. The example of it below was calculated by hand.
references:
- {key: Incropera2007, text: "F. P. Incropera, D. P. DeWitt, T. L. Bergman, A. S. Lavine. *Fundamentals of Heat and Mass Transfer*, 6th edition, 2007. Chapter 11."}
---
## Choosing

| You know | You look for | Class |
| --- | --- | --- |
| Heat flow | Conductance | `LMTD_HX_UA` |
| Heat flow, heat transfer coefficient of both sides | Area | `LMTD_HX_A` |
| Conductance | Heat flow | `LMTD_HX_Q` |
| Four temperatures and the heat flow, no circuit | Coefficient or area | `UAdT_lm` |

Functions for your own equations: `logMean` from the two end differences (`logMean_der` is its derivative, which the tool uses), `LMTD` from the four temperatures, and `UA` for the conductance of several resistances.

To find the heat flow from a conductance, the [effectiveness method](EffectivenessNTU_HX.html) is the better choice: it needs no iteration and also covers cross flow and shells with several passes.

## Equations

With the temperature differences $\Delta T_a$ and $\Delta T_b$ between the fluids at the two ends [Incropera2007]:

$$Q = UA\, \Delta T_{LM}, \qquad \Delta T_{LM} = \frac{\Delta T_a - \Delta T_b}{\ln(\Delta T_a / \Delta T_b)}$$

$Q$ is the heat flow from side 1 to side 2. For equal differences, $\Delta T_{LM}$ is that difference. The outlet temperatures follow from the energy balance of each fluid.

In `LMTD_HX_A` the conductance comes from the coefficients $\alpha_1$, $\alpha_2$ and one area $A$ for both sides:

$$UA = \frac{A}{1/\alpha_1 + 1/\alpha_2}$$

{{figure lmtd-ends | Hot water, 1 kg/s at 360 K, is cooled by cold water at 290 K. The conductance grows without limit when one of the differences goes to zero. The figure uses the exact log mean.}}

## Assumptions and limits

- **Steady state.** No heat is stored in the fluids or in a wall. For changes with time, use an [exchanger with volumes](Simple_HX.html).
- **Counter or parallel flow.** There is no correction factor for cross flow or several passes.
- **One phase, or phase change from inlet to outlet.** For anything between, use an exchanger [divided along its length](GenericDistributed_HX.html).
- **Clean, thin wall in `LMTD_HX_A`:** the wall and fouling are not included. Reduce a coefficient to include them.
- **End differences of opposite sign** have no log mean: the fluids would cross inside. In counter flow the cold fluid may leave hotter than the hot one leaves; that is no crossing. `UAdT_lm` stops with a message, `LMTD` gives zero with a warning. `LMTD_HX_Q` never crosses. `LMTD_HX_UA` and `LMTD_HX_A` warn when no exchanger can transfer the given heat flow; their conductance and area then have no meaning.
- **An end difference below 0.01 K** and below 1 % of the other one: `logMean` with its default `small_dT` is lower than the exact log mean and goes to zero with the difference. `LMTD_HX_Q` uses it and then gives up to 0.4 % too little heat if the inlet temperatures are less than 2 K apart, and less than 0.1 % from 5 K on. `LMTD_HX_UA` and `LMTD_HX_A` use the exact log mean down to 10⁻⁸ K.

## Use

### Models with ports

- `port_a1` and `port_a2` are the inlets in the design direction. Set `counterCurrent` to false for parallel flow. If one stream runs backward, counter flow becomes parallel flow and the reverse.
- Give the heat flow as `Q_flow0`, in `LMTD_HX_UA` and `LMTD_HX_A`. The default is 0.5 MW. A negative value moves heat from side 2 to side 1. A warning appears if the sign does not fit the temperatures.
- Give the conductance as `UA0`, in `LMTD_HX_Q`. It has no default.
- `alpha_1` and `alpha_2` in `LMTD_HX_A` have the defaults 800 and 4000 W/(m²·K). Set both.
- `R_1` and `R_2` are the pressure losses over the flow in Pa/(kg/s). The default is 1, almost no loss. For a loss that grows with the square of the flow, keep them small and connect a [`NominalLoss`](../Fluid/FittingsAndResistances/NominalLoss.html) in front of the exchanger, with the pressure loss of that side at a known flow through all its tubes.
- `LMTD_HX_Q` finds its outlet temperatures by iteration. If the start fails, which can happen above 150 transfer units, set `T_start_1` and `T_start_2` near the temperatures of the arriving fluids.

### Without ports

`UAdT_lm` finds `U` from `surfaceArea_input` with `calcType = "U"`, and the area from `U_input` with `calcType = "surfaceArea"`:

```modelica
TRANSFORM.HeatExchangers.UAdT_lm cooler(
  calcType="U",
  Ts_h={360, 317},
  Ts_c={290, 311.5},
  Q_flow=180e3,
  surfaceArea_input=10);
```

The result is 490 W/(m²·K). Both lists hold the inlet first, and `Ts_h` is the hotter fluid. The sign of the heat flow has no effect. The class does not check that the heat flow fits the temperatures.

The function `UA` adds resistances. Each row is one section; the sections are in series:

```modelica
UA_total = TRANSFORM.HeatExchangers.Utilities.Functions.UA(
  3, {true, true, false},
  [0.001, 0.0005; 0.002, 0; 0.004, 0.004]);
```

The first row is in series, 0.0015 K/W, the last one parallel, 0.002 K/W. The result is 1 / 0.0055 = 181.8 W/K. A zero in a parallel row means no path; at least one value must be above zero.

## Example

A cooler in counter flow has to transfer 180 kW. The model finds the conductance.

{{code lmtd-exchanger.mo}}

The hot water leaves at 316.98 K and the cold water at 311.51 K. The differences at the ends are 48.49 K and 26.98 K and their log mean is 36.69 K, so the cooler needs 180 000 / 36.69 = 4906 W/K. The model gives the same.
