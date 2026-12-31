---
title: Mass flow source
class: TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T
kind: component
summary: These models supply or take up a mass flow that you set, whatever the pressure is. A positive flow leaves the source and a negative flow makes it a sink.
limit: The flow is forced at any pressure. In a closed system the pressure then rises or falls until the run stops, and with a fluid of constant density there is no solution.
scope:
  code: Mass flow, temperature, composition and enthalpy, flow in both directions
none:
not_applicable:
  calculation: The models set a flow and a state. Nothing is divided in space or time.
  validation: The models set a condition that you choose. There is nothing to measure.
checks:
- kind: code
  what: "`MassFlowSource_T` with a flue gas: mass flow that falls from 2 to -2 kg/s"
  reference: Signal at the input, by hand
  test: TRANSFORMTest.Fluid.Sensors.Sensors_GasMixture
  vars: ["unitTests.x[1]"]
  page: utilities-and-sensors
- kind: code
  what: "`MassFlowSource_T` with water of 350 K: temperature of the water that leaves it. After the flow turns, the same check covers water of 420 K from `Boundary_pT`"
  reference: Temperature set at the boundary the water comes from, corrected with IAPWS-IF97 for the pressure loss up to the sensor
  test: TRANSFORMTest.Fluid.Sensors.Sensors_WaterWithTraces
  vars: ["unitTests.x[2]"]
  page: utilities-and-sensors
- kind: code
  what: "The same: specific enthalpy"
  reference: Steam tables IAPWS-IF97, calculated outside Modelica
  test: TRANSFORMTest.Fluid.Sensors.Sensors_WaterWithTraces
  vars: ["unitTests.x[3]"]
  page: utilities-and-sensors
- kind: code
  what: "The same: specific entropy"
  reference: Steam tables IAPWS-IF97, calculated outside Modelica
  test: TRANSFORMTest.Fluid.Sensors.Sensors_WaterWithTraces
  vars: ["unitTests.x[4]"]
  page: utilities-and-sensors
- kind: code
  what: "The same: trace substance"
  reference: Value set at the boundary the water comes from
  test: TRANSFORMTest.Fluid.Sensors.Sensors_WaterWithTraces
  vars: ["unitTests.x[5]"]
  page: utilities-and-sensors
- kind: code
  what: "`MassFlowSource_T` with moist air and with a flue gas of six components: mass fraction of one substance, flow in both directions"
  reference: Value set at the boundary the gas comes from
  test: TRANSFORMTest.Fluid.Sensors.MassFractionsTwoPort_Substance
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  unit: kg/kg
  page: utilities-and-sensors
- kind: code
  what: "Two `MassFlowSource_h` with 2 and 0.5 kg/s that join, and that take water up again: flow, specific enthalpy and trace substance of the sum"
  reference: Balances of mass, energy and trace substance, by hand
  test: TRANSFORMTest.Fluid.FittingsAndResistances.Links_WithoutStorage
  vars: ["unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]"]
  page: fitting-losses
- kind: code
  what: "`MassFlowSource_x` with a quality of 0.3 while the pressure rises, water and R134a: specific enthalpy of the fluid that leaves"
  reference: Steam tables IAPWS-IF97 for water, the equation of state in CoolProp for R134a
  test: TRANSFORMTest.Fluid.Boundaries.Boundaries_VaporQuality
  vars: ["unitTests.x[2]", "unitTests.x[4]"]
  page: utilities-and-sensors
- kind: code
  what: "Mass in a vessel that `MassFlowSource_x` fills with R134a"
  reference: "Balance of mass and energy with the equation of state in CoolProp, solved outside Modelica"
  test: TRANSFORMTest.Fluid.Boundaries.Boundaries_VaporQuality
  vars: ["unitTests.x[6]"]
  page: utilities-and-sensors
not_covered: |
  - The inputs for temperature, enthalpy, composition and trace substances: tests use some of them, but no listed check compares them.
  - `MassFlowSource_h` with media whose states are pressure and temperature.
  - The message for more than one connection with flow.
---
## Choosing

