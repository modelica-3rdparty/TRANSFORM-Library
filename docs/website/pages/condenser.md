---
title: Condenser with coolant tubes
class: TRANSFORM.Fluid.Volumes.Condenser
kind: component
summary: This model calculates the pressure and the liquid level of a vessel in which steam condenses on tubes with a coolant inside. The pressure follows from the balance of the steam that enters and the heat that the coolant takes out.
limit: The coolant in the tubes of `Condenser` is one mixed volume, so the pressure comes out too high. In the example below it is 24 % above a calculation along the tubes. `Condenser2` is closer in a steady state.
scope:
  code: Pressure, level, static head; heat transfer in `Condenserold`
  calculation: No refinement recorded
  validation: No measurement compared yet
none:
  calculation: No refinement of the coolant or of the time step has been recorded. The figure on this page shows how much the single coolant volume changes the pressure.
  validation: No measurement of a condenser has been compared yet. The coefficient outside the tubes is input, so fit it to a known operating point of your condenser.
checks:
- kind: code
  what: "Pressure of a `Condenser` with `use_VaporMass` that takes in steam while water is drained, next to no heat to the tubes"
  reference: Balances of mass and energy, solved outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.Vessels_VaporMass
  vars: ["unitTests.x[5]"]
  page: volume-energy-balance
- kind: code
  what: "Level of the same vessel"
  reference: Balances of mass and energy, solved outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.Vessels_VaporMass
  vars: ["unitTests.x[6]"]
  page: volume-energy-balance
- kind: code
  what: "Pressure at the drain of `Condenser` above that of the steam, while gravity doubles"
  reference: "$\\rho g$ times the level, by hand"
  test: TRANSFORMTest.Fluid.Gravity.Gravity_Vessels
  vars: ["unitTests.x[3]"]
  scale: 100
  unit: "%"
  page: gravity
- kind: code
  what: "Pressure at the drain of `Condenser2` above that of the steam, while gravity doubles"
  reference: "$\\rho g$ times the level, by hand"
  test: TRANSFORMTest.Fluid.Gravity.Gravity_DymolaOnly
  vars: ["unitTests.x[2]"]
  scale: 100
  unit: "%"
  page: gravity
- kind: code
  what: "Pressure in `Condenserold`, lying and standing, while steam flow and coolant temperature change"
  reference: Balances of shell, tube wall and coolant, solved outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.Condenserold_LevelAndHeat
  vars: ["unitTests.x[1]", "unitTests.x[5]"]
  page: volume-energy-balance
- kind: code
  what: "Level in the same two vessels"
  reference: Balances solved outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.Condenserold_LevelAndHeat
  vars: ["unitTests.x[2]", "unitTests.x[6]"]
  scale: 1000
  unit: mm
  page: volume-energy-balance
- kind: code
  what: "Heat flow rate to the coolant and rise of its temperature in the same two vessels"
  reference: Balances solved outside Modelica, coefficient inside the tubes from the VDI Heat Atlas
  test: TRANSFORMTest.Fluid.Volumes.Condenserold_LevelAndHeat
  vars: ["unitTests.x[3]", "unitTests.x[4]", "unitTests.x[7]", "unitTests.x[8]"]
  page: volume-energy-balance
- kind: code
  what: "Level of a lying `Condenser2` at 0.15 bar without heat to its tubes: 7 kg/s of cold water enter at the drain, and steam condenses on them"
  reference: Balances of mass and energy, solved outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.Vessels_GivenPressure
  result: "0.8329 m after 600 s, 0.8329 m by the balances."
  page: volume-energy-balance
- kind: code
  what: "Pressure and level of a lying `Condenserold` whose water rises from the hotwell into the shell"
  reference: Balances of mass and energy, solved outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.Condenserold_HotwellFills
  result: "Pressure within 0.03 %, level within 0.3 mm."
  note: "Two vessels, compared after 200 s."
  page: volume-energy-balance
- kind: code
  what: "Pressure and outlet temperature of the coolant while it turns round, stops or becomes warmer than the shell, `Condenser2` and `Condenserold`"
  reference: Balances of shell, tube wall and coolant, solved outside Modelica, coefficient inside the tubes from the VDI Heat Atlas
  test: TRANSFORMTest.Fluid.Volumes.Condensers_CoolantFlow
  result: "Pressure within 0.1 %, temperature within 0.1 K."
  page: volume-energy-balance
