---
title: Separators for trace substances
class: TRANSFORM.Fluid.TraceComponents.TraceSeparator
kind: component
summary: These models take a given share of each trace substance out of a fluid that passes. The first hands it to a second fluid, such as helium that strips a gas from molten salt. The second only removes it.
limit: The share is an input. The models do not calculate it from the size of a stripper, the bubbles or the solubility.
scope:
  code: Balances by hand, also with stopped flow
not_applicable:
  calculation: The models are balances. Nothing is divided in space.
none:
  validation: The share is an input. Take it from a measurement or a calculation of your own separator.
checks:
- kind: code
  what: "`SimpleSeparator`: concentration after it and the amount it takes, water with three substances, 2 to 4 kg/s"
  reference: Balance of each substance, by hand
  test: TRANSFORMTest.Fluid.TraceSubstances.Separators_Fractions
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: trace-substances
- kind: code
  what: "`TraceSeparator`: water that goes on, and concentrations or flows of the substances in it and in the water that leaves at the side, two substances moved and one kept"
  reference: Balance of each substance, by hand
  test: TRANSFORMTest.Fluid.TraceSubstances.Separators_Fractions
  vars: ["unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]"]
  page: trace-substances
- kind: code
  what: "The same: concentrations in the helium, where both substances become one"
  reference: Balance of each substance, by hand
  test: TRANSFORMTest.Fluid.TraceSubstances.Separators_Fractions
  vars: ["unitTests.x[8]", "unitTests.x[9]"]
  page: trace-substances
- kind: code
  what: "Both separators while the water stops for 0.3 s and starts again: concentrations, amount removed, and amount that left with the helium"
  reference: Balance of each substance, by hand
  test: TRANSFORMTest.Fluid.TraceSubstances.Separators_StoppedFlow
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]"]
  page: trace-substances
- kind: code
  what: "`TraceSeparator` with helium that stops and starts, with a quarter of `m_flow_small_carrier`, and without helium"
  reference: Equations of this page and balance of the amounts, by hand
  test: TRANSFORMTest.Fluid.TraceSubstances.Separators_StoppedCarrier
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]"]
  page: trace-substances
- kind: code
  what: "`TraceSeparator` without `port_sepFluid`: concentration of one substance in the fluid, and of another in the carrier"
  reference: "Balance of each substance, by hand"
  test: TRANSFORMTest.Fluid.TraceSubstances.AdsorberBeds_StoppedFlow
  vars: ["unitTests.x[5]", "unitTests.x[6]"]
  page: adsorber-beds
- kind: code
  what: "Both separators with a reversed flow, which they pass on without separating: temperature where it meets a second flow, and concentrations"
  reference: "Mixing of the two flows, by hand"
  test: TRANSFORMTest.Fluid.TraceSubstances.Separators_ReversedFlow
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]"]
  page: trace-substances
- kind: code
  what: "`SimpleSeparator` as a cold trap whose fractions follow the temperature: concentration of four substances behind it while the gas cools from 300 to 29 K"
  reference: Concentrations before and behind each step of `eta`, by hand
  test: TRANSFORMTest.Fluid.TraceSubstances.ColdTrap_Balance
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]"]
  page: trace-substances
- kind: code
  what: "The same: amount in the volume that collects the substances, in the gas and in the outflow, together"
  reference: Amount supplied since the start, by hand
  test: TRANSFORMTest.Fluid.TraceSubstances.ColdTrap_Balance
  vars: ["unitTests.x[5]"]
  page: trace-substances
not_covered: |
  - Fluid and carrier of `TraceSeparator` that flow backward at the same time.
---
## Choosing

| Case | Class |
| --- | --- |
| The substances go into a second fluid | `TraceSeparator` |
| The substances leave the model, such as in a filter | `SimpleSeparator` |

If the substances are held and decay, use an [adsorber bed](TraceDecayAdsorberBed.html).

## Equations

