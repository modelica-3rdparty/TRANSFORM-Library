---
title: Steels and nickel alloys
class: TRANSFORM.Media.Solids.SS316
kind: material
summary: Density, heat capacity, conductivity and enthalpy of stainless steels, a chromium-molybdenum steel and nickel alloys. Models of walls take one of these packages as their material.
limit: The packages accept temperatures far above the data behind them, some above the melting point. The table under Assumptions and limits gives the range of the data.
scope:
  code: Published equations and supplier tables, enthalpy
  validation: Heat capacity of alloy N only
not_applicable:
  calculation: The properties are formulas. Nothing is divided in space or time.
checks:
- kind: code
  what: "Conductivity of `SS304` and `SS316`, 100 to 500 °C"
  reference: "Straight line through the two values of the supplier [AKSteel]"
  test: TRANSFORMTest.Media.Solids.Metals_Sources
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: solid-properties
- kind: code
  what: "Conductivity and density of `SS304_TRACE` and `SS316_TRACE`, 400 to 1000 K"
  reference: "Equations of the source, calculated outside Modelica [Kim1975]"
  test: TRANSFORMTest.Media.Solids.Metals_Sources
  vars: ["unitTests.x[3]", "unitTests.x[4]", "unitTests.x[12]", "unitTests.x[13]"]
  page: solid-properties
- kind: code
  what: "Conductivity of `HT9`, 400 to 1200 K, below and above the change of its structure"
  reference: "Equations of the source, calculated outside Modelica [Leibowitz1988]"
  test: TRANSFORMTest.Media.Solids.Metals_Sources
  vars: ["unitTests.x[8]"]
  page: solid-properties
- kind: code
  what: "Conductivity of `AlloyN` and `Hastelloy_N_Haynes`, 200 to 700 °C"
  reference: "Table of the supplier [Haynes]"
  test: TRANSFORMTest.Media.Solids.Metals_Sources
  vars: ["unitTests.x[5]", "unitTests.x[6]"]
  page: solid-properties
- kind: code
  what: "Enthalpy of `AlloyN` and `SS304_TRACE` above 25 °C, 400 to 1000 K"
  reference: Integral of the heat capacity of the package, by hand
  test: TRANSFORMTest.Media.Solids.Metals_Sources
  vars: ["unitTests.x[22]", "unitTests.x[23]"]
  page: solid-properties
- kind: validation
  what: "Heat capacity of `AlloyN`, four temperatures from 400 to 700 °C"
  reference: "Measurements [GeorgiaTech]"
  test: TRANSFORMTest.Media.Solids.Metals_Sources
  vars: ["unitTests.x[16]"]
  page: solid-properties
- kind: code
  what: "Heat capacity of `Cr225Mo1`, 20 to 1000 °C"
  reference: "Table for steels with 2 % chromium [IAEA2008]"
  test: TRANSFORMTest.Media.Solids.Alloys_Tables
  vars: ["unitTests.x[1]"]
  page: solid-properties
- kind: code
  what: "Enthalpy of `Cr225Mo1` above 25 °C, up to 1000 °C"
  reference: "Equation for steels with 2 % chromium [IAEA2008]"
  test: TRANSFORMTest.Media.Solids.Alloys_Tables
  vars: ["unitTests.x[5]"]
  page: solid-properties
- kind: code
  what: "Heat capacity of `Inconel625`, 21 to 982 °C"
  reference: "Table of the supplier [SpecialMetals]"
  test: TRANSFORMTest.Media.Solids.Alloys_Tables
  vars: ["unitTests.x[2]"]
  page: solid-properties
- kind: code
  what: "Conductivity of `Inconel625`, 21 to 982 °C"
  reference: "Table of the supplier [SpecialMetals]"
  test: TRANSFORMTest.Media.Solids.Alloys_Tables
  vars: ["unitTests.x[3]"]
  page: solid-properties
- kind: code
  what: "Conductivity of `Inconel690`, 100 to 1000 °C"
  reference: "Table of the supplier [SpecialMetals]"
  test: TRANSFORMTest.Media.Solids.Alloys_Tables
  vars: ["unitTests.x[4]"]
  page: solid-properties
- kind: code
  what: "Heat capacity of `SS304_TRACE` and `SS316_TRACE`, 300 to 1700 K, and their enthalpy above 25 °C, 400 to 1700 K"
  reference: "Table of the source [Kim1975]"
  test: TRANSFORMTest.Media.Solids.SteelTRACE_HeatCapacity
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]"]
  page: solid-properties
- kind: code
  what: "Heat capacity of `Hastelloy_N_Haynes`, 100 to 700 °C"
  reference: "Table of the supplier [INL2011]"
  test: TRANSFORMTest.Media.Solids.HastelloyN_HeatCapacity
  vars: ["unitTests.x[1]"]
  page: solid-properties
