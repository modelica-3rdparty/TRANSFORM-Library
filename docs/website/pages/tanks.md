---
title: Tanks with a liquid level
class: TRANSFORM.Fluid.Volumes.ExpansionTank
kind: component
summary: These models calculate level and temperature of the liquid in a tank. Its surface is at a pressure that you give, for example that of the air or of a gas cushion. Use them for expansion, storage, drain and dump tanks.
limit: Nothing evaporates at the surface. A rising level compresses no gas, unless you set `use_closedGas` in `Tank` or connect a gas volume.
scope:
  code: Mass, energy, species, trace substances, static head
  calculation: No refinement of the time step recorded
  validation: No measurement compared yet
none:
  calculation: No refinement of the time step has been recorded. The liquid is not divided, so only the error in time is left. Repeat your run with a tenfold smaller solver tolerance and compare level and temperature.
  validation: No measurement has been compared yet. What a measurement would test is the assumption that the liquid is mixed, and that depends on your tank.
checks:
- kind: code
  what: "Temperature rise of water at 100 bar in `ExpansionTank_1Port` that is heated, filled and emptied"
  reference: Balance of enthalpy, solved outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.Tanks_SurfaceWork
  vars: ["unitTests.x[1]"]
  page: volume-energy-balance
- kind: code
  what: "The same for air in `ExpansionTank` and a liquid of constant density in `DumpTank`"
  reference: Balance of enthalpy, solved outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.Tanks_SurfaceWork
  vars: ["unitTests.x[2]", "unitTests.x[3]"]
  page: volume-energy-balance
- kind: code
  what: "Level in the same three tanks"
  reference: Balance of mass, solved outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.Tanks_SurfaceWork
  vars: ["unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  page: volume-energy-balance
- kind: code
  what: "Water level in a closed vessel below air at 20 bar, while it is filled and emptied"
  reference: Change of state of the air at constant entropy
  test: TRANSFORMTest.Fluid.Volumes.GasVolume_Compression
  vars: ["unitTests.x[3]"]
  page: volume-energy-balance
- kind: code
  what: "Energy that water and air of this vessel gain together while it is filled"
  reference: Enthalpy of the water that enters, by hand
  test: TRANSFORMTest.Fluid.Volumes.GasVolume_Compression
  vars: ["unitTests.x[4]"]
  page: volume-energy-balance
- kind: code
  what: "Temperature in `DumpTank` with flows at top and bottom: water that is heated, and molten salt"
  reference: Balances solved outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.DumpTank_SteadyBalances
  vars: ["unitTests.x[1]", "unitTests.x[3]", "unitTests.x[7]"]
  page: volume-energy-balance
- kind: code
  what: "Enthalpy in `DumpTank` with a steady mass balance, while the surface pressure rises from 100 to 150 bar"
  reference: Balance of enthalpy, solved outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.DumpTank_SteadyBalances
  vars: ["unitTests.x[5]"]
  page: volume-energy-balance
- kind: code
  what: "Water content of humid air in the three tanks while they fill"
  reference: Mixing of the start mass and the inflow, by hand
  test: TRANSFORMTest.Fluid.Volumes.Tanks_Species
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: volume-energy-balance
- kind: code
  what: "Concentration of a trace substance in the three tanks while they fill"
  reference: Mixing of the start mass and the inflow, by hand
  test: TRANSFORMTest.Fluid.TraceSubstances.Trace_Filling
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  scale: 100
  unit: "% of the inlet value"
  page: trace-substances
- kind: code
  what: "Pressure at the port of each tank above that of the surface, while gravity doubles"
  reference: "$\\rho g$ times the height of liquid above the port, by hand"
  test: TRANSFORMTest.Fluid.Gravity.Gravity_Tanks
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  scale: 100
  unit: "%"
  page: gravity
- kind: code
  what: "Pressure that an `ExpansionTank` with `massDynamics = SteadyState` gives a closed, heated loop, and the water content of humid air in the three tanks with a free start"
  reference: Static head and resistance, and mixing, by hand
  test: TRANSFORMTest.Fluid.Volumes.Tanks_SteadyAndSpeciesStart
  result: "After 60 s: pressure within 0.02 %, water content within 0.01 %."
  page: volume-energy-balance
- kind: code
  what: "Water content and concentration in `ExpansionTank` and `ExpansionTank_1Port` with `massDynamics = SteadyState`: flow that rests, that reverses, and that only leaves"
  reference: "Balances of the substances and mixing, by hand"
  test: TRANSFORMTest.Fluid.Volumes.Tanks_SteadyContent
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]"]
  page: volume-energy-balance
- kind: code
  what: "`ExpansionTank` with `massDynamics = SteadyState` and unequal flows: concentration, amount in a closed loop that is warmed and cooled, and water content"
  reference: "Balance of the substances, density of water by IAPWS-IF97"
  test: TRANSFORMTest.Fluid.Volumes.Tanks_SteadyUnequalFlows
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]"]
  page: volume-energy-balance
- kind: code
  what: "The same: temperature of the humid air that leaves"
  reference: "Temperature of the inflow and of the start"
  test: TRANSFORMTest.Fluid.Volumes.Tanks_SteadyUnequalFlows
  vars: ["unitTests.x[6]"]
  unit: K
  page: volume-energy-balance