- kind: code
  what: "Pressure, outlet temperature and heat flow rate with coolant of 1.05 bar that comes near its boiling point, boils or boils dry, `Condenser2` and `Condenserold`"
  reference: The same balances, with boiling at a constant temperature after the liquid part
  test: TRANSFORMTest.Fluid.Volumes.Condensers_CoolantBoiling
  result: "Pressure within 0.1 %, temperature within 0.05 K, heat flow rate within 0.2 %."
  page: volume-energy-balance
- kind: code
  what: "Heat flow rate and pressure while a wall passes slowly through the boiling point of the coolant, and with coolant that flows in wet, `Condenser2` and `Condenserold`"
  reference: Balances with the coolant followed along the tube, solved outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.Condensers_BoilingPoint
  result: "Pressure within 0.1 %, heat flow rate within 1 %."
  page: volume-energy-balance
- kind: code
  what: "The same with R134a of 7 bar that boils in the tubes, `Condenser2` and `Condenserold`"
  reference: Balances with the properties of CoolProp, solved outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.Condensers_Refrigerant
  result: "Pressure within 0.2 %, heat flow rate within 0.5 %."
  page: volume-energy-balance
- kind: code
  what: "Heat flow rate to R134a of 7 bar that flows in at 3 K below its boiling point, comes closer and then is wet, and to R134a of about 15 bar that flows in 60 K below it, `Condenser2` and `Condenserold`"
  reference: Coolant followed along the tube with the properties of CoolProp and the laminar coefficient of the VDI Heat Atlas, solved outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.Condensers_RefrigerantAtBoiling
  result: "Heat flow rate within 0.8 %; `Condenser2` with the cold coolant within 1.1 %."
  page: volume-energy-balance
- kind: code
  what: "Pressure of `Condenser` and `Condenser2` that start in the steady state, and their level"
  reference: Steady energy balance of shell, tube wall and coolant, solved outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.Vessels_SteadyStart
  result: "Pressure within 0.3 %, level as set."
  page: volume-energy-balance
not_covered: |
  - Heat transfer to the coolant of `Condenser` in a transient.
  - The coefficient for coolant that boils. Real boiling takes up more heat.
  - `Condenser2` with `use_VaporMass = true`.
  - The coefficient outside the tubes, which you give.
  - Steam that flows back out of the condenser, and `steamSpaceOutflow`.
  - The stops at an empty and at a full vessel.
references: []
---
## Choosing

| Case | Class |
| --- | --- |
| Transients in which the heat stored in the coolant matters | `Condenser` |
| Steady states and slow changes | `Condenser2` |
| Old models with a hotwell and built-in dimensions | `Condenserold` |
| The pressure is given and the coolant is not of interest | [`IdealCondenser`](IdealCondenser.html) |

## Equations

The fluid in the shell has one state: saturated liquid at the bottom, saturated vapor above it, both at the pressure $p$ and the temperature $T_s$. Its mass $m$ and internal energy $U$ follow from the steam that enters, the condensate that leaves and the heat $Q$ to the tubes:

$$\frac{d m}{d t} = \dot m_s + \dot m_d, \qquad \frac{d U}{d t} = \dot m_s h_s + \dot m_d h_d - Q$$

The flows $\dot m$ at the steam port (s) and the drain (d) are positive into the shell, $h$ is their specific enthalpy. The condensate leaves as saturated liquid. The geometry turns the liquid volume into the level $L$ above the bottom of the vessel, in `Condenserold` that of the hotwell, and the pressure at the drain is $p + \rho_l\, g L$ with the density $\rho_l$ of the liquid.

**Heat transfer** in a steady state, with the mean temperature $T_w$ of the tube wall:

$$Q = \frac{T_s - T_w}{\frac{1}{\alpha_o A_o} + \frac{R_w}{2}} = \frac{\Delta T}{\frac{R_w}{2} + \frac{1}{\alpha_i A_i}}$$

