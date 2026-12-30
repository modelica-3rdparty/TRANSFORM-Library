---
title: Water and steam from tables
class: TRANSFORM.Media.Fluids.Water.Water_ph
kind: material
summary: Water as liquid, steam, mixture and above the critical point, from tables that come with the library. It heats, boils, condenses and cools like the water of the Modelica Standard Library.
limit: In OpenModelica a `constant`, a parameter that fixes the structure of a model, or a state from fixed numbers such as `setState_pT(5e5, 300)` cannot be calculated with this medium; a state from parameters can. All components of one circuit need the same water.
scope:
  code: Density, enthalpy, viscosity and conductivity against CoolProp and the water of the Modelica Standard Library
  validation: No measurement compared yet
not_applicable:
  calculation: The properties are read from tables. Nothing is divided in space or time.
none:
  code: "The tests `Water_States`, `Water_StandardWater`, `Water_HeatedAndCooled`, `Water_Derivatives`, `Water_SaturationAndLimits`, `Water_Edges` and `Water_HighPressure` in `TRANSFORMTest.Media.Fluids` compare the medium with CoolProp and with `StandardWater`. The table below gives the differences."
  validation: The equations behind the tables are themselves fitted to measurements. No measurement has been compared directly yet.
not_covered: |
  - Measurements.
  - Viscosity and conductivity of a mixture. They have no physical meaning; the correlations for boiling and condensation use those of the liquid and the steam.
references:
- {key: IAPWS95, text: "W. Wagner, A. Pruß. *The IAPWS Formulation 1995 for the Thermodynamic Properties of Ordinary Water Substance for General and Scientific Use.* Journal of Physical and Chemical Reference Data 31, 387-535, 2002."}
- {key: IF97, text: "W. Wagner et al. *The IAPWS Industrial Formulation 1997 for the Thermodynamic Properties of Water and Steam.* Journal of Engineering for Gas Turbines and Power 122, 150-184, 2000."}
- {key: CoolProp, text: "I. H. Bell, J. Wronski, S. Quoilin, V. Lemort. *Pure and pseudo-pure fluid thermophysical property evaluation and the open-source thermophysical property library CoolProp.* Industrial & Engineering Chemistry Research 53, 2498-2508, 2014."}
---
## Choosing

| Case | Medium |
| --- | --- |
| Boiling, condensation or steam in OpenModelica, where the run time matters | `Water_ph` of this page |
| Steam or walls above 800 °C at more than 100 bar | `Water_ph` of this page; `StandardWater` stops there |
| Boiling, condensation or steam above 165 bar | `Water_ph` of this page; `StandardWater` can stop with "iteration failed", in OpenModelica sometimes only with "Integrator failed", when a model asks for steam at the wall or the film, up to about 15 K above the boiling temperature, or for water at 350 °C |
| A `constant` or the number of volumes is calculated from the medium, in OpenModelica | `Modelica.Media.Water.StandardWater` |
| Everything else | Either of the two |
| Liquid water near 15.5 MPa that never boils | [`LinearWaterHot_pT`](LinearWaterHot_pT.html) |

## Equations

The tables hold temperature, density, entropy, viscosity and conductivity over pressure $p$ and specific enthalpy $h$. They are made with CoolProp [CoolProp] from the formulation of water for general and scientific use [IAPWS95]. `StandardWater` has the industrial formulation [IF97], which was fitted to it.

There are four tables: liquid side and steam side, each below and above the critical pressure $p_c$ = 220.64 bar. With the enthalpy $h_e(p)$ of boiling liquid or saturated steam and $h_f(p)$ at the far end of the table, the coordinates are

$$u = \left|\ln\frac{p}{p_c}\right|^{1/3}, \qquad x = \frac{1}{a}\ln\left(1 + (e^a - 1)\,\frac{h - h_e(p)}{h_f(p) - h_e(p)}\right)$$

Above $p_c$, $h_e$ is the enthalpy at the critical entropy. The constant $a$ is 2.5 for the liquid and 5.5 for the steam. No table reaches across the boiling line. Between the points the tables are cubic splines.

A mixture follows from both sides of the boiling line with the steam quality $x_s$:

