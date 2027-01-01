---
title: Resistances for diffusion and mass transfer
class: TRANSFORM.HeatAndMassTransfer.Resistances.Mass.Plane
kind: component
summary: These models give the flow of trace substances through a wall, a tube, a ball or a boundary layer, in mol/s, from the concentrations at both sides. `SolubilityInterface` adds the jump of the concentration at the surface between two materials, `SolubilityInterface_finiteRate` also the speed of the uptake there.
limit: The resistances compare the two concentrations directly. Between a fluid and a solid the concentration jumps, and the flow is wrong without a message. Place a `SolubilityInterface` there.
scope:
  code: Layers, given coefficients, two substances
  calculation: Slab of 20 volumes and plane resistances
  validation: Deuterium through palladium
checks:
- kind: code
  what: "Molar flow of one of two substances through a layer into one of three pipes, `Plane`"
  reference: Diffusion through the layer, by hand
  test: TRANSFORMTest.Fluid.ClosureRelations.WallMass_GivenCoefficients
  vars: ["unitTests.x[6]"]
  page: wall-mass-transfer
- kind: code
  what: "Molar flows of two substances in opposite directions, `Convection`"
  reference: Coefficient times area times difference of concentrations, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.Resistances.Convection_GivenCoefficients
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: given-coefficients
- kind: code
  what: "Molar flow with given coefficients: second substance in the second of two segments, and a tube with the default area, `ConvectionMedia`"
  reference: Coefficient times area times difference of concentrations, by hand
  tests: [TRANSFORMTest.HeatAndMassTransfer.Resistances.Convection_GivenCoefficients, TRANSFORMTest.HeatAndMassTransfer.Resistances.ConvectionMedia_Defaults]
  vars: ["unitTests.x[4]"]
  page: given-coefficients