- kind: code
  what: "Enthalpy of `Hastelloy_N_Haynes` above 100 °C, up to 700 °C"
  reference: "Integral of the table of the supplier [INL2011]"
  test: TRANSFORMTest.Media.Solids.HastelloyN_HeatCapacity
  vars: ["unitTests.x[2]"]
  page: solid-properties
not_covered: |
  - Conductivity of `Cr225Mo1` and heat capacity of `Inconel690` in a test. The deviations below were calculated outside Modelica.
  - Density and heat capacity of `HT9`, which are values for other steels.
  - Measurements of any property except the heat capacity of alloy N.
  - Temperatures outside the ranges of the checks.
references:
- {key: AKSteel, text: "AK Steel. *304/304L Stainless Steel* and *316/316L Stainless Steel*. Product data bulletins."}
- {key: Kim1975, text: "C. S. Kim. *Thermophysical Properties of Stainless Steels.* ANL-75-55, Argonne National Laboratory, 1975."}
- {key: IAEA2008, text: "*Thermophysical Properties of Materials for Nuclear Engineering: A Tutorial and Collection of Data.* IAEA-THPH, International Atomic Energy Agency, 2008. Tables 6.10 and 6.13 and equation 6.23 for low-alloy steels."}
- {key: Leibowitz1988, text: "L. Leibowitz, R. A. Blomquist. *Thermal Conductivity and Thermal Expansion of Stainless Steels D9 and HT9.* International Journal of Thermophysics 9, 873, 1988. Equations 6 and 7."}
- {key: Betts, text: "W. S. Betts. *Metals Design Handbook.* DOE/HTGR-88106, General Atomics. [osti.gov/biblio/455553](https://www.osti.gov/biblio/455553)"}
- {key: SpecialMetals, text: "Special Metals. *INCONEL alloy 625* and *INCONEL alloy 690*. Product bulletins."}
- {key: Haynes, text: "Haynes International. *HASTELLOY N alloy.* Brochure H-2052."}
- {key: INL2011, text: "P. Sabharwall et al. *Feasibility Study of Secondary Heat Exchanger Concepts for the Advanced High Temperature Reactor.* INL/EXT-11-23076, Idaho National Laboratory, 2011. Table 2-20, the table of the supplier."}
- {key: GeorgiaTech, text: "Georgia Institute of Technology. *Thermophysical Properties Database of Gen3 CSP Materials: Hastelloy N.*"}
---
## Choosing

| Material | Class |
| --- | --- |
| Stainless steel 304 or 316 with constant density and heat capacity | `SS304`, `SS316` |
| The same steels, with all properties changing with temperature. For fast changes of temperature and above about 300 °C | `SS304_TRACE`, `SS316_TRACE` |
| Steel with 12 % chromium, for fuel cladding | `HT9` |
| Steel with 2.25 % chromium and 1 % molybdenum | `Cr225Mo1` |
| Nickel alloys 625 and 690 | `Inconel625`, `Inconel690` |
| Nickel alloy N (Hastelloy N) for molten salts, heat capacity of the supplier with its step near 570 °C | `Hastelloy_N_Haynes` |
| The same alloy, with a smooth heat capacity | `AlloyN` |

## Equations

$T$ is the temperature in kelvin and $t = T/1000$. The density is $\rho$, the heat capacity $c_p$ and the conductivity $\lambda$.

| Class | $\rho$ in kg/m³ | $c_p$ in J/(kg·K) |
| --- | --- | --- |
| `SS304` [AKSteel] | 8030 | 500 |
| `SS316` [AKSteel] | 7990 | 500 |
| `SS304_TRACE` [Kim1975] | $7984 - 265.1\,t - 115.8\,t^2$ | $4184\,(0.1122 + 0.03222\,t)$ |
| `SS316_TRACE` [Kim1975] | $8084 - 420.9\,t - 38.94\,t^2$ | $4184\,(0.1097 + 0.03174\,t)$ |
| `HT9` | 7470 | 460 |
| `Cr225Mo1` [IAEA2008] | 7800 | $482.1 - 298.3\,t + 740.7\,t^2$ |
| `Inconel625` [SpecialMetals] | 8440 | $335.6 + 252.9\,t - 5.378\,t^2$ |
| `Inconel690` [SpecialMetals] | 8190 | $370.3 + 269.4\,t - 1.341\,t^2$ |
| `AlloyN` | 8860 | $488.9 - 340.2\,t + 461.4\,t^2$ |
| `Hastelloy_N_Haynes` [INL2011] | 8860 | $409.9 + 142\,t + 39.25\,(T-845)/\sqrt{(T-845)^2+100}$ |

