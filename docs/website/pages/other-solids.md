---
title: Pure metals, graphite, ceramics, insulation and gap materials
class: TRANSFORM.Media.Solids.Tungsten
kind: material
summary: Density, heat capacity, conductivity and enthalpy of tungsten, molybdenum, rhenium, beryllium and copper, of graphite, ceramics, boron carbide, concrete and insulation, and of helium and sodium that do not flow. Models of solids take one of these packages as their material.
limit: Graphite, beryllium and insulation differ from grade to grade. The conductivity of the graphites, of alumina and of glass fiber has no known source. Compare it with data for your grade.
scope:
  code: Metals, graphite, insulation and helium against published values
  validation: No measurement compared yet
not_applicable:
  calculation: The properties are formulas and tables. Nothing is divided in space or time.
none:
  validation: The published values are themselves fitted to measurements. No measurement has been compared directly yet.
checks:
- kind: code
  what: "Conductivity of `Molybdenum` and `Tungsten`, 600 to 1500 K"
  reference: "Table of recommended values [IAEA2008]"
  test: TRANSFORMTest.Media.Solids.Metals_Sources
  vars: ["unitTests.x[9]", "unitTests.x[10]"]
  page: solid-properties
- kind: code
  what: "Heat capacity of `Molybdenum` and its enthalpy above 25 °C, 600 to 1500 K"
  reference: "NIST-JANAF tables [Chase1998]"
  test: TRANSFORMTest.Media.Solids.Metals_Sources
  vars: ["unitTests.x[19]", "unitTests.x[25]"]
  page: solid-properties
- kind: code
  what: "The same for `Tungsten`"
  reference: "NIST-JANAF tables [Chase1998]"
  test: TRANSFORMTest.Media.Solids.Metals_Sources
  vars: ["unitTests.x[20]", "unitTests.x[26]"]
  page: solid-properties
- kind: code
  what: "Heat capacity of `Beryllium`, 400 to 1000 K"
  reference: "Equation of the source, calculated outside Modelica [NIST]"
  test: TRANSFORMTest.Media.Solids.Metals_Sources
  vars: ["unitTests.x[18]"]
  page: solid-properties
- kind: code
  what: "Enthalpy of `Beryllium` above 25 °C, 400 to 1400 K"
  reference: "Integral of the heat capacity of the source, by hand [NIST]"
  test: TRANSFORMTest.Media.Solids.Enthalpies_FromHeatCapacity
  vars: ["unitTests.x[1]"]
  page: solid-properties
- kind: code
  what: "Conductivity of `OFHC_RRR200`, 100 to 300 K"
  reference: "Mean of the values for residual resistivity ratios of 150 and 300 [NISTcryo]"
  test: TRANSFORMTest.Media.Solids.Metals_Sources
  vars: ["unitTests.x[11]"]
  page: solid-properties
- kind: code
  what: "Heat capacity of `Graphite_0`, 500 to 1500 K. The other graphites have the same formula"
  reference: "Table of recommended values [IAEA2008]"
  test: TRANSFORMTest.Media.Solids.Nonmetals_Sources
  vars: ["unitTests.x[11]"]
  page: solid-properties
- kind: code
  what: "Conductivity of `FOAMGLAS`, 10 to 204 °C"
  reference: "Data sheet of the supplier [Owens]"
  test: TRANSFORMTest.Media.Solids.Nonmetals_Sources
  vars: ["unitTests.x[18]"]
  page: solid-properties
- kind: code
  what: "Density of `Helium` at 1 bar, 100 to 1100 °C"
  reference: "Published table [IAEA2008]"
  test: TRANSFORMTest.Media.Solids.Helium_GapGas
  vars: ["unitTests.x[1]"]
  page: solid-properties
- kind: code
  what: "Conductivity of `Helium` at 1 bar, 100 to 1100 °C"
  reference: "Published table [IAEA2008]"
  test: TRANSFORMTest.Media.Solids.Helium_GapGas
  vars: ["unitTests.x[2]"]
  page: solid-properties
- kind: code
  what: "The same from 0 to 1500 °C, the full range of the package"
  reference: "Equation of state and transport equations of CoolProp"
  test: TRANSFORMTest.Media.Solids.Helium_GapGas
  vars: ["unitTests.x[5]"]
  page: solid-properties
- kind: code
  what: "Density and heat capacity of `Sodium`"
  reference: "Published table at 943 K [IAEA2008]"
  test: TRANSFORMTest.Media.Solids.Metals_Sources
  vars: ["unitTests.x[15]", "unitTests.x[21]"]
  page: solid-properties
