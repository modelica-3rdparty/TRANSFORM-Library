---
title: Boiling heat transfer in a tube (Chen)
class: TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.NucleateBoiling.alpha_Chen_TubeFlow
kind: correlation
summary: This function calculates the heat transfer coefficient between a tube wall and a saturated liquid that boils while it flows. It adds a part for convection and a part for the bubbles at the wall.
limit: The function does not know the critical heat flux. Above it, and after the wall has dried out, the result stays far too high.
scope:
  code: Function and both correction factors, quality 0 to 0.86, one set of properties near 70 bar
  validation: No measurement compared yet beyond those behind the formula
not_applicable:
  calculation: The function evaluates a formula. Nothing is divided in space or time.
none:
  validation: The correlation was fitted to measurements with nonmetallic fluids [Chen1966]. How well it meets them is not shown here, and no other measurement has been compared yet.
checks:
- kind: code
  what: "Factor for convection, quality 0 to 0.86, 1000 kg/(m²·s), given properties near those of water at 70 bar"
  reference: The formulas, calculated outside Modelica [Chen1962] [Ganesan2021]
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Chen_Boiling
  vars: ["unitTests.x[1]"]
  page: heat-transfer-correlations
- kind: code
  what: "Factor for the bubbles, the same conditions"
  reference: The formulas, calculated outside Modelica [Chen1962] [Ganesan2021]
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Chen_Boiling
  vars: ["unitTests.x[2]"]
  page: heat-transfer-correlations
- kind: code
  what: "Heat transfer coefficient, the same conditions, given differences of 10 K and 1 MPa"
  reference: The formulas, calculated outside Modelica [Chen1962] [Ganesan2021]
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Chen_Boiling
  vars: ["unitTests.x[3]"]
  page: heat-transfer-correlations
- kind: code
  what: "The same with reversed flow and a wall 5 K below saturation, so without bubbles"
  reference: The formulas, calculated outside Modelica [Chen1962] [Ganesan2021]
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Chen_Boiling
  vars: ["unitTests.x[6]"]
  page: heat-transfer-correlations
- kind: code
  what: "Coefficient in the model `Alphas_TwoPhase_5Region` with water at 70 bar, quality 0.19 to 0.86, wall 10 K above saturation"
  reference: The formulas with water properties of another code
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Chen_Boiling
  vars: ["unitTests.x[5]"]
  page: heat-transfer-correlations
not_covered: |
  - Measured wall temperatures or coefficients.
  - The function with fluids other than water, or with properties of water far from 70 bar.
  - The behavior close to dry steam, above a quality of 0.86.
references:
- {key: Chen1966, text: "J. C. Chen. *Correlation for Boiling Heat Transfer to Saturated Fluids in Convective Flow.* Industrial & Engineering Chemistry Process Design and Development 5(3), 322-329, 1966. [doi:10.1021/i260019a023](https://doi.org/10.1021/i260019a023)"}
- {key: Chen1962, text: "J. C. Chen. *A Correlation for Boiling Heat Transfer to Saturated Fluids in Convective Flow.* Brookhaven National Laboratory, BNL-6672, 1962. [doi:10.2172/4636495](https://doi.org/10.2172/4636495)"}
- {key: Ganesan2021, text: "V. Ganesan, R. Patel, J. Hartwig, I. Mudawar. International Journal of Heat and Mass Transfer 179, 121656, 2021. Formulas for the curves F and S."}
---
## Equations

$$\alpha = \alpha_{conv}\, F + \alpha_{bub}\, S$$

$$\alpha_{conv} = 0.023\, Re_l^{0.8}\, Pr_l^{0.4}\, \frac{\lambda_l}{D}, \qquad Re_l = \frac{|G|\, (1-x)\, D}{\mu_l}$$

$$\alpha_{bub} = 0.00122\, \frac{\lambda_l^{0.79}\, c_l^{0.45}\, \rho_l^{0.49}}{\sigma^{0.5}\, \mu_l^{0.29}\, h_{lv}^{0.24}\, \rho_v^{0.24}}\, \Delta T^{0.24}\, \Delta p^{0.75}$$

