---
title: Heat exchanger with given conductance and stored heat
class: TRANSFORM.HeatExchangers.Simple_HX
kind: component
summary: "This model calculates how the temperatures of two fluids in a heat exchanger change with time, from a given conductance and the volume of each fluid. The geometry is not needed. The fluids flow in opposite directions or in the same direction."
limit: "The heat flow is too low with few volumes: in the example below by 8 % with 5 volumes and by 31 % with the default, one volume. Correct it with `CF` or use more volumes."
scope:
  code: Steady heat flow and pressure loss with two volumes, flow from b to a
  validation: No measurement compared yet
none:
  calculation: No refinement of the volumes has been recorded as a test. The figure shows the error for a steady state with constant properties, and `CF` removes it.
  validation: No measurement has been compared yet. Compare the conductance you use with data of your exchanger, also at part load.
checks:
- kind: code
  what: "Steady heat flow of `Simple_HX` and `Simple_HX_A`, three volumes on each side, after a start without heat transfer"
  reference: Heat balance of three mixed volumes on each side, solved outside Modelica
  test: TRANSFORMTest.HeatExchangers.SimpleHX_NoHeatTransfer
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: log-mean-and-effectiveness
- kind: code
  what: "Steady heat flow of `Simple_HX` and `Simple_HX_A`, two volumes on each side, flow from port b to port a"
  reference: Heat balance of two mixed volumes on each side, by hand
  test: TRANSFORMTest.HeatExchangers.Simple_HX_ReversedStart
  vars: ["unitTests.x[3]", "unitTests.x[6]"]
  page: reversed-start
- kind: code
  what: "Pressure loss that follows from the start values, both classes"
  reference: Start pressure difference over the start flow, times the flow, by hand
  test: TRANSFORMTest.HeatExchangers.Simple_HX_ReversedStart
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[4]", "unitTests.x[5]"]
  page: reversed-start
- kind: code
  what: "Pressure loss with a start flow of zero, both classes"
  reference: 1000 and 2000 Pa/(kg/s) times the flow, by hand
  test: TRANSFORMTest.HeatExchangers.Simple_HX_ReversedStart
  vars: ["unitTests.x[7]", "unitTests.x[8]", "unitTests.x[9]"]
  page: reversed-start
not_covered: |
  - Measurements of a heat exchanger.
  - The course of a transient.
  - The formulas for `CF` below in a test of the library. The example shows them at work.
references:
- {key: Incropera2007, text: "F. P. Incropera, D. P. DeWitt, T. L. Bergman, A. S. Lavine. *Fundamentals of Heat and Mass Transfer*, 6th edition, 2007. Chapter 11."}
---
## Choosing

| Case | Class |
| --- | --- |
| Conductance known | `Simple_HX` |
| Area and a heat transfer coefficient for each fluid known | `Simple_HX_A` |

If the change with time does not matter, the [effectiveness method](EffectivenessNTU_HX.html) needs no volumes. If the wall stores much heat, or the coefficients follow from the flow, use the exchanger [divided along its length](GenericDistributed_HX.html).

## Equations

Each fluid is a row of $n$ (`nV`) [mixed volumes](../Fluid/Volumes/SimpleVolume.html) with a flow resistance behind each one. Volume $i$ of fluid 1 faces volume $n + 1 - i$ of fluid 2 in counter flow, and volume $i$ in parallel flow. The heat flow from volume $i$ of fluid 1 to the volume $j$ that it faces is

$$Q_i = CF\, \frac{UA}{n}\, (T_{1,i} - T_{2,j})$$

$T$ is the mixed temperature, which is also that of the fluid that leaves the volume. In `Simple_HX_A` the conductance follows from one area $A$ and the coefficients $\alpha$ of both fluids:

$$UA = \frac{A}{1/\alpha_1 + 1/\alpha_2}$$

### Correction for mixed volumes

An undivided exchanger transfers more heat [Incropera2007], because the temperature falls along the flow. With $C = |\dot m| c_p$ of each fluid, these factors make the steady heat flow the same:

$$CF = \frac{1}{\dfrac{a}{1 - e^{-a}} - \dfrac{UA}{n\, C_1}}, \quad a = \frac{UA}{n} \left(\frac{1}{C_1} - \frac{1}{C_2}\right) \quad \text{(counter flow)}$$

$$CF = \frac{e^b - 1}{b}, \quad b = \frac{UA}{n} \left(\frac{1}{C_1} + \frac{1}{C_2}\right) \quad \text{(parallel flow)}$$

For $C_1 = C_2$ in counter flow, $a/(1 - e^{-a})$ is 1. If the denominator is zero or negative, there are too few volumes. Without flow the factors have no value.

{{figure simple-exchanger-share | Steady heat flow of the volumes against that of an undivided exchanger, constant properties. The figure uses the equations of this section.}}

## Assumptions and limits

- **Given conductance.** `UA`, or the coefficients, do not follow the flow. They are inputs: write them as equations of the flow if it changes much.
- **No wall.** Only the fluids store heat. The outlet temperatures follow a change faster than in an exchanger with a heavy wall.
- **Linear pressure loss,** proportional to the flow.
- **Counter or parallel flow only.** With one volume both are the same.
- `Simple_HX_A` leaves out the resistance of the wall and of fouling.

## Use

- **Give `V_1` and `V_2`,** the volume of each fluid in the whole exchanger, and `UA`, or `surfaceArea`, `alpha_1` and `alpha_2` in `Simple_HX_A`. They have no default. With a conductance or a coefficient of zero no heat is exchanged.
- **Choose `nV`.** More volumes give a better course of a change. With `CF` from the formulas above, a small number gives the right steady heat flow. `CF` is an input: write it as an equation if flows change, and limit the flows in it to values above zero.
- **Give `R_1` and `R_2`,** the pressure loss over the flow in Pa/(kg/s). Otherwise they follow from the start values: the start pressure difference over the start flow, for the whole run. Equal start pressures give almost no loss: 1 Pa/(kg/s), and less for start flows above 1 kg/s. If the start flow is zero as well, they are 1000 and 2000 Pa/(kg/s). For a loss that grows with the square of the flow, keep them small and connect a [`NominalLoss`](../Fluid/FittingsAndResistances/NominalLoss.html) in front of the exchanger, with the pressure loss of that side at a known flow through all its tubes.
- **Start:** set `T_a_start_1` and `T_a_start_2`, and `energyDynamics_1 = FixedInitial` to hold them, as the specific enthalpy that follows from temperature and start pressure. By default they are only a proposal to the solver. Fluid 2 takes the setting of fluid 1.
- **Connections:** `port_a1` and `port_a2` are the inlets in the design direction. A fluid that flows backward turns counter flow into parallel flow.

## Example

A cooler with 10 L of hot and 20 L of cold water. After 200 s the hot water arrives 20 K hotter.

{{code simple-exchanger.mo}}

| | Hot water leaves at | Cold water leaves at | Heat flow |
| --- | --- | --- | --- |
| Before the step | 311.54 K | 304.23 K | 119.1 kW |
| 10 s after it | 317.0 K | 307.8 K | 164.4 kW |
| At the end | 320.16 K | 309.92 K | 166.7 kW |

By hand, the balances of 5 volumes on each side give the same temperatures before the step and at the end. An undivided exchanger transfers 129.8 kW and 181.7 kW. The formula for counter flow gives `CF` = 1.217, and with it the model transfers these values.
