---
title: Solids with constant properties and materials of your own
class: TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500
kind: material
summary: Solids with a constant conductivity, density and heat capacity, given in the name of the package. They serve for tests, first estimates and comparisons with exact solutions. The page also shows how to write a material of your own.
limit: These are not data of real materials. The packages accept any temperature up to 1 000 000 K, so nothing warns you when a wall would long have melted.
scope:
  code: Two of 19 packages, materials of your own
not_applicable:
  calculation: The properties are constants and formulas. Nothing is divided in space or time.
  validation: The values stand for no real material.
checks:
- kind: code
  what: "Enthalpy above 25 °C, and density times conductivity, of `Lambda_2_8_d_2250_cp_749`, 500 to 1500 K"
  reference: Numbers in the name of the package, by hand
  test: TRANSFORMTest.Media.Solids.Nonmetals_Sources
  vars: ["unitTests.x[21]", "unitTests.x[22]"]
  page: solid-properties
- kind: code
  what: "Conductivity of `Lambda_fT_d_7763_cp_fT` above 800 °C"
  reference: "Constant for plain carbon steel [EN1993]"
  test: TRANSFORMTest.Media.Solids.Nonmetals_Sources
  vars: ["unitTests.x[23]"]
  note: Compared at 977 and 1227 °C, within 3.5 %. EN 1993 gives its constant for 800 to 1200 °C. Below 800 °C no source is known.
  page: solid-properties
- kind: code
  what: "`UO2` with a conductivity of its own: temperature difference over a heated plate, and the heat capacity, which is not replaced"
  reference: "Law of Fourier by hand, and the equation of the source [Popov2000]"
  test: TRANSFORMTest.Media.Solids.OwnFunctions_Materials
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: solid-properties
- kind: code
  what: "`Inconel625` with a conductivity and a density of its own"
  reference: "Straight lines, by hand"
  test: TRANSFORMTest.Media.Solids.OwnFunctions_Materials
  vars: ["unitTests.x[3]", "unitTests.x[4]"]
  page: solid-properties
- kind: code
  what: "Enthalpy of a material with a heat capacity table of four rows, 260 to 1360 K, also outside the table"
  reference: "Integral of the curve, outside Modelica"
  test: TRANSFORMTest.Media.Solids.SplineAlloys_Enthalpy
  vars: ["unitTests.x[4]"]
  page: solid-properties
not_covered: |
  - The other 17 packages have no check of their own values. Many tests of walls compare with exact solutions that use the numbers in the name.
references:
- {key: EN1993, text: "EN 1993-1-2:2005. *Eurocode 3: Design of steel structures, Part 1-2: General rules, Structural fire design.* Clause 3.4.1.3."}
- {key: Popov2000, text: "S. G. Popov, J. J. Carbajo, V. K. Ivanov, G. L. Yoder. *Thermophysical Properties of MOX and UO2 Fuels Including the Effects of Irradiation.* ORNL/TM-2000/351, Oak Ridge National Laboratory, 2000. Equation 4.2."}
---
## Choosing

The name gives the values: `Lambda_20_d_7990_cp_500` has a conductivity of 20 W/(m·K), a density of 7990 kg/m³ and a heat capacity of 500 J/(kg·K). An underscore between digits is the decimal point. All names begin with `Lambda_`. One old name does not fit: `Lambda_28_5_d_7990_cp_500` is deprecated and has the values of `Lambda_28_5_d_7000_cp_680`.

| Density, heat capacity | Conductivities on offer |
| --- | --- |
| `d_7990_cp_500` | `0_5`, `1`, `1_5`, `9`, `10`, `20`, `50`, `80`, `300` |
| `d_8000_cp_400`, `d_8000_cp_500`, `d_8000_cp_625` | `20` |
| `d_7000_cp_680` | `28_5` |
| `d_1200_cp_500` | `0_33` |
| `d_1100_cp_1900` | `0_35` |
| `d_2250_cp_749` | `2_8` |
| `d_2700_cp_1000` | `230` |
| `d_7763_cp_484` | `62` |

In `Lambda_fT_d_7763_cp_fT` conductivity and heat capacity change with temperature.

