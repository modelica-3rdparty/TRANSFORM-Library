---
title: Heat transfer oils, glycol and engine oil
class: TRANSFORM.Media.Fluids.Therminol_66.LinearTherminol66_A_250C
kind: material
summary: Density, heat capacity, viscosity, conductivity and enthalpy of Therminol 66, DOWTHERM A, a mixture of ethylene glycol and water, and engine oil. Fluid models take one of these packages as their `Medium`.
limit: The packages with the name `Linear...` keep one heat capacity for all temperatures. That of an oil rises by 15 to 20 % per 100 K, so set `reference_T` to the mean temperature of your process.
scope:
  code: Density, heat capacity, viscosity and vapor pressure against data of the suppliers
  validation: No measurement compared yet
not_applicable:
  calculation: The properties are formulas and tables. Nothing is divided in space or time.
none:
  validation: The data of the suppliers are themselves based on measurements. No measurement has been compared directly yet.
checks:
- kind: code
  what: "Density of `LinearTherminol66_A_250C`, 250 to 310 °C"
  reference: "Equation of the supplier [Solutia1998]"
  test: TRANSFORMTest.Media.Fluids.LinearMedia_Sources
  vars: ["unitTests.x[15]"]
  page: fluid-properties
- kind: code
  what: "Prandtl number of the same, with the heat capacity at 250 °C"
  reference: "Equations of the supplier [Solutia1998]"
  test: TRANSFORMTest.Media.Fluids.LinearMedia_Sources
  vars: ["unitTests.x[31]"]
  page: fluid-properties
- kind: code
  what: "Density and heat capacity of `TableBasedTherminol66`, 150 to 300 °C"
  reference: "Table of the supplier [Solutia1998]"
  test: TRANSFORMTest.Media.Fluids.LinearMedia_Sources
  vars: ["unitTests.x[39]", "unitTests.x[40]"]
  page: fluid-properties
- kind: code
  what: "Density, enthalpy and its rate of change of `TableBasedTherminol66`, 100 to 300 °C"
  reference: "Table of the supplier, and integral of its equation for the heat capacity [Solutia1998]"
  test: TRANSFORMTest.Media.Fluids.TableBased_States
  vars: ["unitTests.x[7]", "unitTests.x[8]", "unitTests.x[9]"]
  page: fluid-properties
- kind: code
  what: "Rise of the entropy of `TableBasedTherminol66`, 300 to 600 K"
  reference: "Integral of the equation of the supplier, calculated outside Modelica [Solutia1998]"
  test: TRANSFORMTest.Media.Fluids.TableBased_Entropy
  vars: ["unitTests.x[1]"]
  page: fluid-properties
- kind: code
  what: "Vapor pressure of Therminol 66, 150 to 350 °C"
  reference: "Table of the supplier [Solutia1998]"
  test: TRANSFORMTest.Media.Saturation_PowerLaw
  vars: ["unitTests.x[8]"]
  page: fluid-properties
- kind: code
  what: "Density of `LinearDOWTHERM_A_95C`, 95 to 155 °C"
  reference: "Line of the equations below, by hand. That line is within about 1 % of the table of [Dow]"
  test: TRANSFORMTest.Media.Fluids.LinearMedia_Sources
  vars: ["unitTests.x[1]"]
  page: fluid-properties
- kind: code
  what: "Prandtl number of the same, with the heat capacity at 95 °C"
  reference: "Equations below, by hand. Their viscosity is within 3 % of the table of [Dow] from 15 to 405 °C"
  test: TRANSFORMTest.Media.Fluids.LinearMedia_Sources
  vars: ["unitTests.x[17]"]
  page: fluid-properties
- kind: validation
  what: "Viscosity of `LinearDOWTHERM_A_95C` at 15 to 405 °C, `TableBasedTherminol66` at 0 to 380 °C and `EngineOilUnused` at 260 to 400 K"
  reference: Tables of [Dow], [Solutia1998] and [Bejan2004]
  test: TRANSFORMTest.Media.Fluids.OilViscosity_Tables
  result: "Within 3 %, 3 % and 1 %"
  page: fluid-properties
- kind: code
  what: "Viscosity of ethylene glycol with 50 % water, −18 to 121 °C"
  reference: "Data of the supplier [MEGlobal]"
  test: TRANSFORMTest.Media.Fluids.EthyleneGlycol_Viscosity
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: fluid-properties
- kind: code
  what: "Molar mass of ethylene glycol with 50 % water"
  reference: "Sum over the composition, by hand"
  test: TRANSFORMTest.Media.Fluids.MolarMasses
  vars: ["unitTests.x[1]"]
  page: fluid-properties
- kind: code
  what: "Density of ethylene glycol with 50 % water by its function, −18 to 121 °C"
  reference: "Data of the supplier, Figure 17 [MEGlobal]"
  test: TRANSFORMTest.Media.Fluids.EthyleneGlycol_Density
  vars: ["unitTests.x[1]"]
  page: fluid-properties
