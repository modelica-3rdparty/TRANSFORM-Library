---
title: Nuclear fuels, cladding and zirconium hydride
class: TRANSFORM.Media.Solids.UO2
kind: material
summary: Density, heat capacity, conductivity and enthalpy of uranium dioxide, carbide and nitride, of metal fuels, of a zirconium alloy for cladding and of zirconium hydride. All are for material that has not been irradiated.
limit: Burnup is not included. It lowers the conductivity of the fuel, so the calculated fuel temperature is too low for irradiated fuel.
scope:
  code: Published equations for all seven materials
  validation: Metal fuels with measured heat capacity and conductivity
not_applicable:
  calculation: The properties are formulas. Nothing is divided in space or time.
checks:
- kind: code
  what: "Density, heat capacity and conductivity of `UO2`, 500 to 1500 K"
  reference: "Equations of the source, calculated outside Modelica [Popov2000]"
  test: TRANSFORMTest.Media.Solids.Nonmetals_Sources
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: solid-properties
- kind: code
  what: "Enthalpy of `UO2`, 500 to 1500 K"
  reference: "Equation of the source, calculated outside Modelica [Popov2000]"
  test: TRANSFORMTest.Media.Solids.Nonmetals_Sources
  vars: ["unitTests.x[4]"]
  page: solid-properties
- kind: code
  what: "Density, heat capacity and conductivity of `UC` and `UN`, 500 to 1500 K. The density of `UN` is the constant one, for 1000 K"
  reference: "Equations of the source, calculated outside Modelica [IAEA2008]"
  test: TRANSFORMTest.Media.Solids.Nonmetals_Sources
  vars: ["unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]", "unitTests.x[9]", "unitTests.x[10]"]
  page: solid-properties
- kind: code
  what: "Enthalpy of `UC` and `UN` above 25 °C, 400 to 1400 K"
  reference: "Integral of the heat capacity of the source, by hand [IAEA2008]"
  test: TRANSFORMTest.Media.Solids.Enthalpies_FromHeatCapacity
  vars: ["unitTests.x[2]", "unitTests.x[3]"]
  page: solid-properties
- kind: code
  what: "Density, heat capacity and conductivity of `ZrNb_E125`, 400 to 1000 K"
  reference: "Equations of the source, calculated outside Modelica [IAEA2008]"
  test: TRANSFORMTest.Media.Solids.Metals_Sources
  vars: ["unitTests.x[7]", "unitTests.x[14]", "unitTests.x[17]"]
  page: solid-properties
- kind: code
  what: "Enthalpy of `ZrNb_E125` above 25 °C, 400 to 1000 K"
  reference: "Integral of the heat capacity of the source, by hand [IAEA2008]"
  test: TRANSFORMTest.Media.Solids.Metals_Sources
  vars: ["unitTests.x[24]"]
  page: solid-properties
- kind: code
  what: "Density of `ZircHydride`"
  reference: "Value for ZrH1.85 at room temperature [IAEA2008]"
  test: TRANSFORMTest.Media.Solids.Nonmetals_Sources
  vars: ["unitTests.x[20]"]
  page: solid-properties
- kind: code
  what: "Heat capacity of `ZircHydride`, 300 to 900 K, and its enthalpy above 25 °C, 400 to 900 K"
  reference: "Equation of the source, and its integral outside Modelica [LANL2024]"
  test: TRANSFORMTest.Media.Solids.ZircHydride_Properties
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: solid-properties
- kind: code
  what: "Conductivity of `ZircHydride`, 300 to 900 K"
  reference: "Thermal diffusivity of the source times density and heat capacity [INL2024]"
  test: TRANSFORMTest.Media.Solids.ZircHydride_Properties
  vars: ["unitTests.x[3]"]
  page: solid-properties
- kind: code
  what: "Density, heat capacity, enthalpy and conductivity of `UZr`, 300 to 1300 K"
  reference: "Equations of the sources, calculated outside Modelica [INL2018] [Takahashi1989]"
  test: TRANSFORMTest.Media.Solids.MetalFuels_Properties
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]"]
  page: solid-properties
