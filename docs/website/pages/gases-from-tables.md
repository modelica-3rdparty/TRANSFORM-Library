---
title: Carbon dioxide, helium, nitrogen and hydrogen from tables
class: TRANSFORM.Media.Fluids.CarbonDioxide.CarbonDioxide_ph
kind: material
summary: Five fluids as gas, liquid, mixture of both and above the critical point, from tables that come with the library. Fluid models take one of these packages as their `Medium`. No other library or program is needed.
limit: In OpenModelica a `constant`, a parameter that fixes the structure of a model, or a state from fixed numbers such as `setState_pT(5e5, 300)` cannot be calculated with these media; a state from parameters can.
scope:
  code: Density, enthalpy, viscosity and conductivity against CoolProp, two properties of helium against NIST
  validation: No measurement compared yet
not_applicable:
  calculation: The properties are read from tables. Nothing is divided in space or time.
none:
  validation: The equations behind the tables are themselves fitted to measurements. No measurement has been compared directly yet.
checks:
- kind: code
  what: "Carbon dioxide: density from liquid through the mixture to vapor at 40 bar"
  reference: "Program with the equation of state of the tables [CoolProp]"
  test: TRANSFORMTest.Media.Fluids.CarbonDioxide_States
  vars: ["unitTests.x[2]"]
  unit: "kg/m³"
  page: fluid-properties
- kind: code
  what: "Carbon dioxide: density at 80 bar, just above the critical pressure, 295 to 325 K"
  reference: "Program with the equation of state of the tables [CoolProp]"
  test: TRANSFORMTest.Media.Fluids.CarbonDioxide_States
  vars: ["unitTests.x[3]"]
  unit: "kg/m³"
  page: fluid-properties
- kind: code
  what: "Carbon dioxide: velocity of sound at 80 bar, 295 to 325 K"
  reference: "Program with the equation of state of the tables [CoolProp]"
  test: TRANSFORMTest.Media.Fluids.CarbonDioxide_States
  vars: ["unitTests.x[4]"]
  unit: "m/s"
  page: fluid-properties
- kind: code
  what: "Carbon dioxide: viscosity at 250 bar, from cold to hot"
  reference: "Equation of transport of CoolProp"
  test: TRANSFORMTest.Media.Fluids.CarbonDioxide_States
  vars: ["unitTests.x[5]"]
  unit: "µPa·s"
  page: fluid-properties
- kind: code
  what: "Carbon dioxide: outlet enthalpy of an ideal compressor from 80 bar and 306 K, up to 250 bar"
  reference: "Program with the equation of state of the tables [CoolProp]"
  test: TRANSFORMTest.Media.Fluids.CarbonDioxide_States
  vars: ["unitTests.x[6]"]
  unit: "J/kg"
  page: fluid-properties
- kind: code
  what: "Helium: density from liquid through the mixture to vapor at 1.5 bar"
  reference: "Program with the equation of state of the tables [CoolProp]"
  test: TRANSFORMTest.Media.Fluids.Helium_States
  vars: ["unitTests.x[2]"]
  unit: "kg/m³"
  page: fluid-properties
- kind: code
  what: "Helium: viscosity at 1 bar, 95 to 115 K"
  reference: "NIST Chemistry WebBook"
  test: TRANSFORMTest.Media.Fluids.Helium_States
  vars: ["unitTests.x[8]"]
  unit: "µPa·s"
  page: fluid-properties
- kind: code
  what: "Helium: conductivity at 5.4 K, 2 to 4 bar, next to the critical point"
  reference: "NIST Chemistry WebBook"
  test: TRANSFORMTest.Media.Fluids.Helium_States
  vars: ["unitTests.x[9]"]
  unit: "mW/(m·K)"
  page: fluid-properties
- kind: code
  what: "Nitrogen: density from liquid through the mixture to vapor at 10 bar"
  reference: "Program with the equation of state of the tables [CoolProp]"
  test: TRANSFORMTest.Media.Fluids.Nitrogen_States
  vars: ["unitTests.x[2]"]
  unit: "kg/m³"
  page: fluid-properties
- kind: code
  what: "Nitrogen: outlet enthalpy of an ideal compressor from 1 bar and 300 K, up to 10 bar"
  reference: "Program with the equation of state of the tables [CoolProp]"
  test: TRANSFORMTest.Media.Fluids.Nitrogen_States
  vars: ["unitTests.x[7]"]
  unit: "J/kg"
  page: fluid-properties