$G$ is the mass flux, $x$ the steam quality, $D$ the diameter, $\lambda$ the conductivity, $c$ the heat capacity, $\rho$ the density, $\mu$ the viscosity, $\sigma$ the surface tension and $h_{lv}$ the latent heat. The index l stands for liquid, v for vapor, both at saturation. All values are in SI units. $\Delta T$ is the wall temperature minus the saturation temperature. $\Delta p$ is the saturation pressure at the wall temperature minus the pressure of the fluid.

The vapor makes the liquid flow faster, which raises the convection by the factor $F$. The faster flow hinders the bubbles, which lowers the second part by the factor $S$:

$$F = \begin{cases} 1 & 1/X \le 0.1 \\ 2.35\, (1/X + 0.213)^{0.736} & 1/X > 0.1 \end{cases}, \qquad S = \frac{1}{1 + 2.53 \cdot 10^{-6}\, (Re_l\, F^{1.25})^{1.17}}$$

$$\frac{1}{X} = \left(\frac{x}{1-x}\right)^{0.9} \left(\frac{\rho_l}{\rho_v}\right)^{0.5} \left(\frac{\mu_v}{\mu_l}\right)^{0.1}$$

Chen gives $F$ and $S$ as curves [Chen1966]. The formulas are fits to these curves, as listed by [Ganesan2021].

## Assumptions and limits

| Quantity | Range | Outside |
| --- | --- | --- |
| Quality $x$ | About 0.01 to 0.7 [Chen1962] | The formula goes on, without a warning. Below 0 or above 1 it has no value |
| Heat flux | Below the critical one | The formula goes on, without a warning |
| Fluid | Not for liquid metals | The formula goes on, without a warning |
| Flow | Stable vertical flow with enough liquid at the wall, no slug flow [Chen1966] | The formula goes on, without a warning |

- **Subcooled liquid:** the function is for a fluid at saturation. For subcooled liquid it has no input.
- **Close to dry steam** the convection vanishes and the bubble part grows to its full value, although hardly any liquid is left.
- **A wall colder than saturation** gets the convection part alone, because negative $\Delta T$ and $\Delta p$ count as 0. That is no correlation for condensation; there is [one for tubes](../Condensation/alpha_Shah_Condensation.html).
- **No flow:** the result is the bubble part with $S = 1$.

## Use

{{figure chen-parts | Boiling coefficient of water in a tube of 12 mm, as the sum of convection (lower area) and bubbles (upper area). It also draws values above the critical heat flux, where the correlation does not hold.}}

- **Give $\Delta p$ from the vapor pressure curve,** for example `Medium.saturationPressure(T_wall) - p`. It must belong to the same wall temperature as $\Delta T$. The function does not check it.
- **All properties at saturation,** also those of the vapor. `TRANSFORM.Media.BaseProperties2Phase` calculates them from a state.
- **When the heat flux is given,** the wall temperature follows from an equation that the tool solves, as in the example. Give a start value above saturation.
- **Compare the heat flux with the critical one,** for example from the [look-up table](../../../Models/Utilities/Groeneveld2006LUT.html).
- **In a pipe,** choose one of the [heat transfer models for boiling](../../../../../../Fluid/ClosureRelations/HeatTransfer/Models/DistributedPipe_1D_MultiTransferSurface/Alphas_TwoPhase_4Region.html). They use this function between liquid and dryout.
- **More results:** the function also returns $1/X$, $F$, $S$ and the Reynolds number $Re_l F^{1.25}$, in this order.

## Example

Water boils at 70 bar in a tube of 12 mm with 1000 kg/(m²·s) and a quality of 0.3. The wall is heated with 500 kW/m².

{{code nucleate-boiling.mo}}

The wall is 11.06 K above saturation and the coefficient is 45 210 W/(m²·K). Of this, 37 800 come from convection and 7400 from bubbles.

## Implementation

- The change between the two branches of $F$ is a smooth step around $1/X = 0.1$, about 0.04 wide.
- In $1/X$ the quality is held near 0.98, so that dry steam gives a finite $F$. The change begins at a quality of about 0.92.
