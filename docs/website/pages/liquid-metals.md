---
title: Liquid sodium, sodium-potassium and lead-lithium
class: TRANSFORM.Media.Fluids.Sodium.LinearSodium_pT
kind: material
summary: Density, heat capacity, viscosity, conductivity and enthalpy of liquid sodium in four forms, of the alloy NaK and of the eutectic of lead and lithium. Fluid models take one of these packages as their `Medium`.
limit: The packages with a constant density cannot show natural circulation. For a loop that cools itself without a pump take `LinearSodium_pT` or `LinearNaK_22_78_pT`.
scope:
  code: Density, conductivity and Prandtl number against published data, energy balance of a volume
  validation: No measurement compared yet
not_applicable:
  calculation: The properties are formulas. Nothing is divided in space or time.
none:
  validation: The published data are themselves fitted to measurements. No measurement has been compared directly yet.
checks:
- kind: code
  what: "Density of `LinearSodium_pT`, 800 to 860 K"
  reference: "Line of the equations below, by hand. That line is within 0.3 % of [Fink1995]"
  test: TRANSFORMTest.Media.Fluids.LinearMedia_Sources
  vars: ["unitTests.x[14]"]
  page: fluid-properties
- kind: code
  what: "Density of `Sodium_simpleLinear`, 620 to 950 K"
  reference: "Equation of the source [Fink1995]"
  test: TRANSFORMTest.Media.Fluids.LinearMedia_Sources
  vars: ["unitTests.x[35]"]
  page: fluid-properties
- kind: code
  what: "Conductivity of `Sodium_simpleLinear`, 620 to 950 K"
  reference: "Equation of the source [Fink1995]"
  test: TRANSFORMTest.Media.Fluids.LinearMedia_Sources
  vars: ["unitTests.x[36]"]
  page: fluid-properties
- kind: code
  what: "Density of `Sodium_Incompressible`, 620 to 950 K"
  reference: "Equation of the source [Fink1995]"
  test: TRANSFORMTest.Media.Fluids.LinearMedia_Sources
  vars: ["unitTests.x[37]"]
  page: fluid-properties
- kind: code
  what: "Conductivity of `Sodium_Incompressible`, 620 to 950 K"
  reference: "Equation of the source [Fink1995]"
  test: TRANSFORMTest.Media.Fluids.LinearMedia_Sources
  vars: ["unitTests.x[38]"]
  page: fluid-properties
- kind: code
  what: "Density of `ConstantPropertyLiquidSodium` at 640 K"
  reference: "Equation of the source [Fink1995]"
  test: TRANSFORMTest.Media.Fluids.LinearMedia_Sources
  vars: ["unitTests.x[33]"]
  page: fluid-properties
- kind: code
  what: "Prandtl number of `ConstantPropertyLiquidSodium` at 640 K"
  reference: "Equations of the source [Fink1995]"
  test: TRANSFORMTest.Media.Fluids.LinearMedia_Sources
  vars: ["unitTests.x[34]"]
  page: fluid-properties
- kind: code
  what: "Density of NaK, 550 to 610 K"
  reference: "Line of the equations below, by hand. That line is within 0.5 % of the table of [IAEA2008]"
  test: TRANSFORMTest.Media.Fluids.LinearMedia_Sources
  vars: ["unitTests.x[12]"]
  page: fluid-properties
- kind: code
  what: "Prandtl number of NaK, 550 to 610 K"
  reference: "Equations below, by hand. Their viscosity is within 10 % of the table of [IAEA2008]"
  test: TRANSFORMTest.Media.Fluids.LinearMedia_Sources
  vars: ["unitTests.x[28]"]
  page: fluid-properties
- kind: code
  what: "Conductivity of lead-lithium at 743 K"
  reference: "Relation of the source, continued beyond its range [Zinkle1998]"
  test: TRANSFORMTest.Media.Fluids.Salts_Sources
  vars: ["unitTests.x[2]"]
  page: fluid-properties
- kind: code
  what: "Heat capacity at constant volume of `LinearSodium_pT` at 50 bar, and its temperature from the entropy, 600 and 1000 K"
  reference: "Equation below, by hand; for the temperature the one that the entropy was calculated from"
  test: TRANSFORMTest.Media.Fluids.LinearFluid_EntropyAndCv
  vars: ["unitTests.x[1]", "unitTests.x[3]"]
  page: fluid-properties
- kind: code
  what: "Enthalpy, entropy and internal energy of `Sodium_simpleLinear`, and the temperature from the first two, 400 to 1200 K"
  reference: "Integrals of the straight lines, by hand"
  test: TRANSFORMTest.Media.Fluids.SimpleMedium_States
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  page: fluid-properties
- kind: code
  what: "Temperature rise of 1 m³ of `Sodium_simpleLinear` that is heated with 875 W, 1 W/kg, from 600 K"
  reference: "Energy balance, by hand"
  test: TRANSFORMTest.Media.Fluids.SimpleMedium_Derivatives
  vars: ["unitTests.x[1]"]
  page: fluid-properties
