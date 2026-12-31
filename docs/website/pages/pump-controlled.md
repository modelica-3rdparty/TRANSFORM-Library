---
title: Pump with curves, flow from head
class: TRANSFORM.Fluid.Machines.Pump_Controlled
kind: component
summary: These models calculate a centrifugal pump in normal running from the curves of its data sheet. The flow follows from the head, so the pump acts like a resistance between two pressures. Two ideal pumps that only fix a flow or a pressure are on this page too.
limit: For normal pumping of liquids. Below 5 % of the nominal speed and in reverse flow, a warning says that the results are not those of a real pump.
scope:
  code: Flow and power curves, affinity laws, check valve, start, trip and stop
  calculation: No refinement of the time step recorded
  validation: No measurement of a real pump compared yet
none:
  calculation: No refinement of the time step has been recorded. The pumps have no division in space, so only the error in time is left. Repeat a run with a tenfold smaller solver tolerance and compare speed and flow.
  validation: No measurement of a real pump has been compared yet. Compare flow and shaft power of your model with points of the data sheet that you did not enter.
checks:
- kind: code
  what: "Volume flow with the default curve: pressure rise up to 2 times, speed up to 4 times and diameter up to 3 times the nominal value"
  reference: Cubic through the three points and affinity laws by hand
  test: TRANSFORMTest.Fluid.Machines.PumpCurve_SplineExample
  vars: ["unitTests.x[1]"]
  page: pump-flow-curve-check-valve
- kind: code
  what: "Flow with a check valve: difference to the forward flow of the same pump without one, valve open and closed. Largest flow 18.6 kg/s"
  reference: The same pump without a check valve, and zero flow
  test: TRANSFORMTest.Fluid.Machines.Pump_Controlled_CheckValve
  vars: ["unitTests.x[3]", "unitTests.x[4]"]
  unit: kg/s
  page: pump-flow-curve-check-valve
- kind: code
  what: "Shaft power at 80 % speed with the default curves, flows from 0.1 to 1.4 of the similar flow"
  reference: Curves and affinity laws, calculated outside the library
  test: TRANSFORMTest.Fluid.Machines.Pump_DefaultPower
  vars: ["unitTests.x[2]"]
  page: pump-power-curves
- kind: code
  what: "Head and power at half speed: deviation from the affinity laws"
  reference: Affinity laws, exponents 2 and 3
  test: TRANSFORMTest.Fluid.Machines.Pump_SpeedAffinity
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  unit: "%"
  scale: 100
  page: pump-power-curves
- kind: code
  what: "Head and power with the impeller trimmed to 0.9: deviation from the trimming law"
  reference: Trimming law, exponents 2 and 3
  test: TRANSFORMTest.Fluid.Machines.Pump_ImpellerTrim
  vars: ["unitTests.x[3]", "unitTests.x[4]"]
  unit: "%"
  scale: 100
  page: pump-power-curves
- kind: code
  level: system
  what: "Speed, flow and shaft torque of Pump_Mechanical started from rest by a constant torque"
  reference: Balances of shaft and flow, integrated outside the library
  test: TRANSFORMTest.Fluid.Machines.Pump_StartFromRest
  vars: ["unitTests.x[2]", "unitTests.x[4]", "unitTests.x[6]"]
  page: pump-energy-balance
- kind: code
  level: system
  what: "Speed and flow of Pump_Mechanical started from rest while water already flows forward or backward"
  reference: Balances of shaft and flow, integrated outside the library
  test: TRANSFORMTest.Fluid.Machines.Pump_StartInFlow
  vars: ["unitTests.x[3]", "unitTests.x[4]", "unitTests.x[7]", "unitTests.x[8]"]
  page: pump-energy-balance
- kind: code
  level: system
  what: "Speed of Pump_Mechanical after a motor trip against 1.5 bar, efficiency 0.8, back pressure 1000 Pa higher from 100 s on"
  reference: Balances of shaft and flow, integrated outside the library
  test: TRANSFORMTest.Fluid.Machines.Pump_TripAtRest
  vars: ["unitTests.x[2]"]
  page: pump-energy-balance
- kind: code
  what: "Flow past the ends of the spline and table curves while the speed falls to zero, 15 and 20 m of head against the pump, 8 m with it and none. Flows up to 30 l/s"
  reference: Straight line and flow resistance, calculated outside the library
  test: TRANSFORMTest.Fluid.Machines.Pump_FlowPastCurve
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]"]
  unit: l/s
  page: pump-flow-curve-check-valve
