---
title: Refrigerant R134a
class: TRANSFORM.Media.Fluids.R134a.R134a_ph
kind: material
summary: R134a as liquid, vapor and mixture, for circuits in which it boils or condenses. A wall, a film or the fluid itself may pass the boiling point.
limit: The change from liquid to vapor is a jump when a state is set from pressure and temperature. A mixture needs the pressure and the specific enthalpy.
scope:
  code: Density, enthalpy and heat capacity against CoolProp
  validation: No measurement compared yet
not_applicable:
  calculation: The properties are formulas and tables. Nothing is divided in space or time.
none:
  validation: The equation of state is itself fitted to measurements. No measurement has been compared directly yet.
checks:
- kind: code
  what: "Density, specific enthalpy and heat capacity at 8 bar, from 3 K below the boiling point to 3 K above it"
  reference: "Program with the same equation of state [CoolProp]"
  test: TRANSFORMTest.Media.Fluids.R134a_PressureTemperature
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: fluid-properties
- kind: code
  what: "Density of liquid at 39.5 bar, 97 % of the critical pressure, 21 to 1 K below the boiling point"
  reference: "Program with the same equation of state [CoolProp]"
  test: TRANSFORMTest.Media.Fluids.R134a_PressureTemperature
  vars: ["unitTests.x[4]"]
  page: fluid-properties
- kind: code
  what: "Heat capacity exactly at the boiling point, 400 to 600 Pa"
  reference: "Program with the same equation of state [CoolProp]"
  test: TRANSFORMTest.Media.Fluids.R134a_PressureTemperature
  vars: ["unitTests.x[5]"]
  page: fluid-properties
- kind: code
  what: "Density of liquid at 365 K while the pressure passes the critical one, 40.5 to 40.7 bar"
  reference: "Program with the same equation of state [CoolProp]"
  test: TRANSFORMTest.Media.Fluids.R134a_PressureTemperature
  vars: ["unitTests.x[6]"]
  page: fluid-properties
- kind: code
  what: "Rate of change of density and specific enthalpy with pressure and temperature, at 8 bar and 280 K and at 60 bar and 350 K"
  reference: "Differences of the density and enthalpy of a program with the same equation of state [CoolProp]"
  test: TRANSFORMTest.Media.Fluids.R134a_PressureTemperature
  vars: ["unitTests.x[7]", "unitTests.x[8]", "unitTests.x[9]", "unitTests.x[10]"]
  page: fluid-properties
- kind: code
  what: "Heat capacity of saturated liquid, 8 to 9 bar"
  reference: "Program with the same equation of state [CoolProp]"
  test: TRANSFORMTest.Media.Fluids.R134a_PressureTemperature
  vars: ["unitTests.x[11]"]
  page: fluid-properties
not_covered: |
  - Measurements.
  - Viscosity, conductivity and surface tension, in a test. The deviations below were calculated outside Modelica.
references:
- {key: TB1994, text: "Tillner-Roth, R., and Baehr, H. D. (1994). An international standard formulation for the thermodynamic properties of 1,1,1,2-tetrafluoroethane (HFC-134a). *Journal of Physical and Chemical Reference Data* 23, 657-729."}
- {key: CoolProp, text: "Bell, I. H., Wronski, J., Quoilin, S., and Lemort, V. (2014). Pure and pseudo-pure fluid thermophysical property evaluation and the open-source thermophysical property library CoolProp. *Industrial & Engineering Chemistry Research* 53, 2498-2508."}
---
## Choosing

| Case | Class |
| --- | --- |
| R134a beside walls that are colder or warmer than its boiling point: evaporators, condensers, boiling pipes | `R134a_ph` of this page |
| A compressor, turbine or pump whose ideal outlet state is calculated from the entropy | `R134a_ph` of this page |
| R134a that is set from pressure and enthalpy alone | The same, or `Modelica.Media.R134a.R134a_ph` |

The medium has the equations of `Modelica.Media.R134a.R134a_ph` of the Modelica Standard Library. That one stops the run for a pressure and a temperature within 1 K of the boiling point. From pressure and entropy it is up to 3.7 K off in vapor, and stops or gives nonsense in liquid from about 27 bar on.

## Equations

The equation of state [TB1994] gives the pressure from density and temperature. For a given pressure and temperature the density $\rho$ is found with Newton's method from

$$p(\rho, T) = p$$

A state from pressure and temperature is one phase:

$$\text{liquid for } T \le T_{sat}(p), \qquad \text{vapor for } T > T_{sat}(p)$$

For a liquid the iteration starts at a density above the one sought, so that it cannot end at one of the solutions between liquid and vapor, which are no states of the fluid.

A state from pressure and specific enthalpy can also be a mixture.

## Assumptions and limits

- **Range:** 0.0039 to 700 bar and 170 to 455 K. There is no message outside it.
- **Viscosity** differs from CoolProp by up to 9 % at 40 bar and below, and **conductivity** by up to 5 %, except within 0.1 K of the critical point. The two programs use different formulas for them.
- **At the critical point,** 40.6 bar and 374 K, the heat capacity goes to infinity.

## Use

- **Give a mixture by its enthalpy:** `setState_ph`. From pressure and temperature there is only liquid or vapor.
- **All components of one circuit** need the same package. Do not connect this medium with the one of the Modelica Standard Library.
- **States from pressure and enthalpy in a model of your own:** with `R134a_ph(smoothModel=true)` a change of phase starts no event. The stored `phase` is then 0, not known.
- **Start values:** set pressure and enthalpy where the fluid is close to its boiling point; half a kelvin decides between liquid and vapor.

## Example

R134a at 8 bar, half a kelvin below its boiling point and half a kelvin above it.

{{code refrigerant-r134a.mo}}

| Quantity | Result |
| --- | --- |
| Boiling point | 304.48 K |
| Density of the liquid | 1184.3 kg/m³ |
| Density of the vapor | 38.90 kg/m³ |
| Difference of the specific enthalpy | 173.08 kJ/kg |

By hand: the heat of evaporation at 8 bar is 171.81 kJ/kg [CoolProp]. Half a kelvin of liquid with 1453 J/(kg·K) and half a kelvin of vapor with 1075 J/(kg·K) add 1.26 kJ/kg, together 173.08 kJ/kg.