$$x_s = \frac{h - h_l}{h_v - h_l}, \qquad \frac{1}{\rho} = \frac{1 - x_s}{\rho_l} + \frac{x_s}{\rho_v}, \qquad T = T_{sat}(p)$$

$h_l$, $\rho_l$ belong to the boiling liquid, $h_v$, $\rho_v$ to the saturated steam. Evaporation and condensation use the same equations.

## Assumptions and limits

| Quantity | Range | Outside |
| --- | --- | --- |
| Pressure | 0.01 to 1000 bar | Stop with a message |
| Lowest temperature | -1 °C | Stop with a message |
| Highest specific enthalpy | 7.4 MJ/kg, about 2008 °C | Stop with a message |

A volume stops the run at these limits. A function that is called alone, such as `density_pT`, goes on without a message.

- **There is no ice.** Liquid below its freezing point stays liquid.
- **Above 1000 °C** the equation of state is extrapolated. Up to 100 bar and 2000 °C its density differs from the industrial formulation, which is made for that range, by 0.003 %.
- **At the critical point** heat capacity, conductivity and velocity of sound are not exact. The conductivity ends at 1 W/(m·K) there. Pressure and temperature do not fix the state.
- **Where boiling starts and ends** density and temperature have a kink. It is rounded over 10 J/kg or less on both sides, narrower at low pressure, where a little heat makes much steam. This changes the density by 0.05 % and the temperature by 0.002 K at most.
- **Mixture:** the heat capacity at constant pressure is the mean of liquid and steam, weighted by mass, as in `StandardWater`. The heat capacity at constant volume, the expansion coefficient and the compressibility return 0.

| Difference between `Water_ph` and `StandardWater` | Size |
| --- | --- |
| Temperature at the same pressure and enthalpy, 1, 155 and 300 bar | Up to 0.15 K |
| Density at the same pressure and enthalpy, liquid or steam | Up to 0.05 % |
| Specific enthalpy at which boiling starts or ends, 0.01 to 165 bar | Up to 0.24 kJ/kg |
| Density of a mixture that has just begun to boil | Several percent at 1 bar and more in a vacuum, because of that difference |
| Density within 30 K and 15 % in pressure of the critical point | Up to 2 % |
| Boiling temperature, 0.01 to 200 bar | Up to 0.008 K |
| Conductivity of a mixture, and the Nusselt number that a boiling volume shows | A multiple: 4 times in the examples, more in a vacuum. It has no physical meaning in a mixture; the correlations for boiling do not use it. One for a single phase does, and gives another heat transfer in a boiling volume |
| Heat transfer coefficient and wall temperature in the examples with boiling | Up to 4 % and 1.8 K |
| Conductivity of steam at 70 bar, 610 to 660 K | 2 %: `StandardWater` uses an older formula |

## Use

- **Change over** by naming `TRANSFORM.Media.Fluids.Water.Water_ph` as the `Medium` of all components of the circuit. Start values stay: enthalpy and entropy have the same zero.
- **Do not connect** this medium with `StandardWater`, and do not use a boiling temperature of one with the other: the smallest difference turns liquid into steam.
- **Names that only `StandardWater` has,** such as the variable `phase` of a volume or the input `region` of its functions, are missing.
- **Boiling starts no event.** The stored `phase` of a state is 0, not known. With `Water_ph(smoothModel=false)` it is 1 or 2.

## Example

Steam at 100 bar and 500 °C expands to 0.05 bar without losses.

{{code water-from-tables.mo}}

| Quantity | `Water_ph` | `StandardWater` |
| --- | --- | --- |
| Work | 1363.51 kJ/kg | 1363.49 kJ/kg |
| Steam quality at the outlet | 0.7734 | 0.7733 |

By hand with the steam table: the entropy at the inlet is 6.599 kJ/(kg·K), and at 0.05 bar 0.476 for boiling liquid and 8.394 for saturated steam, so the quality is (6.599 - 0.476)/(8.394 - 0.476) = 0.773.

## Implementation

One call gives all properties of a state with their derivatives, and a second call for the same state returns the stored values. `StandardWater` evaluates its equations anew for each property where the tool does not combine the calls. In OpenModelica this makes most of the run time of models with boiling.