- kind: code
  what: "Enthalpy of `Tungsten` and `Molybdenum` from 260 to 1360 K, zero at 25 °C"
  reference: "Integral of the curve of the heat capacity, outside Modelica"
  test: TRANSFORMTest.Media.Solids.SplineAlloys_Enthalpy
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: solid-properties
- kind: code
  what: "Temperature of a block of `Tungsten` that starts at the default temperature and is heated"
  reference: "Energy balance, outside Modelica"
  test: TRANSFORMTest.Media.Solids.SplineAlloys_Enthalpy
  vars: ["unitTests.x[5]"]
  page: solid-properties
- kind: code
  what: "Conductivity of `Rhenium`, 300 to 2600 K"
  reference: "Recommended values [Ho1972]"
  test: TRANSFORMTest.Media.Solids.Rhenium_Conductivity
  vars: ["unitTests.x[1]"]
  page: solid-properties
- kind: code
  what: "Conductivity of `Beryllium`, 373 to 1560 K"
  reference: "Published table [IAEA2008]"
  test: TRANSFORMTest.Media.Solids.Beryllium_Conductivity
  vars: ["unitTests.x[1]"]
  page: solid-properties
- kind: code
  what: "Heat capacity of `OFHC_RRR200`, 50 to 700 K, and its enthalpy above 25 °C, 100 to 700 K"
  reference: "Published values [NISTcryo] [Chase1998]"
  test: TRANSFORMTest.Media.Solids.Copper_HeatCapacity
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: solid-properties
- kind: code
  what: "Conductivity of `OFHC_RRR200`, 400 to 700 K"
  reference: "Recommended values [Ho1972]"
  test: TRANSFORMTest.Media.Solids.Copper_HeatCapacity
  vars: ["unitTests.x[3]"]
  page: solid-properties
- kind: code
  what: "Heat capacity of `FiberGlassGeneric`, 300 and 600 K, and its enthalpy above 25 °C, 400 to 600 K"
  reference: "Value for bonded glass fiber [NCEL1983]"
  test: TRANSFORMTest.Media.Solids.FiberGlass_HeatCapacity
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: solid-properties
- kind: code
  what: "Heat capacity of `B4C` and its enthalpy above 25 °C, 400 to 2600 K"
  reference: "NIST-JANAF tables [Chase1998]"
  test: TRANSFORMTest.Media.Solids.BoronCarbideConcrete_Properties
  vars: ["unitTests.x[2]", "unitTests.x[3]"]
  page: solid-properties
- kind: code
  what: "Conductivity of `B4C`, 300 to 2600 K"
  reference: "Equation of the source, calculated outside Modelica [MATPRO]"
  test: TRANSFORMTest.Media.Solids.BoronCarbideConcrete_Properties
  vars: ["unitTests.x[4]"]
  page: solid-properties
- kind: code
  what: "Heat capacity, enthalpy and conductivity of `Concrete`, 20 to 940 °C"
  reference: "Equations of the source, calculated outside Modelica [NRC2010]"
  test: TRANSFORMTest.Media.Solids.BoronCarbideConcrete_Properties
  vars: ["unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]"]
  page: solid-properties
- kind: code
  what: "Density of `B4C` and `Concrete`"
  reference: "Values of the source [PNNL2006]"
  test: TRANSFORMTest.Media.Solids.BoronCarbideConcrete_Properties
  vars: ["unitTests.x[1]", "unitTests.x[5]"]
  page: solid-properties
- kind: code
  what: "Temperature of a block of `B4C`, `Concrete` and `Beryllium`, heated with constant power, beryllium through its change of structure"
  reference: "Energy balance, solved outside Modelica"
  test: TRANSFORMTest.Media.Solids.SolidBlocks_Heated
  vars: ["unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]"]
  page: solid-properties
not_covered: |
  - Measurements.
  - The conductivity of the graphites, `Alumina` and `FiberGlassGeneric`, and the heat capacity of `Alumina`: no source is known.
  - Density, heat capacity and conductivity of `YSZ`: no source is known.
  - Heat capacity and conductivity of `Tungsten` and `Molybdenum` below 600 K and above 1500 K.
  - Electrical resistivity and thermal expansion of copper.