- kind: code
  what: "Density of `LinearEthyleneGlycol_50_Water`, −18 to 121 °C"
  reference: "Data of the supplier, Figure 17 [MEGlobal]"
  test: TRANSFORMTest.Media.Fluids.EthyleneGlycol_Density
  vars: ["unitTests.x[2]"]
  note: The density of the medium is a straight line, so the limit is 0.3 to 2 %, wider far from 20 °C.
  page: fluid-properties
not_covered: |
  - Measurements.
  - Heat capacity and conductivity of the glycol mixture.
  - The conductivity of `TableBasedTherminol66`.
  - `EngineOilUnused`, apart from the deviations below.
  - The compressibility of the linear packages, for which no source is known.
references:
- {key: Solutia1998, text: "Solutia. *Therminol 66: High Performance Highly Stable Heat Transfer Fluid.* 1998."}
- {key: Dow, text: "Dow Chemical Company. *DOWTHERM A Heat Transfer Fluid.* Technical data sheet, form 176-01472."}
- {key: MEGlobal, text: "MEGlobal. *Ethylene Glycol Product Guide.* Figures 7 to 9 and 17."}
- {key: Dow2008, text: "Dow Chemical Company. *Engineering and Operating Guide for DOWTHERM SR-1 and DOWTHERM 4000 Inhibited Ethylene Glycol-based Heat Transfer Fluids.* Form 180-01190, 2008."}
- {key: Bejan2004, text: "A. Bejan. *Convection Heat Transfer*, 3rd edition. John Wiley & Sons, 2004."}
---
## Choosing

| Case | Class |
| --- | --- |
| Therminol 66 in a narrow range of temperature, or where friction matters | `LinearTherminol66_A_250C` |
| Therminol 66 in a wide range of temperature, where the stored or transferred heat matters | `TableBasedTherminol66` |
| DOWTHERM A, a mixture of diphenyl oxide and biphenyl | `LinearDOWTHERM_A_95C` |
| Ethylene glycol and water, 50 % each by mass | `LinearEthyleneGlycol_50_Water` |
| Engine oil, unused | `EngineOilUnused` |

Density in kg/m³, heat capacity in J/(kg·K), conductivity in W/(m·K), viscosity in mPa·s:

| Class | At | Density | Heat capacity | Conductivity | Viscosity |
| --- | --- | --- | --- | --- | --- |
| `LinearTherminol66_A_250C` | 250 °C | 847 | 2380 | 0.101 | 0.57 |
| `LinearDOWTHERM_A_95C` | 95 °C | 998 | 1785 | 0.127 | 1.03 |
| `LinearEthyleneGlycol_50_Water` | 20 °C | 1065 | 3467 | 0.416 | 3.69 |
| `EngineOilUnused` | 300 K | 884 | 1911 | 0.144 | 460 |

The functions `d_T`, `cp_T`, `eta_T` and `lambda_T` in the `Utilities` packages give one property from the temperature alone. `Utilities_Therminol_66.vaporPressure_T` gives the vapor pressure of Therminol 66, which no medium uses.

## Equations

**Linear packages.** The density is a straight line in temperature and pressure, and the heat capacity is constant:

$$\rho = \rho_0 \left[1 - \beta (T - T_0) + \kappa (p - p_0)\right]$$

$$h = h_0 + c_p (T - T_0) + \frac{1 - \beta T_0}{\rho_0}(p - p_0)$$

$T_0$ is `reference_T`, the temperature in the name of the class; for the glycol mixture it is 20 °C. $p_0$ = 1 bar is `reference_p`. $\rho_0$ and $c_p$ are taken from the functions of the liquid at $T_0$. $\beta$ is `beta_const`, the thermal expansion, and $\kappa$ is `kappa_const`, the compressibility. $h_0 = c_p (T_0 - 273.15\,\mathrm{K})$, so the enthalpy is zero at 0 °C and 1 bar.

The functions, with $T$ in kelvin and $\vartheta$ in °C:

| Property | Therminol 66 [Solutia1998] | DOWTHERM A, fitted to [Dow] | Glycol with water [MEGlobal] |
| --- | --- | --- | --- |
| $\rho$ in kg/m³ | $1020.62 - 0.614254\,\vartheta - 3.21 \cdot 10^{-4}\,\vartheta^2$ | $1326.10 - 0.891977\,T$ | $1074.69 - 0.46739\,\vartheta - 0.0017747\,\vartheta^2$ |
| $c_p$ in J/(kg·K) | $1496.005 + 3.313\,\vartheta + 8.970785 \cdot 10^{-4}\,\vartheta^2$ | $754.676 + 2.79813\,T$ | $3406.1 + 3.0606\,\vartheta$ |
| $\eta$ in mPa·s | $10^{-3} \rho\, e^{586.375/(\vartheta + 62.5) - 2.2809}$ | $10^3\, e^{-14.68391 + 6117.467/T - 1.954432 \cdot 10^6/T^2 + 2.797788 \cdot 10^8/T^3}$ | $e^{691.856/(T - 148.398) - 3.47509}$ |
| $\lambda$ in W/(m·K) | $0.118294 - 3.3 \cdot 10^{-5}\,\vartheta - 1.5 \cdot 10^{-7}\,\vartheta^2$ | $0.185606 - 1.60002 \cdot 10^{-4}\,T$ | $0.41425 + 1.5524 \cdot 10^{-4}\,\vartheta - 2.4171 \cdot 10^{-6}\,\vartheta^2$ |