- kind: code
  what: "Temperature of a volume of `ConstantPropertyLiquidSodium` or `ConstantPropertyLiquidPbLi` that is heated"
  reference: "Energy balance, by hand"
  test: TRANSFORMTest.Media.Fluids.ConstantLiquids_StoredHeat
  vars: ["unitTests.x[1]", "unitTests.x[4]"]
  page: fluid-properties
- kind: code
  what: "Lead-lithium in a volume with a fixed start (`FixedInitial`) but no start temperature: it starts at 743 K"
  reference: "Energy balance, by hand"
  test: TRANSFORMTest.Media.Fluids.ConstantLiquids_DefaultStart
  vars: ["unitTests.x[3]"]
  page: fluid-properties
not_covered: |
  - Measurements.
  - The viscosity of the sodium packages against [Fink1995] in a test. The deviations below were calculated outside Modelica.
  - Density and Prandtl number of `LinearSodium_pT` against a source below 800 K and above 860 K.
  - Density, heat capacity and viscosity of lead-lithium: no source is known.
  - The compressibility of `LinearSodium_pT` and `LinearNaK_22_78_pT`, for which no source is known.
references:
- {key: Fink1995, text: "J. K. Fink, L. Leibowitz. *Thermodynamic and Transport Properties of Sodium Liquid and Vapor.* ANL/RE-95/2, 1995."}
- {key: IAEA2008, text: "*Thermophysical Properties of Materials for Nuclear Engineering: A Tutorial and Collection of Data.* IAEA-THPH, International Atomic Energy Agency, 2008. Equation 3.52, Table 3.20."}
- {key: Zinkle1998, text: "S. J. Zinkle. *Summary of Physical Properties for Lithium, Pb-17Li, and (LiF)n-BeF2 Coolants.* APEX Study Meeting, 1998."}
- {key: Favuzza2024, text: "P. Favuzza. *Chemistry and relevant thermophysical properties of Pb84.3Li15.7 liquid solutions: Updated view and identification of new and coherent values.* Results in Materials 23, 100622, 2024."}
---
## Choosing

| Case | Class |
| --- | --- |
| Sodium loops, natural circulation, the usual choice | `LinearSodium_pT` |
| Heat capacity that changes with temperature, no effect of the pressure on the density | `Sodium_Incompressible` |
| Every property a straight line, for a comparison with a calculation of that kind | `Sodium_simpleLinear` |
| Constant properties, for a comparison with a hand calculation | `ConstantPropertyLiquidSodium` |
| Alloy of 22 % sodium and 78 % potassium by mass, liquid at room temperature | `LinearNaK_22_78_pT` |
| Eutectic of lead and lithium with 15.7 % lithium in atoms [Favuzza2024], often named Pb-17Li | `ConstantPropertyLiquidPbLi` |

Values at 800 K, for NaK at 550 K. Density in kg/m³, heat capacity in J/(kg·K), conductivity in W/(m·K), viscosity in mPa·s:

| Class | Density | Heat capacity | Conductivity | Viscosity |
| --- | --- | --- | --- | --- |
| `LinearSodium_pT` | 827 | 1293 | 64.9 | 0.222 |
| `Sodium_Incompressible` | 826 | 1301 | 65.4 | 0.219 |
| `Sodium_simpleLinear` | 827 | 1293 | 64.9 | 0.278 |
| `ConstantPropertyLiquidSodium` | 863 | 1251 | 71.0 | 0.300 |
| `LinearNaK_22_78_pT` | 800 | 892 | 25.4 | 0.256 |
| `ConstantPropertyLiquidPbLi` | 9637 | 188 | 16.4 | 1.231 |

The functions `d_T`, `cp_T`, `eta_T` and `lambda_T` in `Sodium.Utilities` and `NaK.Utilities_22_78` give one property from the temperature alone. Lithium is among the [building blocks of media](../../BaseProperties1Phase.html).

## Equations

**`LinearSodium_pT` and `LinearNaK_22_78_pT`.** The density is a straight line in temperature and pressure, and the heat capacity is constant:

$$\rho = \rho_0 \left[1 - \beta (T - T_0) + \kappa (p - p_0)\right]$$

$$h = h_0 + c_p (T - T_0) + \frac{1 - \beta T_0}{\rho_0}(p - p_0), \qquad c_v = c_p - \frac{T \beta^2 \rho_0}{\kappa \rho^2}$$

$T_0$ is `reference_T`, 800 K for sodium and 550 K for NaK, and $p_0$ = 1 bar is `reference_p`. $\rho_0$ and $c_p$ are taken from the functions of the liquid at $T_0$. $\beta$ is `beta_const`, the thermal expansion, and $\kappa$ is `kappa_const`, the compressibility. $h_0$ is $c_p (T_0 - 273.15\,\mathrm{K})$, for sodium with 74 650 J/kg added. The functions, with $T$ in kelvin:

| Property | Sodium | NaK, fitted to [IAEA2008] |
| --- | --- | --- |
| $\rho$ in kg/m³ | $1019.6 - 0.24093\,T$ | $933.68 - 0.2424\,T$ |
| $c_p$ in J/(kg·K) | $1287 + 0.0074338\,T$ | $1109.9 - 0.60967\,T + 3.884 \cdot 10^{-4}\,T^2$ |
| $\eta$ in mPa·s | $0.079419\,e^{822.5/T}$ | $0.093083\,e^{556/T}$ |
| $\lambda$ in W/(m·K) | $99.3504 - 0.043096\,T$ | $15.0006 + 0.0302877\,T - 2.08095 \cdot 10^{-5}\,T^2$ |

The origin of the coefficients for sodium is not known. They were compared with [Fink1995], see below.

**`Sodium_simpleLinear`** uses the same lines for density, heat capacity and conductivity, and the line $0.52303 - 3.0655 \cdot 10^{-4}\,T$ for the viscosity in mPa·s. The enthalpy is the integral of the heat capacity from 298.15 K.

**`Sodium_Incompressible`** fits straight lines to tables from 400 to 1500 K, and for the viscosity a polynomial of third degree for $\ln \eta$ over $1/T$. The enthalpy is the integral of the heat capacity.

**Constant packages.** All properties have one value, and enthalpy and internal energy are both $c_p (T - 298.15\,\mathrm{K})$.

{{curves | Properties of the liquids of this page, calculated with the library.}}

## Assumptions and limits

| Class | Range of the data | Outside |
| --- | --- | --- |
| `LinearSodium_pT` | Compared from 500 to 1200 K | The formulas go on, without a message |
| `LinearNaK_22_78_pT` | Density 273 to 1273 K, heat capacity and conductivity 273 to 1573 K, viscosity 283 to 783 K | The same |
| `Sodium_simpleLinear` | Compared from 500 to 1200 K | The run stops below 273.15 K and above 1400 K |
| `Sodium_Incompressible` | Tables from 400 to 1500 K | The run stops below 273.15 K and above 1600 K |
| `ConstantPropertyLiquidSodium` | Values fit about 640 K | The run stops below 273.15 K and above 1400 K |
| `ConstantPropertyLiquidPbLi` | Values at 743 K | The run stops below 508 K and above 1000 K |

- **The message comes from the components.** A function of a package that you call alone gives a number outside the range, without a message.
- **Freezing and boiling** are not part of any package. Sodium melts at 371 K, and no package gives a message there.
- **Functions of sodium against [Fink1995], 500 to 1200 K:** density within 0.5 %, heat capacity within 3.5 %, conductivity within 4 %. The viscosity is within 3 %. The straight line of the density in `LinearSodium_pT` is within 0.4 % of the function.
- **Viscosity of `Sodium_simpleLinear`:** a straight line cannot follow it. It is 9 % low at 510 K and 23 % high at 840 K.
- **`ConstantPropertyLiquidSodium` at 800 K:** density 4 %, viscosity 33 % and conductivity 13 % too high.
- **NaK:** the viscosity is up to 10 % off to 783 K, 16 % high at 973 K and 30 % high at 1200 K. The heat capacity stays at 892 J/(kg·K), whereas that of the function lies between 871 and 973 from 273 to 1100 K.
- **Compressibility.** $\kappa$ = 2.89 · 10⁻¹⁰ 1/Pa of the linear packages is an assumed value. It sets the velocity of sound and the pressure rise in a volume that is full of liquid and closed. Do not rely on either.
- **Conductivity of lead-lithium** is $1.95 + 0.0195\,T$ at 743 K. The source gives this line for 508 to 625 K [Zinkle1998].

## Use

- Redeclare the medium of every component of a circuit with the same package: `redeclare package Medium = TRANSFORM.Media.Fluids.Sodium.LinearSodium_pT`.
- **Start values:** set the start temperatures of the components. The default is 800 K for most packages of sodium and for NaK, 673 K for `Sodium_Incompressible` and 743 K for lead-lithium.
- **Closed circuit:** put an expansion tank or a pressure boundary into it. Sodium expands by 2.8 % per 100 K.
- **Heat transfer:** the Prandtl number is about 0.004 to 0.03. Take a [correlation for liquid metals](../../../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/SinglePhase/ExternalFlow/LiquidMetal/Nu_Borishanskii.html), not one for water.
- **Enthalpies** of two packages have different zeros. `LinearSodium_pT` has 755.8 kJ/kg at 800 K, which contains the heat of melting. Compare differences only.
- **Cold sodium:** for a loop near 500 K, `LinearSodium_pT(reference_T=500, beta_const=2.68e-4)` takes the density and its slope there.

## Example

1 m³ of sodium is heated with 1 MW from 700 K for 100 s. What does not fit into the vessel any more flows out.

{{code liquid-metals.mo}}

The sodium reaches 792.14 K, and 21.5 kg flow out. By hand, with the density $\rho$ of the medium: the heat is $\int \rho\, c_p\, dT$ times the volume, which gives 792.14 K. With the mass at the start, 850.2 kg, it would be 791.0 K.