- kind: code
  what: "Flow with Flow.Quadratic at nominal speed, half speed and at rest, 0.5 bar against and with a pump of 2 bar, also with a 1.2 times larger impeller"
  reference: Affinity laws and flow resistance by hand
  test: TRANSFORMTest.Fluid.Machines.Pump_ZeroSpeed
  vars: ["unitTests.x[1]", "unitTests.x[3]", "unitTests.x[4]"]
  page: pump-flow-curve-check-valve
- kind: code
  what: "Temperature of water driven backward through Pump_Controlled at rest with 50 bar of loss"
  reference: Water throttled at constant enthalpy, IAPWS-95
  test: TRANSFORMTest.Fluid.Machines.Pump_PowerAtRest
  vars: ["unitTests.x[2]"]
  unit: K
  page: pump-energy-balance
- kind: code
  what: "Shaft power and power taken by the water in Pump_Mechanical, from rest to 10 % of the nominal speed, reverse flow"
  reference: Head curve, efficiency and the equations of this page by hand
  test: TRANSFORMTest.Fluid.Machines.Pump_PowerAtRest
  vars: ["unitTests.x[4]", "unitTests.x[6]", "unitTests.x[10]"]
  page: pump-energy-balance
- kind: code
  what: "Flow and trace substance through Pump_PressureBooster, forward and backward"
  reference: Balances by hand
  test: TRANSFORMTest.Fluid.FittingsAndResistances.Links_WithoutStorage
  vars: ["unitTests.x[2]", "unitTests.x[4]"]
  page: fitting-losses
- kind: code
  what: "Flow through Pump_PressureBooster with a set pressure rise, from a parameter and from an input that reverses the flow, also in a closed loop, and with a set outlet pressure"
  reference: Pressure difference over resistance by hand
  test: TRANSFORMTest.Fluid.Machines.PressureBooster_Rise
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]"]
  unit: kg/s
  page: fitting-losses
not_covered: |
  - Measurements of a real pump.
  - `Pump_SimpleMassFlow` on its own. It only passes on the flow that you set.
  - The heat balance with the optional ports against an outside reference.
  - A shaft that turns backward.
  - A volume (`V` above 0) with balances that start in steady state.
---
## Choosing

| Case | Class |
| --- | --- |
| The pump holds a speed, a flow, a pressure or a pressure rise, and speed and power matter | `Pump_Controlled` |
| A motor or another part drives the pump through a shaft, and it stays in normal running | `Pump_Mechanical` |
| Only the outlet pressure or the pressure rise is known, and power and heating do not matter | `Pump_PressureBooster` |
| Only the flow is known, and power and heating do not matter | `Pump_SimpleMassFlow` |

For a trip, reverse flow or reverse rotation use the [four-quadrant pump](Pump_FourQuadrant.html). [`Pump`](Pump.html) does the same work with curves the other way round, head from flow.

## Equations

The characteristics hold the data of one pump at `N_nominal` and `diameter_nominal`. With $n = N/N_{nom}$, $d = D/D_{nom}$ and the head $H$:

$$H = \frac{p_b - p_a}{\rho_a\, g}, \qquad \dot V = n\, d^{\,3}\, f\!\left(\frac{H}{n^2 d^{\,2}}\right), \qquad \dot m = \rho_a \dot V$$

$f$ is the curve of flow over head and $\rho_a$ the density at `port_a`. With `impellerScaling = Trimmed` the exponent 3 becomes 1.

Shaft power $W$ of one pump, from the efficiency $\eta$ or from a power curve $f_W$ (`use_powerCharacteristic = true`):

$$W = \frac{|\dot m|\, (p_b - p_a)}{\rho_a\, \eta} \qquad \text{or} \qquad W = n^3 d^{\,5}\, \frac{\rho_a}{\rho_{nom}}\, f_W\!\left(\frac{\dot V}{n\, d^{\,3}}\right)$$

With `Trimmed` the exponent 5 becomes 3. All shaft power goes into the fluid: $h_b = h_a + W/\dot m$ in steady forward flow.

Below 5 % of the nominal speed these powers are multiplied by $(n/0.05)^2$: a pump at rest takes no power. The $W$ that follows from an efficiency changes its sign smoothly in a reverse flow below twice `m_flow_small`, and is 0 at `m_flow_small` (1 % of the nominal flow). So a pump on a shaft can stay at zero flow after a trip.