- kind: code
  what: "Concentration of one substance in front of the first and of another in front of the third of three paths, five parallel resistances each, `Specified_Resistance`"
  reference: Resistance of each path, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.BoundaryConditions.ParallelCounter_HeatAndMass
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: parallel-components
- kind: code
  what: "Flows of two substances and a concentration with a resistance of 0 for one of them in each of two `Specified_Resistance` in a row"
  reference: Resistances in a row, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.Resistances.Resistances_NoResistance
  vars: ["unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  page: resistances
- kind: code
  what: "Concentration in a volume that a substance leaves while its coefficient falls to 0, `Convection` and `Plane`"
  reference: Exponential solutions, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.Resistances.Resistances_NoTransfer
  vars: ["unitTests.x[5]", "unitTests.x[6]"]
  page: resistances
- kind: calculation
  what: "Mean concentration of two substances in a slab of 20 volumes joined by `Plane`, from 100 s on"
  reference: Exact solution (series)
  test: TRANSFORMTest.HeatAndMassTransfer.Resistances.MassPlane_Slab
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: lumped-solids
- kind: code
  what: "Logarithm of the flow of a gas through a metal layer with a different speed at each face, 10 to 10⁷ Pa, `SolubilityInterface_finiteRate`"
  reference: Three flows in a row, solved for the pressure
  test: TRANSFORMTest.HeatAndMassTransfer.Resistances.SolubilityInterface_Speed
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  unit: " "
  page: resistances
- kind: code
  what: "Concentration in a thin layer that fills from a gas and in one that empties into a vacuum, `SolubilityInterface_finiteRate`"
  reference: Exact solution of the balance
  test: TRANSFORMTest.HeatAndMassTransfer.Resistances.SolubilityInterface_Speed
  vars: ["unitTests.x[3]", "unitTests.x[4]"]
  page: resistances
- kind: validation
  what: "Flow of deuterium for each m² of palladium foil, 50 µm at 825 K and 25 µm at 825 and 865 K, 0.00024 to 0.12 Pa, 24 points, `SolubilityInterface` at both faces"
  reference: Measured flow [Kizu2001]
  test: TRANSFORMTest.Experiments.PalladiumMembrane_Deuterium
  vars: ["thick_825.J_fitted", "thin_825.J_fitted", "thin_865.J_fitted"]
  note: "The law for the uptake was fitted to this experiment by others, so this is no prediction. Up to 3.4 Pa the flow is up to 2.1 times too high. With textbook data for clean palladium the flow is 2.7 to 90 times too high, over all pressures up to 3.4 Pa."
  page: experiments/deuterium-palladium
- kind: validation
  what: "Flow of deuterium for each m² of the same foils at 0.01 to 3.4 Pa, 24 points, `SolubilityInterface_finiteRate` at both faces and textbook data for clean palladium"
  reference: Measured flow [Kizu2001]
  test: TRANSFORMTest.Experiments.PalladiumMembrane_Deuterium
  vars: ["thick_825.J_surface", "thin_825.J_surface", "thin_865.J_surface"]
  note: "The speed at the surface was set for each foil from its points below 0.01 Pa, which are not counted here. The two foils at 825 K need speeds that differ by a factor of 2.3."
  page: experiments/deuterium-palladium
not_covered: |
  - `Cylinder` and `Sphere`.
  - Uptake at a surface at high pressure, or at a metal that is not clean.
references:
- {key: Kizu2001, text: "K. Kizu, A. Pisarev, T. Tanabe. *Co-permeation of deuterium and hydrogen through Pd.* Journal of Nuclear Materials 289 (2001) 291-302."}
- {key: TMAP8, text: "Idaho National Laboratory. *TMAP8 Theory Manual*, section Dissociation and recombination reaction kinetics. [Online](https://mooseframework.inl.gov/TMAP8/theory_manual.html)."}
- {key: Tanabe1984, text: "T. Tanabe, Y. Yamanishi, K. Sawada, S. Imoto. *Hydrogen Transport in Stainless Steels.* Journal of Nuclear Materials 122 & 123, 1568-1572, 1984."}
---
## Choosing

| Case | Class |
| --- | --- |
| Diffusion through a flat wall or layer | `Plane` |
| Tube wall, along the radius | `Cylinder` |
| Shell of a ball, along the radius | `Sphere` |
| Surface and fluid, you know the mass transfer coefficient | `Convection` |
| Surface and fluid, coefficient from a Sherwood number | `ConvectionMedia` |
| You know the resistance in s/m³ | `Specified_Resistance` |
| Surface between two materials with different solubility | `SolubilityInterface` |
| The same, but the surface is slow: thin metal at low pressure | `SolubilityInterface_finiteRate` |

A wall that holds substances back for some time is a [solid divided into volumes](../../DiscretizedModels/HMTransfer_1D.html).

## Equations

For each substance, $J$ is the flow from `port_a` to `port_b` in mol/s, $C$ the concentration in mol/m³ and $R$ the resistance in s/m³:

$$J\, R = C_a - C_b$$

| Class | Resistance |
| --- | --- |
| `Plane`, thickness $L$, area $A$ | $R = \dfrac{L}{D A}$ |
| `Cylinder`, length $L$, radii $r_i$ and $r_o$ | $R = \dfrac{\ln(r_o/r_i)}{2 \pi D L}$; solid: $\dfrac{1}{4 \pi D L}$ |
| `Sphere` | $R = \dfrac{1}{4 \pi D}\left(\dfrac{1}{r_i} - \dfrac{1}{r_o}\right)$; solid: $\dfrac{1}{8 \pi D r_o}$ |
| `Convection`, `ConvectionMedia` | $R = \dfrac{1}{\alpha_M A}$ |

$D$ is the diffusion coefficient (`D_ab`) in m²/s and $\alpha_M$ the mass transfer coefficient (`alphaM`) in m/s. The solid shapes have $r_i = 0$.

`SolubilityInterface` lets the substance pass without resistance and sets

$$\frac{C_a}{K_a} = \left(\frac{C_b}{K_b}\right)^{n_b}$$

with the solubility coefficients `Ka` and `Kb` and the exponent `nb`.

`SolubilityInterface_finiteRate` does not assume this equilibrium. The flow grows with the distance from it:

$$J = A\, k_s \left(\frac{C_a}{K_a} - \left(\frac{C_b}{K_b}\right)^{n_b}\right)$$

For hydrogen and a metal this is the law of dissociation and recombination [TMAP8]. $k_s$ (`ks`) and the solubility $K_b$ set both directions.

## Assumptions and limits

- **Trace amounts.** The substances do not act on each other, on the flow or on the heat.
- **No storage.** The flow is the same at both ports at every moment.
- **Solid cylinder and sphere** ($r_i = 0$) join the center to the surface for a substance that is made evenly inside. Do not use them for a substance that passes through.
- **Equilibrium at the interface.** `SolubilityInterface` has no speed of uptake. On thin metal at low pressure the surface can be slower than the wall, and the calculated flow is then far too high. Use `SolubilityInterface_finiteRate` there.
- **Molecules of two kinds of atoms,** such as HD, do not form in `SolubilityInterface_finiteRate`: each substance enters and leaves by itself.
- **Limits of the sizes.** An area or a coefficient of 0 passes nothing, except in `ConvectionMedia` with the default `Ideal`. An outer radius below the inner one stops the run with a message.
- **A resistance of 0** joins both ports at one concentration. Something else must set the flow, such as another resistance in the row: the model does not start with a resistance of 0 alone between two fixed concentrations, or between two volumes that both start at a given one.

## Use

### Solubility

| Side | Law | Coefficient | `nb` |
| --- | --- | --- | --- |
| Gas | Ideal gas, $C = p/(R_g T)$ | $1/(R_g T)$ in mol/(m³ Pa) | 1 |
| Liquid | Henry, $C = k_H\, p$ | $k_H$ in mol/(m³ Pa) | 1 |
| Metal and hydrogen | Sieverts, $C = k_S \sqrt{p}$ | $k_S$ in mol/(m³ Pa^0.5) | 2 |

- **The metal goes to `port_b`**, with `Kb` as its coefficient and `nb = 2`. Gas or liquid goes to `port_a`. Both sides of the equation are then the pressure of the substance in Pa.
- `Ka` and `Kb` are 1 by default. Coefficients from `TRANSFORM.Media.ClosureModels` have the units of the table.
- **Count the same thing on both sides.** The flow is equal at both ports. If the gas is counted in molecules of H₂, the concentration in the metal has to be in mol of H₂ too.

{{figure solubility-jump | Hydrogen before, in and behind a wall of stainless steel 316, with the data of the example. At a pressure 100 times lower the flow falls only by a factor of 10.}}

### Slow surface or slow wall

With a wall of thickness $L$ and diffusion coefficient $D$ behind the surface and the pressure $p$ before it, calculate

$$W = \frac{k_s\, L \sqrt{p}}{D\, K_b}$$

- **$W$ above about 100:** the wall sets the flow, which grows with $\sqrt p$. `SolubilityInterface` is enough. With a vacuum behind the wall and the same surface there, the flow is 90 % of that in equilibrium at $W$ = 100, and 70 % at $W$ = 10.
- **$W$ far below 1:** the surface sets the flow, which grows with $p$.

Take `ks` from a measurement on a similar surface. It depends on oxide and dirt as much as on the metal: two palladium foils at the same temperature needed values that differ by a factor of 2.3.

Published coefficients often belong to $J = K_d\,p - K_r\,C^2$, with $J$ in molecules of two atoms and $C$ in atoms. They become:

| Your ports count | `ks` | `Ka` of a gas | `Kb` |
| --- | --- | --- | --- |
| atoms | $2 K_d$ or $2 K_r K_b^2$ | $2/(R_g T)$ | $\sqrt{K_d/K_r}$ |
| molecules | $K_d$ or $4 K_r K_b^2$ | $1/(R_g T)$ | $\tfrac12\sqrt{K_d/K_r}$ |

A surface cannot take up gas faster than the molecules hit it, so $K_d$ is at most $1/\sqrt{2 \pi M R_g T}$, about 0.12 mol/(m² s Pa) for hydrogen at 700 K. Do not enter a much larger `ks` to switch the limit off: the flow is then a small difference between large numbers and can be wrong without a message.

### Values to set

- `nC` is the number of substances. `D_ab`, `alphaM` and `R_val` have one value for each, in the same order as in the connected components.
- `ConvectionMedia` needs the temperature of the wall, the state, the flow and the size, as in [convection of heat](../Heat/Convection.html), because the mole ports do not carry them. The default temperature of the fluid is that of its medium package, not of any port. The default model for the coefficient, `Ideal`, has no resistance. The others need the diffusion coefficient `Ds_ab` in the redeclaration.
- A mass transfer coefficient of the literature often belongs to a certain driving force. Here it is the concentration in mol/m³.

## Example

Hydrogen at 1 bar and 600 °C stands before 1 m² of stainless steel 316, 2 mm thick. Solubility and diffusion coefficient are from [Tanabe1984], row 2 of `SievertsLawCoefficient` and row 3 of `MassDiffusionCoefficient` in `TRANSFORM.Media.ClosureModels`, model `ArrheniusEquation`. Copy the model into a new file and run it.

{{code mass-resistances.mo}}

8.69·10⁻⁶ mol/s pass through the wall. By hand: $k_S$ = 0.06294 mol/(m³ Pa^0.5) and $D$ = 8.734·10⁻¹⁰ m²/s, so the steel holds 0.06294 · √100 000 = 19.90 mol/m³ at its surface, and $D\,A\,C/L$ = 8.69·10⁻⁶ mol/s. The gas has 13.77 mol/m³; without the two interfaces the flow would be 31 % too small.

## Implementation

- **Near zero concentration** both interfaces replace the power by a cubic while $C_b/K_b$ is between −10⁻¹⁰ and 10⁻¹⁰, so that the slope stays finite. A negative concentration gives a negative result and does not stop the run. `nb` can be at most 3.