{{figure separator-ports | Ports of TraceSeparator.}}

The fluid enters with the mass flow $\dot m$ and the concentration $C_i$ of substance $i$, an amount per kg of fluid. The share $\eta_i$ (`eta`) of it is taken out, so the fluid leaves with

$$C_i^{out} = C_i\,(1 - \eta_i)$$

In `TraceSeparator` the carrier with the mass flow $\dot m_c$ takes up what was removed. The concentration of a substance in it rises by

$$\Delta C_c = \frac{\dot m}{\dot m_c} \sum_i \eta_i\, C_i$$

The sum covers all substances $i$ that become this substance of the carrier. `SimpleSeparator` reports the removed amounts as `mC_flows_sep`.

Enthalpy and composition of each fluid do not change, and neither does the pressure between inlet and outlet. `port_sepFluid` has the pressure of the part connected to it. With little or no carrier flow, the share is smaller than `eta` (see Implementation).

## Assumptions and limits

- **Design direction only.** Both fluids must enter at `port_a` and `port_a_carrier`. If one of them flows backward, nothing is taken out: each fluid keeps its substances, and a warning says so.
- **No heat** passes between the two fluids, and neither loses pressure.
- **The carrier does not get heavier.** A trace substance has no mass of its own. If you remove much of a fluid, model it as a component of a mixture.
- **Little or no carrier flow.** Below `m_flow_small_carrier` ($10^{-9}$ kg/s) less than `eta` goes over, and nothing at rest. What is not taken over stays in the fluid.

## Use

- **`SimpleSeparator`:** `eta` has one value for each trace substance of the medium. In both models it must lie between 0 and 1, or the run stops with a message.
- **`TraceSeparator`:** `iSep` lists the numbers of the substances to remove, in the order of `extraPropertiesNames` of `Medium`, each only once. `eta` and `iCar` have one entry for each of them; `iCar` holds the number the substance has in `Medium_carrier`. Two entries of `iCar` may be equal: the amounts are added.
- **A fraction that depends on temperature, pressure or another variable:** give `eta` an expression. A smooth step around the trapping temperature of each substance is `eta = {Modelica.Fluid.Utilities.regStep(volume.medium.T - T_trap[i], eta_warm[i], eta_cold[i], dT) for i in 1:Medium.nC}` with the temperature of the volume before the separator. The example `ColdTrap_Test` in the library shows it for helium that cools down.
- **Using what `SimpleSeparator` removes:** `mC_flows_sep` is the flow of each substance out of the fluid. Give it to another component, for example `mC_gen = separator.mC_flows_sep` in a volume, which then holds the inventory. If a second fluid carries the substances away, use `TraceSeparator`.
- **Set `iSep` of `TraceSeparator`.** The default is `{2,3}`. By default all of the listed substances are removed (`eta` = 1).
- **Both media count amounts the same way.** If one counts atoms and the other moles, the amounts in the carrier are wrong.
- **Fluid drawn off:** `m_flow_sepFluid` leaves at `port_sepFluid`, with the concentrations after the separation. Keep it between zero and the flow that enters, also while the flow stops; outside this range a warning comes. If nothing is drawn off, set `use_port_sepFluid = false`: the port then disappears. Connect a port that is shown to a part that holds a pressure.

## Example

Helium strips 90 % of the tritium from water. The iodine in the water has no entry in `iSep` and stays.

{{code trace-separators.mo}}

The tritium in the water falls from 5·10⁻⁸ to 5·10⁻⁹ mol/kg. The helium leaves with 9·10⁻⁶ mol/kg: 9·10⁻⁸ mol/s in 0.01 kg/s.

## Implementation

Below `m_flow_small_carrier` the share taken over is $\eta\, x^2 (3 - 2x)$, with $x$ the carrier flow over this value. It falls smoothly to zero, so the carrier may stop and start. A tiny carrier flow gets a huge concentration. If that disturbs the solver, raise `m_flow_small_carrier`.