`Pump_Mechanical` gives one pump the torque $\tau = W/\omega$. Below 5 % of the nominal speed it falls to 0 with the speed, so that a shaft can start from rest.

`Pump_PressureBooster` sets $p_b$, or with `use_dp = true` the rise $p_b - p_a$, and `Pump_SimpleMassFlow` sets $\dot m$. Both leave the enthalpy unchanged.

## Assumptions and limits

- **Normal running only.** A warning appears below 5 % of `N_nominal` and in reverse flow above `m_flow_small`. With a shaft and an efficiency it also appears near zero flow. The run goes on. The lowest set speed that the pump takes is 0.001 rpm.
- **Reverse flow without a check valve.** Above the head at zero flow the water flows backward through the pump, against a flow resistance that follows from the ends of the curve. A stopped pump with the default curve passes 1.06 times its nominal flow backward at its nominal pressure rise. A check valve prevents this.
- **Efficiency must stay above 0.** The run stops when the efficiency curve gives 0 or less. The default points of the quadratic curves give 0 at zero flow.
- **Near zero flow without a volume.** With `V = 0`, a power curve and a flow below `m_flow_small`, the outlet temperature is not physical. `W_lost` reports the power that the flow does not carry away. The same holds for heat through the heat port, with `Q_lost`.
- **Liquids.** The density at `port_a` stands for the whole pump. For gases use a compressor model.
- **No inertia and no cavitation.** Connect an inertia to `shaft`.

## Use

### Zero flow and check valve

{{figure shut-off-flow | Default curve of Flow.PerformanceCurve. Its flow is zero at twice the nominal pressure rise; this limit falls with the square of the speed.}}

### Data

- Give `dp_nominal`, `m_flow_nominal`, `N_nominal` and `d_nominal`. By default all but the speed follow the start values, and the start flow is 0 kg/s.
- `FlowChar` offers these curves. Each head must have one flow, and `checkValve` is a parameter of the curve:

| `FlowChar` | Data | Check valve |
| --- | --- | --- |
| `Flow.PerformanceCurve` | Points of head and volume flow, in rising order of head | `checkValve` |
| `Flow.PerformanceCurve_table` | The same as one table with two columns | `checkValve` |
| `Flow.CombiTableCurve` | The same table, read with another smooth curve. Empty by default | None |
| `Flow.Quadratic` | Head at zero flow, above the nominal one and by default 2 times that. | `checkValve` |

- `EfficiencyChar` is by default a constant efficiency. `PowerChar` is by default a constant power of 0 W, so choose one if you set `use_powerCharacteristic = true`. The default points of `Power.PerformanceCurve` fit the default flow curve; with `Flow.Quadratic` they give an efficiency of up to 1.04.
- Curves of one pump class do not fit the other: these are in `Machines.BaseClasses.PumpCharacteristics`, those of `Pump` in `ClosureRelations.PumpCharacteristics.Models`.

### Set point

With `use_port = true` the set point comes in at `inputSignal` and is multiplied by `k_inputSignal`.

| `controlType` | Set point | Unit |
| --- | --- | --- |
| `"RPM"` | Speed | rpm |
| `"m_flow"` | Mass flow of one pump | kg/s |
| `"pressure_a"`, `"pressure_b"` | Pressure at that port | Pa |
| `"dp"` | Pressure rise | Pa |

The ideal pumps take their value from `p_nominal` (1 bar by default) or `m_flow_nominal` (0 kg/s by default), or with `use_input = true` from `in_p` in Pa or `in_m_flow` in kg/s.

### Connections

- With `V = 0` the pump holds no pressure. Place it between two components that do, such as volumes or boundaries. A pressure that `controlType` sets must not be fixed there a second time; with `"dp"`, one of the two pressures must be free.
- With `V` above 0 the pressure at `port_b` is that of the fluid inside: put a resistance or a pipe between the pump and a volume.
- `Pump_PressureBooster` fixes the pressure at `port_b`: put a resistance or a pipe there. With `use_dp = true` it fixes only the difference, and the resistance can be on either side. In a closed loop another component must then set the pressure level. `Pump_SimpleMassFlow` belongs between two components that hold their pressures.
- With `nParallel` pumps the flows at the ports are those of all pumps. The curves, the set point and `shaft` belong to one.

## Example

A pump holds 20 kg/s of water at 40 °C while the pressure behind it rises from 5 to 8 bar. The model finds the speed for it.

{{code pump-controlled.mo}}

The speed rises from 1380 to 1715 rpm and the shaft power from 10.8 to 18.8 kW.