The vapor pressure of Therminol 66 is $1000\, e^{17.6371 - 9094.51/(\vartheta + 340)}$ in Pa.

**`TableBasedTherminol66` and `EngineOilUnused`** fit polynomials of the second degree to tables of density, heat capacity and conductivity, and one for $\ln \eta$ over $1/T$, of the fourth degree for Therminol 66 and the third for the engine oil. The enthalpy is the integral of the heat capacity. The data of the engine oil are from [Bejan2004].

{{curves | Properties of the liquids of this page, calculated with the library at 10 bar, the glycol mixture at 3 bar and the engine oil at 1 bar. The linear packages keep the heat capacity at one value.}}

## Assumptions and limits

| Class | Range of the data | Outside |
| --- | --- | --- |
| `LinearTherminol66_A_250C` | 0 to 380 °C | The formulas go on, without a message |
| `LinearDOWTHERM_A_95C` | 15 to 300 °C, viscosity 15 to 405 °C | The same |
| `LinearEthyleneGlycol_50_Water` | −18 to 121 °C | The same |
| `TableBasedTherminol66` | 0 to 380 °C | The run stops with a message |
| `EngineOilUnused` | 260 to 400 K | The run stops with a message |

- **Heat capacity of the linear packages.** Therminol 66: the constant value of 250 °C is 18 % high at 150 °C. DOWTHERM A: that of 95 °C is 14 % low at 200 °C. Glycol: that of 20 °C is 7 % low at 100 °C.
- **Density of the linear packages.** Therminol 66: within 1.3 % of the function from 0 to 380 °C. DOWTHERM A: about 1 % off the table up to 300 °C, 3 % high at 355 °C. Glycol: 1 % high at 100 °C and 2 % at 120 °C.
- **Engine oil.** The polynomials are within 0.3 % of the table, except for the viscosity with 1 %.
- **Glycol mixture.** The data are for glycol and water without inhibitors. For an inhibited product with 50 % glycol by volume, [Dow2008] gives a heat capacity 5 to 6 % lower from 10 to 40 °C, a viscosity up to 10 % higher and a conductivity 12 % lower at 20 °C.
- **The message comes from the components.** A function of a package that you call alone gives a number outside the range, without a message.
- **Boiling** is not part of any package, and there is no message when the pressure falls below the vapor pressure.
- **Compressibility.** $\kappa$ = 2.89 · 10⁻¹⁰ 1/Pa of the linear packages is an assumed value. It sets the velocity of sound and the pressure rise in a volume that is full of liquid and closed. Do not rely on either. Above 227 °C in `LinearDOWTHERM_A_95C` and 353 °C in `LinearTherminol66_A_250C` it does not fit the thermal expansion: the velocity of sound is then 0 and the heat capacity at constant volume negative, each with a warning where a model uses it.

## Use

- **Set `reference_T` to the mean temperature of your process** where you declare the package: `package Oil = TRANSFORM.Media.Fluids.Therminol_66.LinearTherminol66_A_250C(reference_T=498.15)`. Density and heat capacity are then taken there. The example shows the effect. The default start temperature stays that of the package.
- **Set `beta_const` with it** when the density matters, as for natural circulation or an expansion tank. It is the fall of the density per kelvin over the density, both at `reference_T`. For Therminol 66 it is 8.76 · 10⁻⁴ 1/K at 225 °C and 9.15 · 10⁻⁴ 1/K at 250 °C; the default is 8.77 · 10⁻⁴. A much larger `beta_const` needs a larger `kappa_const` too; the medium warns at the start when the two do not fit at `reference_T`.
- **All components of one circuit** need the same package with the same settings. Declare it once and use its name.
- **Closed circuit:** put an expansion tank or a pressure boundary into it.
- **Engine oil** has no molar mass, because its composition is not set. The medium gives the placeholder 0.1 kg/mol: do not use molar quantities, and not its vapor pressure either.

## Example

10 kg/s of Therminol 66 are heated from 150 to 300 °C. How much heat this takes is calculated with the linear package as it is, with `reference_T` at the mean temperature of 225 °C, and with the table.

{{code heat-transfer-oils.mo}}

| Medium | Heat |
| --- | --- |
| `LinearTherminol66_A_250C` | 3.570 MW |
| The same with `reference_T = 498.15` | 3.430 MW |
| `TableBasedTherminol66` | 3.433 MW |

The integral of the supplier's equation for the heat capacity gives 3.433 MW. As it is, the linear package is 4 % too high here.