- kind: code
  what: "The same for `UPuZr`, also with 18.4 % plutonium and 11.5 % zirconium, and the density of `UZr` with 6 % zirconium"
  reference: "Equations of the sources, calculated outside Modelica [INL2018] [SAS4A]"
  test: TRANSFORMTest.Media.Solids.MetalFuels_Properties
  vars: ["unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]", "unitTests.x[12]", "unitTests.x[13]", "unitTests.x[14]", "unitTests.x[15]", "unitTests.x[16]"]
  page: solid-properties
- kind: code
  what: "Temperature of a fuel rod of `UZr` and of a divided solid of `UPuZr`, heated and cooled through the change of structure"
  reference: "Energy balance, solved outside Modelica"
  test: TRANSFORMTest.Media.Solids.MetalFuels_RodHeatedAndCooled
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: solid-properties
- kind: code
  what: "Temperature of a block of `UZr` and of `UPuZr`, heated from 25 °C through the change of structure"
  reference: "Energy balance, solved outside Modelica"
  test: TRANSFORMTest.Media.Solids.SolidBlocks_Heated
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: solid-properties
- kind: validation
  what: "Heat capacity of `UZr` with 6 % zirconium, 300 to 1000 K"
  reference: "Measured, smoothed values [Takahashi1989]"
  test: TRANSFORMTest.Media.Solids.MetalFuels_Properties
  vars: ["unitTests.x[9]"]
  note: "The heat capacity below 940 K comes from another measurement."
  page: solid-properties
- kind: validation
  what: "Conductivity of `UPuZr` with 18.4 % plutonium and 11.5 % zirconium and with 14.7 % and 9.7 %, 200 to 900 °C"
  reference: "Measured values [INL2018]"
  test: TRANSFORMTest.Media.Solids.MetalFuels_Properties
  vars: ["unitTests.x[10]", "unitTests.x[11]"]
  note: "The equation was fitted to measurements that include these."
  page: solid-properties
not_covered: |
  - Measurements of the oxide, carbide, nitride, cladding and hydride, and fuel that has been irradiated.
  - `UO2`, `UC` and `UN` above 1500 K.
  - A porosity other than the default one.
references:
- {key: Popov2000, text: "S. G. Popov, J. J. Carbajo, V. K. Ivanov, G. L. Yoder. *Thermophysical Properties of MOX and UO2 Fuels Including the Effects of Irradiation.* ORNL/TM-2000/351, Oak Ridge National Laboratory, 2000. Equations 4.1, 4.2 and 6.2."}
- {key: IAEA2008, text: "*Thermophysical Properties of Materials for Nuclear Engineering: A Tutorial and Collection of Data.* IAEA-THPH, International Atomic Energy Agency, 2008. Nitride: equations 2.70, 2.72 and 2.74. Carbide: 2.80 to 2.84 and Table 2.36. Zirconium alloy: 6.20 to 6.22. Hydride: Table 4.2."}
- {key: LANL2024, text: "T. Smith et al. *Structure and Thermophysical Properties of Delta and Epsilon Zry4Hx.* LA-UR-24-23049, Los Alamos National Laboratory, 2024. Figures 7 and 8."}
- {key: INL2024, text: "*MARVEL Reactor Fuel Performance Report.* INL/RPT-22-68555 Rev. 2, Idaho National Laboratory, 2024. Equation 9."}
- {key: INL2018, text: "D. E. Janney. *Metallic Fuels Handbook, Parts 1 and 2.* INL/EXT-15-36520 Rev. 3, Idaho National Laboratory, 2018. Equations 8, 18, 28, 39, 51 and 52, Tables 8, 26, 29 to 33."}
- {key: Takahashi1989, text: "Y. Takahashi et al. Heat capacities of uranium-zirconium alloys from 300 to 1100 K. *Journal of Nuclear Materials* 167, 1989, 147-151. Table 3."}
- {key: SAS4A, text: "*The SAS4A/SASSYS-1 Safety Analysis Code System, Version 5.5.* Chapter 10, Equation A10.2-1. Argonne National Laboratory."}
- {key: LANL2025, text: "*Advanced Moderator Material Handbook (FY25).* LA-UR-25-30471, Los Alamos National Laboratory, 2025."}
---
## Choosing