- kind: code
  what: "Hydrogen: density from liquid through the mixture to vapor at 5 bar"
  reference: "Program with the equation of state of the tables [CoolProp]"
  test: TRANSFORMTest.Media.Fluids.Hydrogen_States
  vars: ["unitTests.x[2]"]
  unit: "kg/m³"
  page: fluid-properties
- kind: code
  what: "Hydrogen: outlet enthalpy of an ideal compressor from 20 bar and 300 K, up to 400 bar"
  reference: "Program with the equation of state of the tables [CoolProp]"
  test: TRANSFORMTest.Media.Fluids.Hydrogen_States
  vars: ["unitTests.x[7]"]
  unit: "J/kg"
  page: fluid-properties
- kind: code
  what: "Parahydrogen: density from liquid through the mixture to vapor at 5 bar"
  reference: "Program with the equation of state of the tables [CoolProp]"
  test: TRANSFORMTest.Media.Fluids.ParaHydrogen_States
  vars: ["unitTests.x[2]"]
  unit: "kg/m³"
  page: fluid-properties
- kind: code
  what: "Parahydrogen: outlet enthalpy of an ideal pump for the liquid from 1.2 bar, up to 100 bar"
  reference: "Program with the equation of state of the tables [CoolProp]"
  test: TRANSFORMTest.Media.Fluids.ParaHydrogen_States
  vars: ["unitTests.x[7]"]
  unit: "J/kg"
  page: fluid-properties
- kind: code
  what: "Pressure in closed vessels with helium, nitrogen, hydrogen and parahydrogen, heated from a mixture to above the critical point"
  reference: "Program with the equation of state of the tables [CoolProp], from density and energy"
  test: TRANSFORMTest.Media.Fluids.Cryogens_HeatedVessel
  vars: ["unitTests.x[1]", "unitTests.x[3]", "unitTests.x[5]", "unitTests.x[7]"]
  unit: "bar"
  page: fluid-properties
- kind: code
  what: "Temperature in the same vessels"
  reference: "Program with the equation of state of the tables [CoolProp], from density and energy"
  test: TRANSFORMTest.Media.Fluids.Cryogens_HeatedVessel
  vars: ["unitTests.x[2]", "unitTests.x[4]", "unitTests.x[6]", "unitTests.x[8]"]
  unit: "K"
  page: fluid-properties
not_covered: |
  - Measurements.
  - The slow change between the two forms of hydrogen. The media do not calculate it.
  - Viscosity and conductivity of a mixture of liquid and vapor. They have no physical meaning.
references:
- {key: CoolProp, text: "I. H. Bell, J. Wronski, S. Quoilin, V. Lemort. *Pure and pseudo-pure fluid thermophysical property evaluation and the open-source thermophysical property library CoolProp.* Industrial & Engineering Chemistry Research 53, 2498-2508, 2014."}
- {key: Span1996, text: "R. Span, W. Wagner. Journal of Physical and Chemical Reference Data 25, 1509-1596, 1996. Equation of state of carbon dioxide."}
- {key: OrtizVega2023, text: "D. O. Ortiz-Vega, K. R. Hall, J. C. Holste, A. H. Harvey, E. W. Lemmon. NIST IR 8474, 2023. Equation of state of helium."}
- {key: Span2000, text: "R. Span, E. W. Lemmon, R. T. Jacobsen, W. Wagner, A. Yokozeki. Journal of Physical and Chemical Reference Data 29, 1361-1433, 2000. Equation of state of nitrogen."}
- {key: Leachman2009, text: "J. W. Leachman, R. T. Jacobsen, S. G. Penoncello, E. W. Lemmon. Journal of Physical and Chemical Reference Data 38, 721-748, 2009. Equations of state of normal hydrogen and parahydrogen."}
---
## Choosing

| Case | Class |
| --- | --- |
| Carbon dioxide, for example in a power cycle near the critical point | `CarbonDioxide_ph` in `TRANSFORM.Media.Fluids.CarbonDioxide` |
| Helium as a real gas, or liquid helium above 2.2 K | `Helium_ph` in `TRANSFORM.Media.Fluids.Helium` |
| Nitrogen, liquid or gas | `Nitrogen_ph` in `TRANSFORM.Media.Fluids.Nitrogen` |
| Hydrogen that was stored at room temperature | `Hydrogen_ph` in `TRANSFORM.Media.Fluids.Hydrogen` |
| Hydrogen from a storage tank for the liquid | `ParaHydrogen_ph` in `TRANSFORM.Media.Fluids.ParaHydrogen` |
| A gas at low pressure, far from its boiling point | The ideal gases in `Modelica.Media.IdealGases.SingleGases` |
| One of the five outside the range below | [The media of CoolProp](../../IdealGases/MixtureGases/HeXe.html), which need the library ExternalMedia |