| Class | $\lambda$ in W/(m·K) |
| --- | --- |
| `SS304`, `SS316` [AKSteel] | $11.35 + 13\,t$ |
| `SS304_TRACE` [Kim1975] | $8.116 + 16.18\,t$ |
| `SS316_TRACE` [Kim1975] | $9.248 + 15.71\,t$ |
| `HT9` [Leibowitz1988] | $17.622 + 24.28\,t - 16.96\,t^2$ below 1027 K, $12.027 + 12.18\,t$ above 1050 K, joined smoothly |
| `Cr225Mo1` [Betts] | $32.06 + 22.74\,t - 26.08\,t^2$, constant above 1089 K |
| `Inconel625` [SpecialMetals] | $6.329 + 11.35\,t + 2.778\,t^2$ |
| `Inconel690` [SpecialMetals] | $6.219 + 19.70\,t - 0.6818\,t^2$ |
| `AlloyN` | $9.767 - 0.3208\,t + 14.64\,t^2$ |
| `Hastelloy_N_Haynes` | $12.36 - 7.407\,t + 19.29\,t^2$ |

The enthalpy is the integral of the heat capacity from 25 °C. A wall stores its mass times this enthalpy.

$$h(T) = \int_{298.15\,\mathrm{K}}^{T} c_p\, dT$$

{{curves | Properties of the steels and alloys of this page, calculated with the library over the full range that each package accepts. Large parts of the curves lie outside the data.}}

## Assumptions and limits

| Class | Accepts, °C | Data behind it |
| --- | --- | --- |
| `SS304`, `SS316` | 0 to 1500 | Heat capacity: mean from 0 to 100 °C. Conductivity: 100 and 500 °C. Melting starts at 1399 and 1371 °C [AKSteel] |
| `SS304_TRACE` | 0 to 3000 | Measured up to about 1330 °C, extended to melting near 1430 °C [Kim1975] |
| `SS316_TRACE` | 0 to 3000 | Heat capacity and conductivity measured up to about 900 °C, extended to melting near 1430 °C [Kim1975] |
| `HT9` | 0 to 1500 | Conductivity measured up to 930 °C [Leibowitz1988]. Density and heat capacity: constant values of stainless steels of the 400 series |
| `Cr225Mo1` | 0 to 1500 | Conductivity: 21 to 816 °C, within 3 %. Heat capacity: steels with 2 % chromium, 20 to 1100 °C, without the peak near 750 °C. Density: a steel with 1 % chromium [IAEA2008] |
| `Inconel625` | 0 to 1500 | Conductivity: 21 to 982 °C, within 1.2 %. Heat capacity: 21 to 1093 °C, within 0.5 %. Melting starts at 1290 °C [SpecialMetals] |
| `Inconel690` | 0 to 1500 | Conductivity: 100 to 1000 °C, within 0.5 %. Heat capacity: 25 to 1100 °C, within 0.2 % |
| `AlloyN`, `Hastelloy_N_Haynes` | 0 to 1500 | Conductivity: 200 to 700 °C. Heat capacity: 100 to 700 °C for `Hastelloy_N_Haynes`, 280 to 760 °C for `AlloyN`. The alloy melts from 1300 to 1400 °C [Haynes] |

- **Outside the accepted range** the divided solids and the walls made of them stop with a message. `Cylinder_FD`, the fuel rods made of it and the solids of `ModelicaMethod` go on with a warning. A function that you call alone gives a number without a message, and so does every class between the end of its data and the end of its accepted range.
- **Melting** is not included, neither the heat nor the change of properties.
- **Constant heat capacity.** At 700 °C `SS316_TRACE` has 588 J/(kg·K). `SS316` keeps 500 and so warms up 18 % faster there.
- **Alloy N above 800 °C.** Conductivity and the heat capacity of `AlloyN` rise steeply there. The curves are extrapolated.

## Use

- Redeclare `Material` of the wall or solid: `redeclare package Material = TRANSFORM.Media.Solids.SS316`. The models are described on the pages of [divided solids](../../HeatAndMassTransfer/DiscretizedModels/Conduction_1D.html) and [pipes with walls](../../Fluid/Pipes/GenericPipe_withWall.html).
- **Mass:** a solid keeps the mass that it has with the density at 25 °C. Give its cold size. The change of density with temperature does not change the heat it stores.
- **`use_constantDensity = true`** holds the density of the `_TRACE` classes at its value for `T_density`, by default 1500 °C. Set `T_density` too.
- **Molar mass:** all packages of this page keep the placeholder 0.1 kg/mol. Set `MM_const` before you use it.
- **Radiation and electric current:** the packages define no emissivity and no electrical resistivity.
- **Other alloy:** [materials of your own](CustomSolids/Lambda_20_d_7990_cp_500.html) shows a package to copy.

## Example

Two plates of steel 316, 20 mm thick and 0.01 m² in area, start at 200 °C. One side is held at 600 °C, the other at 200 °C.

{{code steels-and-alloys.mo}}

In the steady state `SS316` carries 4020 W and `SS316_TRACE` 3965 W. By hand: a conductivity that is linear in temperature counts with its value at the mean temperature, 673.15 K. These are 20.10 and 19.82 W/(m·K), times 0.01 m² · 400 K / 0.02 m.

## Implementation

The conductivity of most classes is held at its value for 0 K below 0 K. No real wall gets there, but a solver that searches for a steady start can try such temperatures, and a conductivity of zero would give it a false solution.