| Material | Class |
| --- | --- |
| Uranium dioxide, 5 % porosity | `UO2` |
| Uranium carbide | `UC` |
| Uranium mononitride | `UN` |
| Uranium-zirconium, a metal fuel, 10 % zirconium by mass unless you change it | `UZr` |
| Uranium-plutonium-zirconium, a metal fuel, 15 % plutonium and 10 % zirconium by mass unless you change them | `UPuZr` |
| Zirconium alloy with 2.5 % niobium (E125), for cladding and pressure tubes | `ZrNb_E125` |
| Zirconium hydride with 1.89 hydrogen atoms per zirconium atom, a moderator | `ZircHydride` |

The gas in the gap between fuel and cladding is `Helium` on the page of [other solids](Tungsten.html). A steel cladding is `HT9` on the page of [steels](SS316.html).

## Equations

$T$ is the temperature in kelvin, $t = T/1000$ and $P$ the porosity, the volume of the pores over that of the solid with its pores.

### Uranium dioxide

All from [Popov2000], with $\theta$ = 548.68 K, $E$ = 18531.7 K, $c_1$ = 302.27 J/(kg·K), $c_2$ = 0.008463 J/(kg·K²) and $c_3$ = 8.741·10⁷ J/kg:

$$c_p = c_1 \left(\frac{\theta}{T}\right)^2 \frac{e^{\theta/T}}{(e^{\theta/T}-1)^2} + 2 c_2 T + c_3 \frac{E}{T^2} e^{-E/T}$$

$$\lambda = \frac{1-P}{1+2P} \left( \frac{115.8}{7.5408 + 17.692\,t + 3.6142\,t^2} + \frac{7410.5}{t^{5/2}}\, e^{-16.35/t} \right)$$

$$\rho = \frac{(1-P)\, 10970}{f(T)^3}$$

$f$ is the thermal expansion in length:

$$f = 0.99734 + 0.009802\,t - 0.0002705\,t^2 + 0.0004391\,t^3 \quad \text{below 923 K}$$

$$f = 0.99672 + 0.01179\,t - 0.002429\,t^2 + 0.001219\,t^3 \quad \text{above 923 K}$$

### Other materials

| Class | $\rho$ in kg/m³ | $c_p$ in J/(kg·K) |
| --- | --- | --- |
| `UC` [IAEA2008] | $13500\,(1 - 0.0213\,t - 0.0204\,t^2)$ | $239.7 - 5.068\,t + 17.60\,t^2 - 3.488/t^2$ |
| `UN` [IAEA2008] | $14420 - 277.9\,t - 48.97\,t^2$; by default constant, 14 093 | $(51.14\, x^2 e^x/(e^x-1)^2 + 9.491\,t + 2.6415 \cdot 10^{11}\, e^{-18081/T}/T^2)/0.252$, $x = 365.7/T$ |
| `ZrNb_E125` [IAEA2008] | $6657 - 286.1\,t$ | $221 + 172\,t - 58.7\,t^2$ |
| `ZircHydride` | 5601 | $(-0.48 + 116.6\,t - 45.4\,t^2)/0.093129$ [LANL2024] |

| Class | $\lambda$ in W/(m·K) |
| --- | --- |
| `UC` [IAEA2008] | $(21.7 - 0.00304\,\vartheta + 3.61 \cdot 10^{-6}\,\vartheta^2)\,(1-P)/(1+P)$ below 700 °C, $(20.2 + 0.00148\,\vartheta)\,(1-P)/(1+P)$ above, joined smoothly. $\vartheta$ is the temperature in °C |
| `UN` [IAEA2008] | $1.864\, e^{-2.14 P}\, T^{0.361}$, at most 29.5 |
| `ZrNb_E125` [IAEA2008] | $14 + 11.5\,t$ |
| `ZircHydride` [INL2024] | $1000/(31.147 - 7.678\,t + 21.452\,t^2)$, from the thermal diffusivity times density and heat capacity |

### Metal fuels