## Equations

The tables hold temperature, density, entropy, viscosity and conductivity over pressure and specific enthalpy. They are made with CoolProp [CoolProp] from the equations of state of carbon dioxide [Span1996], helium [OrtizVega2023], nitrogen [Span2000] and hydrogen [Leachman2009]. The help page of each package names the equations of viscosity, conductivity and surface tension. The coordinates of the tables and the equations of a mixture are those of [water from tables](../Water/Water_ph.html).

## Assumptions and limits

| Fluid | Pressure | Temperature | Critical point |
| --- | --- | --- | --- |
| Carbon dioxide | 0.5 to 400 bar | Melting line, about 217 K, to about 1187 K | 304.13 K, 73.77 bar |
| Helium | 0.1 to 400 bar | 2.2 K or the melting line (8.2 K at 400 bar) to about 2000 K | 5.195 K, 2.28 bar |
| Nitrogen | 0.2 to 400 bar | Melting line, 63.2 K (71.6 K at 400 bar), to about 1980 K | 126.19 K, 33.96 bar |
| Hydrogen | 0.1 to 400 bar | Melting line, 14.0 K (24 K at 400 bar), to about 1050 K | 33.14 K, 12.96 bar |
| Parahydrogen | 0.1 to 400 bar | Melting line, 13.8 K (24 K at 400 bar), to about 1050 K | 32.94 K, 12.86 bar |

A volume stops the run with a message outside this range. A function that is called alone goes on without a message.

- **Carbon dioxide below 5.3 bar** is gas only, down to the temperature at which solid carbon dioxide forms, 195 K at 1 bar. No medium of this page knows a solid.
- **At high temperature** the equations are extrapolated: carbon dioxide above 1100 K, nitrogen and hydrogen above 1000 K, viscosity and conductivity of helium above 1500 K.
- **Hydrogen has two forms.** At room temperature three parts of four are orthohydrogen; hydrogen stored as liquid is almost pure parahydrogen. The change from one to the other is slow and takes up or gives off heat. Neither medium calculates it.
- **At the critical point** heat capacity, conductivity and velocity of sound are not exact. The conductivity ends at 1 W/(m·K) there. Pressure and temperature do not fix the state.
- **Where boiling starts and ends** the kinks of density and temperature are rounded over 10 J/kg or less. This changes the density by 0.05 % and the temperature by 0.003 K at most.
- **Mixture:** the heat capacity at constant pressure is the mean of liquid and vapor, weighted by mass. The heat capacity at constant volume, the expansion coefficient and the compressibility return 0.

## Use

- **Set the medium** by naming one package as the `Medium` of all components of the circuit.
- **Do not mix sources.** Take enthalpies from the medium itself. Other programs and tables put the zero elsewhere: here it is boiling liquid at 1 atm for helium and both forms of hydrogen; boiling liquid at 0 °C has 200 kJ/kg for carbon dioxide; nitrogen has -122 kJ/kg as boiling liquid at 1 atm.
- **Boiling starts no event.** The stored `phase` of a state is 0, not known. With `smoothModel=false` it is 1 or 2.
- **Near the critical point** the properties change fast along a pipe. Take short volumes there.
- **Another pure fluid** of CoolProp: `Resources/python/make_fluid_tables.py --new` writes a table and a package like these for a library of your own.

## Example

Liquid nitrogen boils at 1 atm, and its vapor warms up to 20 °C.

{{code gases-from-tables.mo}}

| Quantity | Result |
| --- | --- |
| Boiling temperature | 77.355 K |
| Heat that evaporates the liquid | 199.18 kJ/kg |
| Heat from boiling liquid to gas at 20 °C | 426.08 kJ/kg |
| Volume of the gas over that of the liquid | 692 |

By hand: with a mean heat capacity of the gas of 1.05 kJ/(kg·K), 199.2 + 1.05 (293.15 - 77.36) = 425.8 kJ/kg.

## Implementation

One call gives all properties of a state with their derivatives, and a second call for the same state returns the stored values. The tables are part of the C code, so a compiled model needs no file.
