---
title: Pressure boundary
class: TRANSFORM.Fluid.BoundaryConditions.Boundary_pT
kind: component
summary: These models end a fluid system at a pressure that you set. They supply or take up any amount of fluid. The mass flow follows from the connected components.
limit: With a given pressure, temperature, composition and trace substances belong to the fluid that leaves the boundary. While fluid flows in, they have no effect.
scope:
  code: Pressure, temperature, enthalpy, entropy and trace substances, flow in both directions
none:
not_applicable:
  calculation: The models set a state. Nothing is divided in space or time.
  validation: The models set a condition that you choose. There is nothing to measure.
checks:
- kind: code
  what: "`Boundary_pT` with water of 5 bar and 420 K: temperature of the water that leaves it. Before the flow turns, the same check covers water of 350 K from `MassFlowSource_T`"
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
  what: "`Boundary_pT` with moist air and with a flue gas of six components: mass fraction of one substance, flow in both directions"
  reference: Value set at the boundary the gas comes from
  test: TRANSFORMTest.Fluid.Sensors.MassFractionsTwoPort_Substance
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  unit: kg/kg
  page: utilities-and-sensors
- kind: code
  what: "`Boundary_ph` with water of 8 bar: specific enthalpy of the water that passes it, flow in both directions"
  reference: Enthalpies set at the two boundaries, 400 and 500 kJ/kg
  test: TRANSFORMTest.Fluid.FittingsAndResistances.Links_WithoutStorage
  vars: ["unitTests.x[5]"]
  page: fitting-losses
- kind: code
  what: "`FixedBoundary` with a given density: pressure of air at 2.5 kg/m³ and 350 K, times the opening of a valve"
  reference: Ideal gas law by hand
  test: TRANSFORMTest.Fluid.Valves.ValveLinear_Boundaries
  vars: ["unitTests.x[1]"]
  page: check-stop-valves
- kind: code
  what: "`FixedBoundary` with a given density: pressure of wet steam at 5 kg/m³ and 2600 kJ/kg, times the opening of a valve"
  reference: Steam tables IAPWS-IF97, calculated outside Modelica
  test: TRANSFORMTest.Fluid.Valves.ValveLinear_Boundaries
  vars: ["unitTests.x[4]"]
  page: check-stop-valves
- kind: code
  what: "`Boundary_px` with a quality from -0.2 to 1.2, water at the saturation pressure of 400 K and R134a at 7 bar: specific enthalpy of the fluid that leaves"
  reference: Steam tables IAPWS-IF97 for water, the equation of state in CoolProp for R134a
  test: TRANSFORMTest.Fluid.Boundaries.Boundaries_VaporQuality
  vars: ["unitTests.x[1]", "unitTests.x[3]"]
  page: utilities-and-sensors
- kind: code
  what: "Pressure of a vessel that `Boundary_px` fills with R134a through a resistance"
  reference: "Balance of mass and energy with the equation of state in CoolProp, solved outside Modelica"
  test: TRANSFORMTest.Fluid.Boundaries.Boundaries_VaporQuality
  vars: ["unitTests.x[5]"]
  page: utilities-and-sensors
not_covered: |
  - The inputs for composition and enthalpy, `X_in` and `h_in`.
  - `Boundary_ph` with media whose states are pressure and temperature, and `Boundary_pT` close to the boiling point.
  - The messages for wrong mass fractions, for a density given to a fluid of constant density, and for two connections to one port.
---
## Choosing

| Case | Class |
| --- | --- |
| Liquid, gas or superheated steam | `Boundary_pT` |
| Mixture of liquid and vapor, or an enthalpy is known | `Boundary_ph`. A mixture needs a medium with both phases, such as `StandardWater` |
| Mixture of liquid and vapor of known vapor quality, or saturated liquid or vapor | `Boundary_px` |
| The density is known instead of the pressure, all values constant | `FixedBoundary` |
| The mass flow is known | not on this page: a [mass flow source](MassFlowSource_T.html) |

## Equations

All ports have the pressure $p$ of the boundary. The fluid that leaves through a port has the enthalpy that belongs to the values set:

$$h = h(p, T, X) \quad \text{in } \texttt{Boundary\_pT}, \qquad h = h_{set} \quad \text{in } \texttt{Boundary\_ph}$$