references:
- {key: MATPRO, text: "*SCDAP/RELAP5/MOD3.1 Code Manual, Volume 4: MATPRO.* NUREG/CR-6150, 1995. Equations 8-8 and 8-9."}
- {key: NRC2010, text: "D. J. Naus. *A Compilation of Elevated Temperature Concrete Material Property Data and Information for Use in Assessments of Nuclear Power Plant Reinforced Concrete Structures.* NUREG/CR-7031, 2010. Equations 2.87 and 2.118 to 2.121."}
- {key: PNNL2006, text: "*Compendium of Material Composition Data for Radiation Transport Modeling.* PNNL-15870, Pacific Northwest National Laboratory, 2006."}
- {key: TPRC, text: "Y. S. Touloukian et al. *Thermophysical Properties of Matter, The TPRC Data Series.* 1970-1971. Volume 1, conductivity; volume 4, heat capacity."}
- {key: Chase1998, text: "M. W. Chase. *NIST-JANAF Thermochemical Tables*, 4th edition. Journal of Physical and Chemical Reference Data, Monograph 9, 1998."}
- {key: IAEA2008, text: "*Thermophysical Properties of Materials for Nuclear Engineering: A Tutorial and Collection of Data.* IAEA-THPH, International Atomic Energy Agency, 2008. Beryllium: equation 4.9 and Tables 4.11 and 4.12. Helium: Table 3.2."}
- {key: Ho1972, text: "C. Y. Ho, R. W. Powell, P. E. Liley. *Thermal Conductivity of the Elements.* Journal of Physical and Chemical Reference Data 1, 279, 1972."}
- {key: NIST, text: "*NIST Chemistry WebBook, SRD 69.* Beryllium, condensed phase. [webbook.nist.gov](https://webbook.nist.gov)"}
- {key: NISTb4c, text: "*NIST Chemistry WebBook, SRD 69.* Boron carbide, condensed phase. [webbook.nist.gov](https://webbook.nist.gov)"}
- {key: NISTcryo, text: "National Institute of Standards and Technology. *Cryogenic Material Properties: OFHC Copper.*"}
- {key: Auerkari1996, text: "P. Auerkari. *Mechanical and Physical Properties of Engineering Alumina Ceramics.* VTT Research Notes 1792, 1996. Equations 3 and 5."}
- {key: NCEL1983, text: "D. E. Croy et al. *Handbook of Thermal Insulation Applications.* CR 83.005, Naval Civil Engineering Laboratory, 1983. Tables 3-4 and 3-14."}
- {key: Owens, text: "Owens Corning. *FOAMGLAS ONE insulation.* Data sheet."}
---
## Choosing

Values at 300 K, density in kg/m³, heat capacity in J/(kg·K), conductivity in W/(m·K):

| Material | Class | Density | Heat capacity | Conductivity |
| --- | --- | --- | --- | --- |
| Tungsten | `Tungsten` | 19 300 | 132 | 178 |
| Molybdenum | `Molybdenum` | 10 220 | 248 | 138 |
| Rhenium | `Rhenium` | 20 800 | 134 | 48 |
| Beryllium | `Beryllium` | 1850 | 1825 | 156 |
| Copper for low temperature, residual resistivity ratio 200 | `OFHC_RRR200` | 8917 | 387 | 399 |
| Nuclear graphite, not irradiated | `Graphite_0` | 1777 | 771 | 135 |
| The same after 0.2, 0.5, 1 and 3 to 8 · 10²⁵ neutrons per m² | `Graphite_1` to `Graphite_4` | 1777 | 771 | 79, 44, 30, 28 |
| Zirconia with yttria | `YSZ` | 6000 | 600 | 2.5 |
| Alumina | `Alumina` | 3950 | 771 | 33 |
| Boron carbide, a neutron absorber | `B4C` | 2520 | 979 | 30 |
| Concrete with quartz gravel and sand | `Concrete` | 2300 | 900 | 1.7 |
| Cellular glass insulation | `FOAMGLAS` | 117 | 770 | 0.042 |
| Glass fiber insulation | `FiberGlassGeneric` | 72 | 960 | 0.034 |
| Helium at 1 bar that does not flow, for a fuel gap | `Helium` | 0.16 | 5193 | 0.153 |
| Liquid sodium that does not flow, about 670 °C | `Sodium` | 791 | 1251 | 58 |

For fluids that flow take a package from `Media.Fluids` or `Media.IdealGases`.

## Equations

`Tungsten` and `Molybdenum` have a constant density, and smooth curves through tables of heat capacity and conductivity [TPRC]. `YSZ` and `Sodium` are constant. The others are formulas, with $T$ in kelvin, $t = T/1000$ and $\vartheta$ in °C:

| Class | $c_p$ in J/(kg·K) |
| --- | --- |
| `Rhenium` | $126.6 + 24.33\,t$ |
| `Beryllium` [NIST] | $(21.207 + 5.688\,t + 0.968\,t^2 - 0.00175\,t^3 - 0.5875/t^2)/0.009012$ below 1494 K; for the change of structure above, see below |
| `OFHC_RRR200` | $324.7\,E(257.4/T) + 65.91\,E(118.4/T) + 55.75\,t$, with $E(y) = y^2 e^y/(e^y-1)^2$ |
| `Graphite_0` to `Graphite_4` | $-144.0 + 3667.7\,t - 2200\,t^2 + 462.5\,t^3$ |
| `Alumina` | $1117 + 0.14\,\vartheta - 411\, e^{-0.006\,\vartheta}$ |
| `B4C` [NISTb4c] | $(95.999 + 23.165\,t - 0.4096\,t^2 + 0.0814\,t^3 - 4.395/t^2)/0.055255$ |
| `Concrete` [NRC2010] | 900 up to 100 °C, 1000 at 200 °C, 1100 from 400 °C, straight lines between. The source prints 900 for 1000 in the line from 200 °C, which would then jump |
| `FOAMGLAS` [Owens], `FiberGlassGeneric` [NCEL1983], `Helium` | Constant: 770, 960, 5193 |

| Class | $\lambda$ in W/(m·K) |
| --- | --- |
| `Rhenium` | $31.424 + 6.266\,t + 1.261\,t^2 + 6542/(T + 150)$, fitted to [Ho1972] |
| `Beryllium` [IAEA2008] | $202.5 - 172.3\,t + 54.67\,t^2$ |
| `OFHC_RRR200` | Smooth curve through a table from 50 to 800 K, constant outside. From 400 K the values of [Ho1972] |
| `Graphite_0` | $169.245 - 124.89\,t + 32.82\,t^2$ |
| `Graphite_1` | $90.145 - 36.49\,t - 3.429\,t^2 + 4.568\,t^3$ |
| `Graphite_2` | $46.665 - 6.756\,t - 7.839\,t^2 + 3.335\,t^3$ |
| `Graphite_3` | $30.534 - 1.550\,t - 5.513\,t^2 + 2.033\,t^3$ |
| `Graphite_4` | $29.819 - 7.569\,t + 1.209\,t^2$ |
| `Alumina` | $5.85 + 15360\, e^{-0.002\,\vartheta}/(\vartheta + 516)$ |
| `B4C` [MATPRO] | $1/(0.0179 + 0.0498\,t)$, constant from 1700 K |
| `Concrete` [NRC2010] | $0.85\,(2 - 0.0011\,\vartheta)$ |
| `FOAMGLAS` | $0.03846 + 1.405 \cdot 10^{-4}\,\vartheta + 2.599 \cdot 10^{-7}\,\vartheta^2$, fitted to [Owens] |
| `FiberGlassGeneric` | $0.002866 + 0.1030\,t$ |
| `Helium` | $0.0333 + 0.4356\,t - 0.1286\,t^2 + 0.01924\,t^3$, fitted to [IAEA2008] |

The density of `Helium` is $48.13/T$, the ideal gas at 1 bar. The enthalpy is the integral of the heat capacity, zero at 25 °C. For `Beryllium` both contain the heat of its change of structure.

{{curves | Properties of the materials of this page, calculated with the library over the full range that each package accepts. The conductivities reach from insulation to cold metals, so read the values of the chosen material below the curves.}}

## Assumptions and limits

| Class | Accepts | Where the data hold |
| --- | --- | --- |
| `Tungsten` | 4 to 3100 K | Heat capacity within 1 % of [Chase1998] from 300 to 2500 K, 9 % low at 3000 K. Conductivity within 3 % of [IAEA2008] from 300 to 3000 K |
| `Molybdenum` | 13.23 to 2800 K | Heat capacity within 3 % of [Chase1998] from 300 to 1900 K, 8 % high at 2800 K. Conductivity within 3 % of [IAEA2008] from 300 to 2200 K |
| `Rhenium` | 273.15 to 3453 K | Conductivity within 1 % of [Ho1972] up to 2600 K |
| `Beryllium` | 250 to 1560 K | Heat capacity from 298 K |
| `OFHC_RRR200` | 0 to 750 K | Heat capacity within 1.3 % of [NISTcryo] and [Chase1998] from 30 K. Conductivity from 50 K; below, it is held at 1100 W/(m·K), whereas that of copper goes on rising |
| `Graphite_0` to `Graphite_4` | 0 to 1500 °C | Heat capacity within 3 % of [IAEA2008] from 500 to 1700 K, 8 % high at 25 °C |
| `Alumina` | 0 to 1500 °C | Within 4 % (heat capacity) and 14 % (conductivity) of [Auerkari1996] from 25 to 1000 °C |
| `YSZ` | 0.15 to 3000 K | Not known, nor is the share of yttria |
| `B4C` | 273.15 to 2700 K | Heat capacity from 298 K up to the melting point. Conductivity measured from 500 to 1100 K |
| `Concrete` | 0 to 1000 °C | 20 to 1000 °C |
| `FOAMGLAS` | 0 to 1500 °C | Conductivity 10 to 204 °C. The supplier allows the material up to 482 °C [Owens] |
| `FiberGlassGeneric` | 0 to 1500 °C | Heat capacity of organically bonded glass fiber of 80 kg/m³ [NCEL1983]. Not for the high end of the range |
| `Helium` | 0 to 1500 °C | 100 to 1100 °C [IAEA2008] |
| `Sodium` | 0 to 1500 °C | About 670 °C. At 200 °C the density is about 900 kg/m³ and the conductivity about 80 W/(m·K) |

