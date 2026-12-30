---
title: Helium-xenon mixture and gases of CoolProp
class: TRANSFORM.Media.IdealGases.MixtureGases.HeXe
kind: material
summary: A mixture of helium and xenon of any composition as an ideal gas, and carbon dioxide, helium, hydrogen, parahydrogen and nitrogen as real fluids from the property program CoolProp. Fluid models take one of these packages as their `Medium`.
limit: The default composition of `HeXe` is 50 % of each gas by mass, which is 7.8 g/mol. Set `reference_X` for your mixture. The five media of CoolProp need the extra library ExternalMedia.
scope:
  code: Conductivity of helium-xenon against published tables, and its viscosity against a hand calculation
  validation: No measurement compared yet
not_applicable:
  calculation: The properties are formulas. Nothing is divided in space or time.
none:
  validation: The conductivity of the mixtures lies within 5 % of a published correlation of measurements from 300 to 1273 K, that of the pure gases within 7 % [Kestin1984]. This was compared outside Modelica. No measurement has been compared directly yet.
checks:
- kind: code
  what: "Conductivity of helium-xenon of 20.2, 39.9 and 83.8 g/mol, 400 to 1200 K"
  reference: "Published tables of the kinetic theory [Johnson2006]"
  test: TRANSFORMTest.Media.Fluids.HeliumXenon_Conductivity
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: fluid-properties
- kind: code
  what: "Conductivity of pure helium and pure xenon with the same package, 300 to 500 K"
  reference: "Transport equations of CoolProp"
  test: TRANSFORMTest.Media.Fluids.HeliumXenon_Conductivity
  vars: ["unitTests.x[4]", "unitTests.x[5]"]
  page: fluid-properties
- kind: code
  what: "Viscosity of helium-xenon of 39.9 g/mol, 400 to 1200 K"
  reference: "Kinetic theory of first order, by hand [Johnson2006]"
  test: TRANSFORMTest.Media.Fluids.HeliumXenon_Conductivity
  vars: ["unitTests.x[7]"]
  page: fluid-properties
not_covered: |
  - Measurements.
  - The five media of CoolProp. No test of this library runs them, because they need ExternalMedia.
  - Density and heat capacity of `HeXe`. They come from the Modelica Standard Library.
  - `HeXe` above 1200 K in a test, and at a pressure where the gas is not ideal.
references:
- {key: Johnson2006, text: "P. K. Johnson. *A Method for Calculating Viscosity and Thermal Conductivity of a Helium-Xenon Gas Mixture.* NASA/CR-2006-214394, 2006. Tables 4 to 6."}
- {key: Kestin1984, text: "J. Kestin et al. *Equilibrium and transport properties of the noble gases and their mixtures at low density.* Journal of Physical and Chemical Reference Data 13, 229-303, 1984. Tables 15 to 17."}
- {key: Mulero2012, text: "A. Mulero, I. Cachadiña, M. I. Parra. *Recommended Correlations for the Surface Tension of Common Fluids.* Journal of Physical and Chemical Reference Data 41, 043105, 2012."}
---
## Choosing

| Case | Class |
| --- | --- |
| Helium with xenon in a gas turbine cycle, any composition, no liquid | `HeXe` |
| The conductivity of such a mixture alone | `thermalConductivity_HeXe` in `IdealGases.Common.Functions` |
| Carbon dioxide from 0.5 to 400 bar, also liquid and above the critical point | [`CarbonDioxide_ph`](../../Fluids/CarbonDioxide/CarbonDioxide_ph.html) in `TRANSFORM.Media.Fluids.CarbonDioxide`, which needs no extra library |
| Helium with the behavior of a real gas, or liquid from 2.2 K, 0.1 to 400 bar | [`Helium_ph`](../../Fluids/Helium/Helium_ph.html) in `TRANSFORM.Media.Fluids.Helium` |
| Hydrogen as a gas at room temperature and above, 0.1 to 400 bar | [`Hydrogen_ph`](../../Fluids/Hydrogen/Hydrogen_ph.html) in `TRANSFORM.Media.Fluids.Hydrogen` |
| Hydrogen from a storage tank for the liquid, 0.1 to 400 bar | [`ParaHydrogen_ph`](../../Fluids/ParaHydrogen/ParaHydrogen_ph.html) in `TRANSFORM.Media.Fluids.ParaHydrogen` |
| Nitrogen, liquid or gas, 0.2 to 400 bar | [`Nitrogen_ph`](../../Fluids/Nitrogen/Nitrogen_ph.html) in `TRANSFORM.Media.Fluids.Nitrogen` |
| One of these five outside its range | `CarbonDioxide`, `Helium`, `Hydrogen`, `ParaHydrogen` or `Nitrogen` in `TRANSFORM.Media.ExternalMedia.CoolProp` |

- The packages whose names end in `_ph` need no extra library. The media of CoolProp do, see below.
- For helium, nitrogen, hydrogen or carbon dioxide as an ideal gas take the packages in `Modelica.Media.IdealGases.SingleGases` of the Modelica Standard Library. They need no extra library.

## Equations

**`HeXe`.** Density, enthalpy and heat capacity are those of an ideal gas from the Modelica Standard Library. With the molar mass $M$ of the mixture, $R$ = 8.314 J/(mol·K), and helium and xenon as gases of single atoms:

$$\rho = \frac{p M}{R T}, \qquad c_p = \frac{5}{2}\,\frac{R}{M}, \qquad \frac{1}{M} = \frac{X_{He}}{M_{He}} + \frac{1 - X_{He}}{M_{Xe}}$$

$X_{He}$ is the mass fraction of helium, the first number of `reference_X`. $M_{He}$ = 4.0026 and $M_{Xe}$ = 131.29 g/mol. Put $M$ in kg/mol into the first two equations. For a wanted molar mass $M$:

$$X_{He} = \frac{M_{He}}{M}\,\frac{M_{Xe} - M}{M_{Xe} - M_{He}}$$

The conductivity in W/(m·K) follows, with $M$ in g/mol and $\sigma$ in Å, from the kinetic theory of a mixture of two gases of single atoms, with a factor $f$ for the higher orders [Johnson2006]. $x_1$ and $x_2$ are the mole fractions of helium and xenon:

$$\lambda = f\, \frac{1 + Z}{X + Y}, \qquad X = \frac{x_1^2}{\lambda_1} + \frac{2 x_1 x_2}{\lambda_{12}} + \frac{x_2^2}{\lambda_2}, \qquad \lambda_i = 0.083224\, \frac{\sqrt{T/M_i}}{\sigma_i^2\, \Omega(T/\varepsilon_i)}$$

The index 12 is the pair of unlike atoms. $\sigma$ is the diameter for collisions, 2.576 Å for helium and 4.055 Å for xenon, and $\varepsilon$ the depth of the potential, 10.22 and 229 K. $\Omega$ is the collision integral. $Y$ and $Z$ are sums over the same quantities; the help page of `thermalConductivity_HeXe` names the source of each part. The viscosity is that of the mixture model of the Modelica Standard Library.

{{figure gas-mixture | Conductivity of helium-xenon at low pressure, from pure helium on the left to pure xenon on the right, with the equations of the package.}}

**The media of CoolProp** pass pressure and specific enthalpy to that program and take all other properties from it. Tables only help it to find the state faster; the values come from its equations. `Hydrogen` and `ParaHydrogen` calculate the surface tension themselves [Mulero2012].

## Assumptions and limits

| Quantity | Range | Outside |
| --- | --- | --- |
| Temperature of `HeXe` | 200 to 6000 K | The run stops with a message |
| Conductivity of `HeXe` | 300 to 1300 K, within 5 %, the pure gases within 7 % [Kestin1984] | Goes on without a message, about 10 % low at 3300 K |
| Viscosity of `HeXe` | 400 to 1200 K, 20 to 84 g/mol, within 5 % of the kinetic theory [Johnson2006] | Goes on without a message |
| Pressure of `HeXe` | Low enough for an ideal gas | No message |

- **Prandtl number.** That of helium-xenon of 40 g/mol is about 0.23, far below the 0.7 of air. Many heat transfer correlations are not made for it; look at their range.
- **`Helium` of CoolProp** has a jump of 2 % in the viscosity at 100 K, and next to the critical point a conductivity that is far off or has no value. `Helium_ph` has neither.
- **The message comes from the components.** A function of a package that you call alone gives a number outside these ranges, without a message.
- **`CarbonDioxide` near the critical point** has properties that change fast. Take short volumes there.

## Use

**`HeXe`**

- Set the composition where you declare the package, in mass fractions of helium and xenon: `HeXe(reference_X={0.0718,0.9282})` has 40 g/mol. The figure gives the numbers for other mixtures. The function `thermalConductivity_HeXe` alone takes the mole fraction of helium, 0.717 for this mixture.
- The composition is fixed. Do not give another one to a function such as `setState_pTX`: the density would follow it, but not the enthalpy. With `fixedX = false` it becomes a variable of the model, for a circuit where the two gases mix.

**The media of CoolProp**

1. Install the Modelica library [ExternalMedia](https://github.com/modelica-3rdparty/ExternalMedia), version 4.1.2 or later. It brings CoolProp with it as a compiled program for your operating system and compiler.
2. Load it before you translate the model. TRANSFORM itself loads without it. A model that uses one of the five media then stops with the message that the class `ExternalMedia` is not found.
3. Try `TRANSFORM.Media.ExternalMedia.Examples.CoolProp.CarbonDioxide` first. If it runs, the installation is complete.
4. The first run with a fluid takes some seconds longer. CoolProp then makes the tables of this fluid, about 27 MB, and keeps them in the folder `.CoolProp` of your user folder.
5. The state variables are pressure and enthalpy. Set the start pressure and the start temperature of every component; the state may lie on either side of the boiling line. For a mixture of liquid and vapor set `use_T_start = false` and the start enthalpy instead.

## Example

Helium-xenon of 40 g/mol at 20 bar and 900 K.

{{code gases.mo}}

The gas has a density of 10.69 kg/m³, a heat capacity of 519.8 J/(kg·K), a conductivity of 0.1379 W/(m·K), a viscosity of 6.01 · 10⁻⁵ Pa·s and a Prandtl number of 0.227. By hand, with $M$ = 39.99 g/mol: $\rho$ = 20 · 10⁵ Pa · 0.03999 kg/mol/(8.314 J/(mol·K) · 900 K) = 10.69 kg/m³ and $c_p$ = 2.5 · 8.314/0.03999 = 519.8 J/(kg·K).