$X$ is a fraction by mass, $M$ the molar mass of the alloy in kg/mol, $x$ the mole fraction of zirconium and $\vartheta$ the temperature in °C. The density is that of the metals side by side, reduced by the thermal expansion in length $\varepsilon$:

$$\rho = \frac{1}{(1+\varepsilon)^3} \left( \frac{X_\mathrm{U}}{19050} + \frac{X_\mathrm{Pu}}{19840} + \frac{X_\mathrm{Zr}}{6520} \right)^{-1}$$

| | `UZr` [INL2018] | `UPuZr` [INL2018] |
| --- | --- | --- |
| Change of structure | 940 to 1000 K, 20 kJ/kg | 600 to 650 °C, about 30 kJ/kg |
| $c_p$ below it | $(7.927 + 41.73\,t + 0.5697/t^2)/M$ | $4.184\,(6.36 + 0.00636\,\vartheta)/M$ |
| $c_p$ above it | $35.2/M$ [Takahashi1989] | $4.184\,(3.79 + 0.00624\,\vartheta)/M$ |
| $100\,\varepsilon$ | $-0.424 + 1.658\,t - 1.052\,t^2 + 1.115\,t^3$, a straight line above 900 K | $0.00175\,(\vartheta - 20)$ below; rises by 0.5 in the change, then by 0.00201 per K |

$$\lambda_\mathrm{UZr} = 16.309 + 27.13\,t - 46.27\,x + 22.985\,x^2$$

$$\lambda_\mathrm{UPuZr} = 17.5 \left( \frac{1 - 2.23 X_\mathrm{Zr}}{1 + 1.61 X_\mathrm{Zr}} - 2.62 X_\mathrm{Pu} \right) + 15.4 \left( \frac{1 + 0.061 X_\mathrm{Zr}}{1 + 1.61 X_\mathrm{Zr}} + 0.9 X_\mathrm{Pu} \right) t + 9.38\,(1 - 2.7 X_\mathrm{Pu})\, t^2$$

The first conductivity is from [INL2018], the second from [SAS4A].

The enthalpy is the integral of the heat capacity. It is zero at 25 °C, for `UO2` at 298 K. In the metal fuels both contain the heat of the change of structure.

{{curves | Properties of the materials of this page, calculated with the library over the full range that each package accepts.}}

## Assumptions and limits

| Class | Accepts | Range of the source |
| --- | --- | --- |
| `UO2` | 273.15 to 3120 K | 298 to 3120 K, the melting point. Uncertainty: conductivity 10 % up to 2000 K and 20 % above, heat capacity 2 % up to 1800 K and 13 % above [Popov2000] |
| `UC` | 273.15 to 3273 K | Conductivity 323 to 2573 K. Melts between 2473 and 2805 K [IAEA2008] |
| `UN` | 10 to 3170 K | Density and heat capacity 298 to 2523 K, conductivity 273 to 2300 K. At high temperature it decomposes unless nitrogen is present [IAEA2008] |
| `UZr` | 273.15 to 1500 K | Heat capacity 289 to 852 K for 9 % zirconium and about 1000 to 1100 K, expansion 293 to 900 K, conductivity up to 1173 K. Up to 20 % zirconium. With 10 % it begins to melt at about 1520 K [INL2018] |
| `UPuZr` | 273.15 to 1373.15 K | Heat capacity 25 to 1150 °C for 15 % plutonium and 10 % zirconium, conductivity 100 to 900 °C. 11 to 20 % plutonium and 6 to 15 % zirconium. With 15 and 10 % it begins to melt at about 1379 K [SAS4A] |
| `ZrNb_E125` | 1 to 1100 K | 300 to 1100 K |
| `ZircHydride` | 10 to 1200 K | Heat capacity 300 to 873 K, measured on hydrided Zircaloy-4. Conductivity up to 600 to 700 K; above, the hydride loses hydrogen during such measurements [LANL2025] |