| Case | Class |
| --- | --- |
| Liquid, gas or superheated steam | `MassFlowSource_T` |
| Mixture of liquid and vapor, or an enthalpy is known | `MassFlowSource_h`. A mixture needs a medium with both phases, such as `StandardWater` |
| Mixture of liquid and vapor of known vapor quality, or saturated liquid or vapor | `MassFlowSource_x` |
| The pressure is known | not on this page: a [pressure boundary](Boundary_pT.html) |

## Equations

The flow $\dot m$ that you set leaves the source. At the ports it has the opposite sign, because the flow of a port is positive **into** its component:

$$\sum_i \dot m_{port,i} = -\dot m$$

Only one port carries flow.

The pressure $p$ is that of the connected component. The fluid that leaves has the enthalpy

$$h = h(p, T, X) \quad \text{in } \texttt{MassFlowSource\_T}, \qquad h = h_{set} \quad \text{in } \texttt{MassFlowSource\_h}$$

with the temperature `T`, the mass fractions `X` and the specific enthalpy `h`. Trace substances leave with the content `C`.

`MassFlowSource_x` takes a vapor quality $x$ (`x`) and calculates the enthalpy at the pressure of the connected component, so it follows this pressure:

$$h = h_{liq}(p) + x\,\bigl(h_{vap}(p) - h_{liq}(p)\bigr)$$

Below 0 the fluid is subcooled liquid and above 1 superheated vapor. At or below the pressure of the triple point, and at or above the critical pressure, the run stops with a message.

## Assumptions and limits

- **Any pressure is accepted,** except by `MassFlowSource_x`. A source of 0.01 kg/s of water at 20 °C into a full, closed volume of 1 m³ raises the pressure by 0.22 bar each second. With water of constant density such a model does not translate.
- **A sink takes what it is told,** also from an empty tank.
- **With a negative flow** temperature, enthalpy, composition and trace substances do not reach the system. They return if the flow turns, and must be valid at all times.
- **At the boiling point** `MassFlowSource_T` gives liquid or steam, never a mixture. Use `MassFlowSource_h` or `MassFlowSource_x`.
- **One connection with flow.** `nPorts` may be larger, for example to attach a one port sensor, but only one port may carry flow. Two flows stop the run with the message "FlowSource only supports one connection with flow". Split the flow behind the source instead. Each element of `ports` takes one connection.
- **Mass fractions** must not be negative and must add up to 1 within $10^{-10}$, or the run stops with a message.
- **A one port sensor on a port of its own** (`ports[2]`) shows the fluid of the source, also while the source takes fluid up. To read the fluid taken up, place a sensor with two ports in the line.

## Use

- **Set `Medium`** to the fluid of the connected component, and `nPorts = 1`. A graphical editor sets `nPorts` for you.
- **Connect it to something that sets the pressure:** a volume, a tank, or a pipe end that gives pressure. A resistance or a valve works too if the pressure is set on its other side. A source joined directly to another source does not translate.
- **Leave one pressure in the system.** A circuit needs a volume of compressible fluid, a tank or a [pressure boundary](Boundary_pT.html) that sets the level of the pressure.
- **Set `m_flow`.** The default is 0.
- **Flow that changes in time:** `use_m_flow_in = true` and a signal in kg/s. `use_T_in`, `use_h_in` or `use_x_in`, `use_X_in` and `use_C_in` do the same in K, J/kg, kg/kg and amount per kilogram of fluid. `X_in` needs all `Medium.nX` fractions, also the last one. The dialog value is then ignored.
- **Set the start flow of the connected pipe** (`m_flow_a_start`) to the flow of the source if the source is at `port_a`, and to its negative value at `port_b`. The start is then easier to solve.

## Example

A tank receives 2 kg/s of water. A consumer takes 1.5 kg/s, and 2.5 kg/s after 600 s. Its source has a negative flow.

{{code mass-flow-source.mo}}

The level rises from 1.00 m to 1.30 m at 600 s, and falls to 1.15 m at 900 s. By hand: 0.5 kg/s for 600 s are 300 kg, or 0.30 m³ on an area of 1 m².