- **Outside the accepted range** the divided solids and the walls made of them stop with a message. `Cylinder_FD` and the fuel rods made of it go on with a warning. A function that you call alone does not check the range. Between the end of the data and the end of the accepted range no class gives a message. Melting is not included.
- **Grade of beryllium.** The conductivity is that of hot-pressed beryllium after 1000 h at 1300 K, 156 W/(m·K) at 300 K. The source has 182 without this treatment, 200 for annealed beryllium of high purity and 97 for cold-pressed beryllium [IAEA2008].
- **Change of structure of beryllium at 1527 K.** It takes up 760 kJ/kg. This heat is spread over 33 K to both sides, in the enthalpy and in the heat capacity, which rises to 21 500 J/(kg·K) at 1527 K. At 1560 K, where beryllium melts, all of it is taken up.
- **Graphite.** Irradiation changes only the conductivity here. The temperature of the irradiation is not known.
- **Boron carbide.** The conductivity is that of dense, fresh material with 2400 kg/m³. Its source gives it a standard deviation of 50 %, because pores change it much [MATPRO]. Irradiation lowers it further.
- **Concrete** differs with its gravel, water content and age. Measured conductivities scatter by about 0.2 W/(m·K) [NRC2010]. The heat that evaporates its water, mostly between 100 and 200 °C, is not included.
- **Insulation in a transient.** The heat capacity of glass fiber products lies between 660 and 1256 J/(kg·K) [NCEL1983] [IAEA2008]. It changes how fast the insulation warms up, not the steady heat loss.
- **`Helium` in a gap** passes heat by conduction only: no radiation, no contact, no jump of temperature at the walls, no fission gas. Its conductivity depends little on pressure; the density belongs to 1 bar.

## Use

- Redeclare `Material` of the wall or solid: `redeclare package Material = TRANSFORM.Media.Solids.Copper.OFHC_RRR200`. The graphites are in `TRANSFORM.Media.Solids.Graphite`.
- **Mass:** a solid keeps the mass that it has with the density at 25 °C.
- **Start temperature:** the default of [divided solids](../../HeatAndMassTransfer/DiscretizedModels/Conduction_1D.html) is 25 °C. For a solid that starts hot set it, with `energyDynamics = FixedInitial` so that it holds.
- **Electric heating:** `OFHC_RRR200` is the only solid of the library with an electrical resistivity, from 50 to 500 K. `OhmicHeatGeneration` needs it.
- **Molar mass:** `Rhenium`, `Beryllium`, `B4C` and `YSZ` have their own, `YSZ` that of pure zirconia. The others keep the placeholder 0.1 kg/mol.
- **Other product:** [materials of your own](CustomSolids/Lambda_20_d_7990_cp_500.html) shows a package to copy.

## Example

A pipe of 114 mm outer diameter at 200 °C carries 50 mm of insulation, whose outside is held at 30 °C. Glass fiber and cellular glass are compared over 1 m of pipe.

{{code other-solids.mo}}

In the steady state the pipe loses 72.6 W with glass fiber and 99.5 W with cellular glass. By hand: $2\pi\,(1\,\mathrm{m})/\ln(107/57)$ times the integral of the conductivity from 30 to 200 °C gives 72.7 and 99.5 W.

## Implementation

The constant `Ts_event` of `Beryllium` holds the temperatures where the change of structure begins, its middle and where it ends. Volumes, divided solids and fuel rods make the solver stop there. Without it a long time step can pass over the range, and its heat is lost.

The conductivity of most classes is held at its value for 0 K below 0 K. No real solid gets there, but a solver that searches for a steady start can try such temperatures, and a conductivity of zero would give it a false solution.
