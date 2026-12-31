---
title: Fluid sensors
class: TRANSFORM.Fluid.Sensors.TemperatureTwoPort
kind: component
summary: These sensors read pressure, temperature, flow and other properties of a fluid and give them as a signal. They are ideal, so they add no volume, no pressure loss and no delay.
limit: A sensor with one port shows the mixture of all fluid that arrives at its connection. To read one stream before it mixes, put a sensor with two ports into its line.
scope:
  code: 19 of the 21 sensors in water or gas mixtures, most with flow in both directions
none:
not_applicable:
  calculation: The sensors evaluate a property. Nothing is divided in space or time.
  validation: The sensors are ideal and stand for no real instrument.
checks:
- kind: code
  what: "Water of 350 and 420 K, flow in both directions: pressure in the line and pressure difference along a resistance"
  reference: Resistance times flow, by hand
  test: TRANSFORMTest.Fluid.Sensors.Sensors_WaterWithTraces
  vars: ["unitTests.x[1]", "unitTests.x[7]"]
  page: utilities-and-sensors
- kind: code
  what: "The same: temperature in the line and density at a connection"
  reference: Steam tables IAPWS-IF97 at the pressure of the sensor, outside Modelica
  test: TRANSFORMTest.Fluid.Sensors.Sensors_WaterWithTraces
  vars: ["unitTests.x[2]", "unitTests.x[8]"]
  page: utilities-and-sensors
- kind: code
  what: "The same: specific enthalpy in the line and at a connection, trace substance, and its smooth change within `m_flow_small` of zero flow"
  reference: Steam tables, values at both boundaries and the cubic below, by hand
  test: TRANSFORMTest.Fluid.Sensors.Sensors_WaterWithTraces
  vars: ["unitTests.x[3]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[9]"]
  page: utilities-and-sensors
- kind: code
  what: "The same: specific entropy"
  reference: Steam tables IAPWS-IF97, outside Modelica
  test: TRANSFORMTest.Fluid.Sensors.Sensors_WaterWithTraces
  vars: ["unitTests.x[4]"]
  page: utilities-and-sensors
- kind: code
  what: "Flue gas that joins another stream: mass flow rate in one line, pressure at the junction"
  reference: Balances by hand
  test: TRANSFORMTest.Fluid.Sensors.Sensors_GasMixture
  vars: ["unitTests.x[1]", "unitTests.x[6]"]
  page: utilities-and-sensors
- kind: code
  what: "The same: mass fractions in one line; mass fraction, density and temperature of the mixture at the junction"
  reference: Balances of substances and energy and the ideal gas law, by hand
  test: TRANSFORMTest.Fluid.Sensors.Sensors_GasMixture
  vars: ["unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[7]"]
  page: utilities-and-sensors
- kind: code
  what: "Water at connections of two to four streams, one port and two port sensors: specific enthalpy and trace substance. In two of the three cases the water stops, with equal streams, and flows back"
  reference: Balances at each connection, by hand
  test: TRANSFORMTest.Fluid.Sensors.Sensors_ZeroFlow
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[7]", "unitTests.x[8]"]
  page: utilities-and-sensors
- kind: code
  what: "The same: temperature where three streams meet"
  reference: Balance by hand
  test: TRANSFORMTest.Fluid.Sensors.Sensors_ZeroFlow
  vars: ["unitTests.x[5]"]
  page: utilities-and-sensors
- kind: code
  what: "Temperature difference between two fluids that changes its sign, both settings of `refPort_a`"
  reference: By hand
  test: TRANSFORMTest.Fluid.Sensors.RelativeTemperature_Signs
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: utilities-and-sensors
- kind: code
  what: "Mass fraction of one substance in moist air and in a flue gas, flow in both directions"
  reference: Value of the boundary the gas comes from
  test: TRANSFORMTest.Fluid.Sensors.MassFractionsTwoPort_Substance
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  unit: kg/kg
  page: utilities-and-sensors
- kind: code
  what: "Numbers for the icon before rounding: volume flow rate in ft³/min, pressure in psi and specific entropy in cal/(g·K), water of constant properties"
  reference: By hand
  test: TRANSFORMTest.Fluid.Sensors.DisplayUnits_Choices
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: unit-conversions
not_covered: |
  - `TemperatureTwoPort` and `DensityTwoPort`: `PressureTemperatureTwoPort` has the same equations for the temperature and is checked.
  - `VolumeFlowRate` in a fluid whose density changes.
  - `allowFlowReversal = false`.
  - The messages for a substance that the fluid does not have.
---
## Choosing