- kind: code
  what: "`Tank` that is heated, fed above its level and drained below it: level and concentration"
  reference: Balances of mass and trace substance, solved outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.Tank_PortHeights
  vars: ["unitTests.x[1]", "unitTests.x[3]"]
  page: volume-energy-balance
- kind: code
  what: "The same: temperature"
  reference: Balance of energy, solved outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.Tank_PortHeights
  vars: ["unitTests.x[2]"]
  unit: K
  page: volume-energy-balance
- kind: code
  what: "The same: pressure at ports 0, 1.5 and 4 m above the bottom while the level rises from 1 to 2.9 m"
  reference: Static head, by hand
  test: TRANSFORMTest.Fluid.Volumes.Tank_PortHeights
  vars: ["unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  unit: Pa
  page: volume-energy-balance
- kind: code
  what: "Level of `Tank` that drains to an outlet 1 m above its bottom, or is fed through it"
  reference: Balance of mass with the head loss in the covered part of the opening, solved outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.Tank_RaisedOutlet
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  unit: m
  page: volume-energy-balance
- kind: code
  what: "The same: outflow, and share of the opening below the level"
  reference: The same, with the segment of a circle
  test: TRANSFORMTest.Fluid.Volumes.Tank_RaisedOutlet
  vars: ["unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  page: volume-energy-balance
- kind: code
  what: "Level of `Tank` that drains through a falling pipe until it reaches the outlet"
  reference: Head against pipe friction by Colebrook, solved outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.Tank_OutletPipe
  vars: ["unitTests.x[1]"]
  unit: m
  page: volume-energy-balance
- kind: code
  what: "Temperature of water in `Tank` that is heated from inside while the surface pressure rises from 1 to 101 bar"
  reference: Balance of enthalpy with IAPWS-IF97, solved outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.Tank_Content
  vars: ["unitTests.x[1]"]
  unit: K
  page: volume-energy-balance
- kind: code
  what: "The same: level. Level and steam content of humid air. Concentration with a trace substance from a source, the port and a flow"
  reference: Density by IAPWS-IF97, ideal gas and mixing, by hand
  test: TRANSFORMTest.Fluid.Volumes.Tank_Content
  vars: ["unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  page: volume-energy-balance
- kind: code
  what: "`Tank` with closed gas: fed from 200 bar until little gas is left, a sphere at 30 bar that is filled and emptied fast, and one that drains: level and pressure of the gas; and the pressure of a gas volume above a `Tank`"
  reference: "Balances of mass and energy with the gas law and IAPWS-IF97, solved outside Modelica"
  test: TRANSFORMTest.Fluid.Volumes.Tank_ClosedGas
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]"]
  page: volume-energy-balance
- kind: code
  what: "Level of `Tank` in four shapes that fill: sphere, cylinder with hemispheres, lying cylinder, table of areas"
  reference: Cross-section integrated over the height, outside Modelica
  test: TRANSFORMTest.Fluid.Volumes.Tank_Shapes
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]"]
  page: vessel-shapes
not_covered: |
  - The outflow of `Tank` through a port that is partly covered, against a measurement. The equation is a loss model, not a law for a free surface in the pipe.
  - Layers of different temperature in the liquid.
  - `heatPort` and `traceMassPort` of the tanks other than `Tank`.
  - The start through a direct connection to another volume, beyond the case under Use.
---
## Choosing

| Case | Class |
| --- | --- |
| Liquid flows in and out at the bottom | `ExpansionTank` |
| One line at the bottom, also with the tank above the loop | `ExpansionTank_1Port` |
| Liquid enters at the surface and leaves at the bottom | `DumpTank` |
| More ports, ports at other heights, another shape than an upright cylinder, or an outlet that ends the outflow by itself | `Tank` |
| Gas closed in above the liquid | `Tank` with `use_closedGas = true`, or any tank with a gas volume, see [Use](#use) |
| The covered share of a round opening alone, for a model of your own | The function `coveredFraction_round`, with its derivative `coveredFraction_round_der` |

{{figure tank-ports | Water at 20 °C with a surface at 1.00 bar. The height of the tank above the port, dheight, is a parameter of ExpansionTank_1Port only.}}

Two layers, hot above cold, need the [thermocline tank](Thermocline.html). Water under its own steam needs a [pressurizer](Pressurizer.html) or a [boiler drum](BoilerDrum.html).

## Equations

The liquid fills the volume $V$ up to the level $L$ above the bottom. $A$ is the cross-section and $V_0$ a volume below the zero of the level:

$$V = V_0 + A L, \qquad m = \rho V, \qquad \frac{d m}{d t} = \sum \dot m_i$$

$$\frac{d (m u)}{d t} = \sum \dot m_i h_i + Q - p_s \frac{d V}{d t}$$

$\dot m_i$ is the mass flow rate into the tank, $h_i$ the specific enthalpy of what flows in, $u$ the specific internal energy and $Q$ the heat from `heatPort` and `Q_gen`. The last term is the work of the rising surface against the surface pressure $p_s$. For a medium with `singleState = true`, whose internal energy does not follow the pressure, $\rho (h - u)$ of the liquid in the tank takes the place of $p_s$. What flows out has the enthalpy of the tank. Species and trace substances have a balance of the same form as the mass.

The pressure at the bottom and at the port of `ExpansionTank_1Port`, with $\Delta z$ = `dheight`:

$$p_b = p_s + \rho g L, \qquad p_{port} = p_s + \rho g (L + \Delta z)$$

`port_a` of `DumpTank` is at $p_s$ at every level.

`Tank` has the volume of its shape in place of $V_0 + A L$, see [shape of a vessel with a level](../ClosureRelations/Geometry/Models/TwoVolume_withLevel/Cylinder.html). A port at the height $z$ = `heights[i]` is at

$$p_{port} = p_s + \rho g \max(L - z, 0) - \Delta p_o$$

$\Delta p_o$ is zero unless `use_openings = true`. Then, for liquid that leaves with the velocity $v$ in the full opening of the diameter `diameters[i]`,

$$\Delta p_o = \frac{\rho}{2} v^2 \left(\frac{1}{c^2} - 1\right)$$

$c$ is the share of the round opening below the level: 0 with the level at its lower edge, 1 at the upper edge. Near zero, below about `dp_small`, the flow becomes proportional to the pressure drop. An opening keeps a small remainder: a millionth of the flow when dry, and when covered a loss of a millionth of $\rho v^2/2$.

With `use_closedGas = true` the gas in `Tank` fills what the liquid leaves of the volume $V_t$ of the shape, and starts at `p_start`:

$$p_s\, (V_t - V)^n = \mathrm{constant}$$

$n$ is `n_gas`: 1 for gas that keeps its temperature, 1.4 for air in a change so fast that no heat passes.

## Assumptions and limits

- **The liquid is mixed.** Hot liquid that enters heats all of it at once.
- **Constant cross-section,** except in `Tank`. A lying cylinder or a round bottom has another relation between level and volume.
- **No height of the tank,** except in `Tank`, where a full tank ends the run with a message. In the others the level can rise without end. Compare `level` with the height of your tank after the run.
- **An empty tank** ends the run with a message.
- **Evaporation, boiling and gas dissolved in the liquid** are not calculated.

## Use

- **Surface pressure:** `p_surface` is an input that can change in time. Its default is `p_start`.
- **Gas cushion:** in `Tank`, set `use_closedGas = true`. The pressure then does not follow the temperature. For gas that is heated, added or let out, connect a gas volume through equations, as in the example: the gas volume gives `p_surface`, and its `V` is the vessel minus the volume `V` of the tank, in `Tank` its `V_gas`. A given flow into a tank that is almost full raises the pressure of the closed gas without limit, until the run stops.
- **`Tank` with ports at heights:** give `heights` in the order of the connections. A new order of the connections does not change it. When liquid still leaves through a port above the level, the run stops with a message. Stop the flow before, or set `use_openings = true` and give `diameters`.
- **`use_openings`:** a pump whose flow is given cannot pump less, so the pressure at a dry opening falls until the run stops. Gas that is drawn into the outlet is not calculated.
- **Connections:** a port gives a pressure. Connect it to a component that gives a flow: a pipe end with `exposeState` off, a valve, a pump or a resistance.
- **Wall and heat loss:** set `use_HeatPort` and connect a wall model or a heat resistance.

### Start

- `Tank` has no `massDynamics = SteadyState`.
- For a start at exactly `level_start` and `T_start`, set `massDynamics = FixedInitial`, in `DumpTank` `energyDynamics = FixedInitial`, and `p_start` equal to the surface pressure at the start. The default takes level and temperature as guesses.
- **Tank connected directly to a component that holds a pressure,** such as a volume or a pipe end that exposes its state: set `massDynamics = DynamicFreeInitial` there and start the tank fixed. Otherwise the tank may take over the start pressure of the other component as its level.
- **`ExpansionTank` and `ExpansionTank_1Port` with `massDynamics = SteadyState`** hold level and temperature at their start values. At a constant surface pressure, the pressure at the port then stays the same. Use this to give a closed loop its pressure. Mass and heat that enter and do not leave are lost, with a warning.
- **Species and trace substances of such a tank:** `ExpansionTank` has the mixture of what flows in, and `X_start` and `C_start` while nothing flows in. `ExpansionTank_1Port` always has `X_start` and `C_start`. Set `C_start` to the concentration of the loop, because its default is 0. To follow the content of the tank, choose another `massDynamics`.
- `DumpTank` with `massDynamics = SteadyState` lets the same mass flow in and out. The level, and with it the mass in the tank, then follows from the pressure at `port_b`.

## Example

A closed vessel of 1 m³ is half full of water, with air at 2 bar above it. Water enters at 1 kg/s for 200 s. No heat passes between water and air. Copy the model into a new file and run it.

{{code tanks.mo}}

The level rises from 1.00 to 1.40 m. The air is compressed to 4.09 bar and 360 K. By hand, with $p V^{1.4}$ constant, it is 4.10 bar and 360 K.