$T$ is the temperature `T`, $X$ the mass fractions `X` and $h_{set}$ the specific enthalpy `h`. `Boundary_px` takes a vapor quality $x$ (`x`) and the enthalpies of saturated liquid and vapor at the pressure $p$:

$$h = h_{liq}(p) + x\,\bigl(h_{vap}(p) - h_{liq}(p)\bigr)$$

Trace substances leave with the content `C`. The mass flow of each port is free. It can go in either direction and differ from port to port.

`FixedBoundary` with `use_p = false` calculates the pressure from the density `d` and the temperature or the enthalpy. These then act on the pressure in both flow directions.

## Assumptions and limits

- **Unlimited supply.** Nothing that happens in the system changes the pressure of the boundary. For a tank that empties or a pressure that reacts, use a [volume](../Volumes/SimpleVolume.html) or a tank.
- **Fluid that flows in disappears.** The boundary does not mix it with its own fluid. When the flow turns, the boundary gives off its own fluid at once.
- **No velocity and no height.** The pressure is the static pressure at the port. A pipe that starts at a large vessel needs an [entrance](../FittingsAndResistances/Entrance.html) for the loss there.

| Input | What happens |
| --- | --- |
| Mass fractions that do not add up to 1 within $10^{-10}$, or a negative one | The run stops with a message |
| Two connections to one element of `ports` | The run or the translation stops with a message |
| A density for a fluid whose density does not depend on the pressure (`Medium.singleState = true`), such as `ConstantPropertyLiquidWater` | The run stops with a message |
| A density for another liquid | Runs, but a small error in the density is a large error in the pressure |
| A vapor quality at or below the pressure of the triple point, or at or above the critical pressure | The run stops with a message |
| A vapor quality below 0 or above 1 | Subcooled liquid or superheated vapor: the equation goes on along the same line |
| Temperature at the boiling point in `Boundary_pT` | Liquid or steam, but never a mixture. Water at 1 bar jumps from 0.41 to 2.68 MJ/kg between 372 and 373 K |

## Use

- **Connect it to something that sets the flow:** a resistance, a valve, a pump that follows a head curve, or a pipe end that gives flow. A pump that sets its outlet pressure, such as `Pump_PressureBooster`, needs a resistance in between. Two pressure boundaries joined directly do not translate. The page on [connectors](../Interfaces/FluidPort_Flow.html) shows how to tell the ports apart.
- **`nPorts`** is the number of connections. A graphical editor counts them for you; in text set it yourself and connect `ports[1]`, `ports[2]` and so on.
- **Set `Medium`** to the same fluid as in the connected component.
- **Values that change in time:** switch on `use_p_in`, `use_T_in` or `use_h_in`, `use_X_in`, `use_C_in` and connect a signal in SI units: Pa, K, J/kg, kg/kg, and for trace substances the amount per kilogram of fluid. `X_in` needs all `Medium.nX` fractions, also the last one. The dialog value is then ignored. `FixedBoundary` has no inputs.
- **Saturated or wet fluid:** `Boundary_px` with `x`, or `use_x_in = true` and a signal. If the temperature of the saturation is known instead of the pressure, set `p = Medium.saturationPressure(T)`, with the name of your medium.
- **Subcooling or superheat in kelvin:** `Boundary_pT` with `T = Medium.saturationTemperature(p) - dT`, or `+ dT` for vapor.
- **Set the temperature also at an outlet.** If the flow turns at the start or during a transient, the fluid that comes back has this temperature. The default is that of the fluid, 20 °C for most.
- **A jump of the pressure** cannot be connected to a volume or to a pipe end that gives pressure. Put a resistance in between.

## Example

A hot and a cold reservoir are joined by a line whose flow is proportional to the pressure drop. The pressure of the hot one falls from 3 to 1 bar, and the cold one stays at 2 bar.

{{code pressure-boundary.mo}}

The flow falls from 10 to -10 kg/s and turns at 50 s. The sensor shows 80 °C before and 20 °C after: each reservoir gives its temperature only to the water that leaves it. Within 0.0001 kg/s of zero flow the sensor passes smoothly from one to the other.

## Implementation

- **Fluids that calculate with pressure and enthalpy, such as water:** `Boundary_pT` converts the temperature to an enthalpy. The temperature read back can differ from the one set by a few hundredths of a kelvin, 0.023 K for water of 20 °C at 2 bar, because the steam tables use separate formulas for the two directions.