| Kind | What it shows | Classes |
| --- | --- | --- |
| One port | The mixture of all fluid that arrives at a connection. No line has to be opened | `Temperature`, `Pressure`, `PressureTemperature`, `Density`, `SpecificEnthalpy`, `SpecificEntropy`, `MassFractions`, `TraceSubstances` |
| Two ports | The fluid that passes in a line | The same names with `TwoPort`, except for the pressure alone. `MassFractionsTwoPort_multi` and `TraceSubstancesTwoPort_multi` give all independent mass fractions or all trace substances at once |
| Two ports, flow | Flow from `port_a` to `port_b` | `MassFlowRate`, `VolumeFlowRate` |
| Relative | Difference between two places. No fluid passes | `RelativePressure`, `RelativeTemperature` |

## Equations

### Two ports

The sensor compares the fluid that comes from `port_a`, with the property $y_a$, and the fluid that comes from `port_b`, with $y_b$. $\dot m$ is the flow from `port_a` to `port_b`:

$$y = \begin{cases} y_a & \dot m > \dot m_{small} \\ \dfrac{y_a + y_b}{2} + \dfrac{y_a - y_b}{4}\,(3x - x^3) & |x| \le 1, \quad x = \dot m/\dot m_{small} \\ y_b & \dot m < -\dot m_{small} \end{cases}$$

$\dot m_{small}$ is `m_flow_small`, 0.0001 kg/s by default. With 0 the signal jumps. `VolumeFlowRate` divides the mass flow by the density found in this way.

### One port

The sensor takes no fluid. It shows the property of the mixture of all streams $i$ that flow into the connection:

$$h = \frac{\sum \dot m_i\, h_i}{\sum \dot m_i}$$

$h$ is the specific enthalpy. Mass fractions and trace substances mix in the same way. Temperature, density and entropy follow from the pressure and from this mixture.

### Relative

`RelativePressure` gives $p_a - p_b$. `RelativeTemperature` gives $T_a - T_b$, or $T_b - T_a$ with `refPort_a = false`. On the icons, + marks the port whose value counts positive and – the one that is subtracted.

## Assumptions and limits

- **No delay.** The signal follows the fluid at once, unlike a real thermometer. The example adds a delay.
- **No flow, several fluids.** At rest the mixture at a one port or relative sensor is not defined, and tools may show different values. If the reading matters at rest, connect the sensor to a volume.
- **A one port sensor can jump** when the flow turns. If a controller or an event reads the signal, use two ports.
- **Volume flow** is at the pressure and temperature of the fluid, not at standard conditions.
- **Trace substances** are given per kilogram of fluid, not per cubic meter.

## Use

{{figure mixing-sensors | Three lines meet at a junction. A gives off water of 80 °C, B of 20 °C and C of 50 °C. The heat capacity is constant. The figure uses the equations of the sensors.}}

- **Place.** A one port sensor belongs to the whole connection, not to the line it is drawn next to. In the figure, the sensor at the junction never shows the water of line A alone while B also flows in.
- **Set `Medium`** to the fluid of the connected components. A relative sensor has one `Medium` for both ports; for two fluids subtract the signals of two sensors.
- **Pressure is the same** for both kinds, because a connection has one pressure.
- **Keep `allowFlowReversal = true`** unless the flow can never turn. `false` does not stop a flow from `port_b`: the sensor then goes on showing the properties of the fluid of `port_a`, and components next to it can also read the wrong side. OpenModelica gives a warning in this case.
- **Substances.** `substanceName` must be one of `Medium.substanceNames` or `Medium.extraPropertiesNames`; the defaults are `"water"` and `"CO2"`. In a mixture whose last mass fraction is the rest to 1, such as moist air, the last substance cannot be chosen: subtract the others from 1. A wrong name stops the run with a message.
- **Several values in the diagram.** `TraceSubstancesTwoPort_multi` and `MassFractionsTwoPort_multi` show one value on the icon, chosen with `iDisplay`. For more, place a number display, [`displayReal`](../../Utilities/Visualizers/DynamicGraph.html), for each beside the sensor, with `val = sensor.C[2]`, for mass fractions `val = sensor.Xi[2]`, or a multiple of it.
- **Units.** The signal is in SI units. `iconUnit` changes only the number on the icon. `Pressure` shows MPa on the icon by default, temperatures °C.
- **`m_flow_small`.** Raise it if the flow swings around zero and the signal drives something that reacts to every change.

## Example

Hot and cold water join. After 10 s the flow of hot water doubles.

{{code fluid-sensors.mo}}

The sensor in the line shows 80 °C all the time. The sensor at the junction shows 40 °C and then 50 °C, the mixture of 1 or 2 kg/s at 80 °C and 2 kg/s at 20 °C. The slow thermometer has reached 46.3 °C at 20 s.

## Implementation

- **Ports of the one port and relative sensors** are declared with a flow that is never negative. A tool then leaves them out of the mixture, so the sensor does not change what the components at the same connection see, also at rest.