- **Outside the accepted range** the [divided solids](../../HeatAndMassTransfer/DiscritizedModels/Conduction_1D.html) stop with a message. The finite-difference cylinder, and with it the [fuel rod of three regions](../../Nuclear/FuelModels/Regions_3_FD2DCyl.html), goes on with a warning. A function that you call alone does not check the range. Between the range of the source and the accepted range no class gives a message.
- **Hot cladding.** `ZrNb_E125` holds up to 1100 K (827 °C). At 1140 K the alloy changes its structure and takes up 40 kJ/kg [IAEA2008]; this heat is not included.
- **Conductivity of `UC`.** The source disagrees with itself: its equations, used here, give 21.7 W/(m·K) at 1000 °C, its Table 2.36 has 28.8. It reports that published data differ by up to a factor of two [IAEA2008].
- **Conductivity of `ZircHydride`.** Published values differ widely. At 300 K the package gives 32 W/(m·K), at 600 K 29. A handbook has 45 and 35 for ZrH1.9 [LANL2025]; hydrided Zircaloy-4 has 19 to 23 from 320 to 770 K [LANL2024]. Repeat an important run with other values.
- **Heat capacity of metal fuels.** Measured values differ. Those of `UZr` differ by up to 30 % between laboratories; the package is up to 12 % above [Takahashi1989] for 6 % zirconium and up to 16 % above for 17 %. For 20 % plutonium a later measurement is 18 % below `UPuZr` at 550 °C [INL2018].
- **Conductivity of `UPuZr`.** From 200 °C it is within 12 % of the measured values for 15 to 18 % plutonium and 6 to 12 % zirconium. At 100 °C, and with 14 % zirconium, the difference reaches 20 %. Far outside, for example with 25 % of both, it becomes negative at room temperature.
- **Metal fuel in a reactor** swells, takes up sodium in its pores and separates into zones. All of this changes the conductivity and is not included.
- **Melting, cracks, swelling and chemical changes** are not included.

## Use

- **Divided solid:** `redeclare package Material = TRANSFORM.Media.Solids.UO2`.
- **Fuel rod:** `Material_1` is the fuel, `Material_2` the gap and `Material_3` the cladding. Redeclare all three.
- **Porosity** is a fraction from 0 to below 1; nothing checks it. `package Fuel = TRANSFORM.Media.Solids.UO2(porosity=0.1)` gives a material with 10 % pores. At 1000 K the conductivity falls from 3.47 to 3.01 W/(m·K). In `UO2` the density follows. In `UC` and `UN` (default 0) `porosity` lowers only the conductivity, and the mass stays that of the solid without pores.
- **Mass:** a solid keeps the mass that it has with the density at 25 °C. Give its cold size. `UN` uses its density for 1000 K, 14 093 instead of 14 333 kg/m³; `UN(use_constantDensity=false)` uses the formula.
- **Other metal fuel:** `package U6Zr = TRANSFORM.Media.Solids.UZr(mediumName="U6Zr", X_Zr=0.06)` has 6 % zirconium. `UPuZr` has `X_Pu` and `X_Zr`. These are mass fractions: a negative value or a sum above 1 stops the run with a message.
- **Irradiated fuel:** extend `UO2` and give it a conductivity that holds for your burnup, as shown under [change one property](CustomSolids/Lambda_20_d_7990_cp_500.html#change-one-property).

## Example

A column of fuel pellets, 8.2 mm in diameter and 1 m long, gives 20 kW. Its surface is held at 700 K.

{{code nuclear-fuels-and-cladding.mo}}

In the steady state the center is at 1120.6 K. By hand it is 1119.3 K: for a uniformly heated rod, the integral of the conductivity from the surface to the center temperature equals the power per length over $4\pi$, here 1592 W/m. The rest is the error of 20 volumes.

## Implementation

The equations of `UO2` and the two conductivities of `UC` are joined smoothly where the sources change from one equation to the next: the density of `UO2` within 1 K around 923 K, the conductivity of `UC` within 10 K around 700 °C. The changes of structure of the metal fuels are spread over 30 K (`UZr`) and 25 K (`UPuZr`) to both sides of their middle.

In these narrow ranges the metal fuels take up much heat. A solver with a long time step could pass over such a range and lose this heat. The constant `Ts_event` of both therefore holds the temperatures where the range begins, its middle and where it ends, and volumes, divided solids and fuel rods stop the solver there. A temperature that swings through the range in many places makes the run slower.