For another set of constants, or for data of a real material, write a package of your own as shown under [Use](#use). For real materials see [steels and nickel alloys](../SS316.html), [nuclear fuels](../UO2.html) and [other solids](../Tungsten.html).

## Equations

Conductivity $\lambda$, density $\rho$ and heat capacity $c_p$ are constant. The enthalpy is zero at 25 °C:

$$h(T) = c_p\, (T - 298.15\,\mathrm{K})$$

`Lambda_fT_d_7763_cp_fT` has, with $T$ in kelvin:

$$\lambda = 76.813 - 0.0469\,\min(T,\, 1073.15\,\mathrm{K}), \qquad c_p = 341.74 + 0.3986\,T, \qquad \rho = 7763$$

$$h = 341.74\,(T - 298.15) + 0.1993\,(T^2 - 298.15^2)$$

## Assumptions and limits

- **Range:** the constant packages accept 0 to 1 000 000 K. Outside, `Conduction_1D` to `Conduction_3D` and `SimpleWall` stop with a message.
- **`Lambda_fT_d_7763_cp_fT`:** its material and the source of its lines are not known. Its conductivity is near that of plain carbon steel: it falls up to 800 °C and stays at 26.5 W/(m·K) above, where the steel has 27.3 up to 1200 °C [EN1993].
- **Molar mass:** the packages keep the placeholder 0.1 kg/mol.
- **No emissivity and no electrical resistivity.**

## Use

- Redeclare `Material` of the wall or solid: `redeclare package Material = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500`. See [divided solids](../../../HeatAndMassTransfer/DiscretizedModels/Conduction_1D.html).
- **Thermal diffusivity** for an exact solution: $\lambda/(\rho c_p)$, for example 5.01·10⁻⁶ m²/s for `Lambda_20_d_7990_cp_500`.

### Your own formulas

Extend `TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy`, set `T_min` and `T_max` to the range of your data, which the divided solids and `SimpleWall` check, and give four functions of `state.T`, the temperature in kelvin: density, heat capacity, enthalpy and conductivity. The [example](#example) is a package to copy.

Keep 298.15 K inside the range, or set `T_reference` and `T_default` too: walls take their mass from the density at `T_reference`, and divided walls also their default start temperature. `SimpleWall` starts at 298.15 K unless you set `T_start`.

The enthalpy must be the integral of the heat capacity. The walls store heat with the enthalpy alone, some [older models](../../../HeatAndMassTransfer/DiscretizedModels/ModelicaMethod/Conduction_1D.html) with the heat capacity alone. If the two do not match, a wall warms up at the wrong speed, without a message.

### Your own tables

`PartialSimpleAlloy_SplineBased` draws a smooth curve through tables of temperature and value:

```
package MySteel
  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy_SplineBased(
    mediumName="MySteel", T_min=290, T_max=900,
    tableDensity=[290,7800; 900,7800],
    tableHeatCapacity=[290,457; 500,530; 700,610; 900,760],
    tableConductivity=[290,45; 500,42; 700,37; 900,30]);
end MySteel;
```

Give each table at least two rows, in rising order of temperature. The enthalpy is the integral of the curve of the heat capacity.

`PartialSimpleAlloy_TableBased` fits a polynomial instead, of degree 2 unless you change `npol`. It suits scattered data, and it can miss a table that bends: compare the result with your values. Each table needs more rows than the degree. For a density with two rows set `npolDensity=1`; with degree 2 the fit is wrong between them, without a message.

### Change one property

Extend the material and write the function anew, in full. Uranium dioxide with 70 % of its conductivity:

```
package LowConductivityFuel
  extends TRANSFORM.Media.Solids.UO2(mediumName="LowConductivityFuel");
  redeclare function thermalConductivity
    extends Modelica.Icons.Function;
    input ThermodynamicState state;
    output ThermalConductivity lambda;
  algorithm
    lambda := 0.7*TRANSFORM.Media.Solids.UO2.thermalConductivity_T(state.T);
    annotation (Inline=true, smoothOrder=2);
  end thermalConductivity;
end LowConductivityFuel;
```

With another heat capacity, give the enthalpy that belongs to it too.

## Example

An insulated plate, 10 mm thick and 0.01 m² in area, has a material of its own. It starts at 300 K and gets 100 W for 100 s.

{{code constant-solids.mo}}

At the end the plate is at 357.8 K everywhere. By hand: 10 000 J in 0.2 kg raise the enthalpy by 50 000 J/kg, and $800\,(T - 300) + 0.1\,(T^2 - 300^2) = 50\,000$ gives 357.75 K.