- $\alpha_o$ is `alphaInt_WExt`, the coefficient outside the tubes that you give. $A_o$ and $A_i$ are the outer and inner areas of all tubes.
- $\alpha_i$ is calculated for single-phase flow in a smooth pipe.
- $R_w$ is the thermal resistance of the tube wall.
- $\Delta T$ is the difference between wall and coolant. In `Condenser` it is $T_w - T_{out}$, with the outlet temperature $T_{out}$ of the coolant. In `Condenser2` and `Condenserold` it is the logarithmic mean of $T_w - T_{in}$ and $T_w - T_{out}$ while the coolant stays liquid.

{{figure condenser-pressure | Pressure in the condenser of the example: 10 kg/s of steam, 1800 tubes of 5 m, cooling water at 20 °C. The last bar lets the wall temperature change along the tubes, with the heat flow rate and the inner coefficient of `Condenser2`.}}

## Assumptions and limits

- **Heat transfer outside the tubes** is not calculated. The coefficient holds for all tubes, whatever the steam flow. The default of 1 W/(m²·K) lets almost nothing condense.
- **No air.** The steam is pure. Air that leaks in raises the pressure of a real condenser.
- **No subcooling:** the condensate leaves at the boiling point. When the vessel holds more vapor than liquid by mass, the drain takes some of the vapor too.
- **Level:** the tubes are taken as above the liquid. A level that rises over the tubes does not reduce the heat transfer.
- **Coolant flow:** it may go in either direction. In `Condenser2` and `Condenserold` coolant at rest takes up no heat.
- **Coolant that boils** in the tubes of `Condenser2` or `Condenserold` stays at its boiling point on the rest of their area. The coefficient is still that of single-phase flow, which is too low for boiling. Once all of it is vapor, it leaves at the temperature of the wall.
- **Empty or full:** `Condenser` and `Condenser2` stop the run with a message. `Condenserold` stops at a level of 99 % of the shell height and at a pressure below 1000 Pa. It has no stop when it is empty.

## Use

- **Always set `alphaInt_WExt`,** in `Condenserold` `alpha`. Fit it to a known pressure and load of your condenser. A coefficient that was fitted with `Condenser` does not fit `Condenser2`.
- **Geometry:** set `length`, `r_inner`, `nTubes`, `r_tube_inner` and `th_tube` in `Geometry`. `orientation` is `"Vertical"` unless you change it.
- **Pressure during a fast change:** set `use_VaporMass = true`. By default the vapor above the liquid holds no mass and no energy, and with little liquid the pressure then changes too fast. Steady states are the same. `Condenserold` always counts the vapor.
- **Steam that flows back,** for example after a turbine trip: set `steamSpaceOutflow = true` in `Condenser`. Otherwise what leaves at the steam port has the mean enthalpy of the vessel, which is close to that of the liquid.
- **Coolant outlet of `Condenser`:** give `R_b_coolant` a value that belongs to a real pressure drop. The default is next to none, and OpenModelica can then need thousands of extra steps.
- **Level control:** the level is steady only when the drain takes what condenses. Connect the drain to a component that gives a flow, such as a pump or a valve.

### Start

- `energyDynamics = FixedInitial` starts at `p_start` and at `level_start`, counted from the bottom. By default these values are only a guess, but `Condenserold` starts at them. With `SteadyStateInitial`, `Condenser` and `Condenser2` start at `level_start` and at the pressure that stays constant with the flows of the start, as long as `use_VaporMass` is off. If a boundary at the steam port holds the pressure, set `massDynamics = DynamicFreeInitial` too.
- `T_start_wall` is the start temperature of the tubes. It holds exactly with `energyDynamicsWall = FixedInitial`. The start value of the coolant is 5 K lower unless you set `T_start_coolant`.
- `Condenserold` counts `level` and `level_start` from the top of the hotwell: they are negative while the liquid stays in the hotwell.

## Example

10 kg/s of wet steam condense on 565 m² of tubes. 500 kg/s of water at 20 °C cool them. Copy the model into a new file and run it.

{{code condenser.mo}}

The pressure settles at 8.47 kPa, with steam at 42.6 °C and cooling water that leaves at 30.2 °C. The heat flow rate is 21.2 MW. By hand, 21.2 MW warm the water by 10.1 K, and the three resistances outside, in and inside the tubes add 4.7, 1.3 and 6.4 K.
