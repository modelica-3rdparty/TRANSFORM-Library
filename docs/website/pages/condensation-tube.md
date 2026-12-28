---
title: Condensation in a tube
class: TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.Condensation.alpha_Shah_Condensation
kind: correlation
summary: One function calculates the local heat transfer coefficient of pure vapor that condenses in a tube while it flows. The other changes smoothly from a warm wall to a condensing one and adds the heat of superheated vapor. The pipe models for two phases use both.
limit: For pure vapor that flows. At rest the coefficient is zero, although a real film still runs down by gravity.
scope:
  code: 10 to 155 bar, both flow directions, superheated vapor
  validation: Steam at 0.2 to 2.6 bar in a tube of 7.4 mm
not_applicable:
  calculation: The functions evaluate a formula. Nothing is divided in space or time.
checks:
- kind: code
  what: "Coefficient of water at 10 bar with reversed flow and at 155 bar, quality −0.1 to 1.1"
  reference: Shah's correlation [Shah2022], by hand
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Condensation_Tube
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: wall-heat-transfer-models
- kind: code
  what: "Change to condensation with given coefficients: saturated and superheated vapor next to a wall that cools through saturation, and near the critical pressure"
  reference: The equations below, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Condensation_Tube
  vars: ["unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]"]
  page: wall-heat-transfer-models
- kind: validation
  what: "Heat flux where steam condenses in a vertical tube of 7.4 mm, five of ten runs at 128 to 378 kg/(m²·s), at the start and at 25, 50 and 75 % of the measured length"
  reference: Measured heat fluxes [Goodykoontz1967]
  test: TRANSFORMTest.Experiments.CondensingTube_Steam
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[6]"]
  note: The measured pressure and wall temperature are given. Calculated with the pipe models of 4 and 5 regions, which use both functions.
  page: experiments/condensing-tube
not_covered: |
  - Measurements above 2.6 bar, in tubes wider than 7.4 mm and with superheated vapor.
  - Fluids other than water.
  - Vapor that flows slowly or stands still.
references:
- {key: Shah1979, text: "M. M. Shah. *A general correlation for heat transfer during film condensation inside pipes.* International Journal of Heat and Mass Transfer 22, 547-556, 1979."}
- {key: Shah2022, text: "M. M. Shah. Inventions 7(4), 114, 2022, equation 1. [doi:10.3390/inventions7040114](https://doi.org/10.3390/inventions7040114)"}
- {key: Goodykoontz1967, text: "J. H. Goodykoontz, R. G. Dorsch. *Local heat-transfer coefficients and static pressures for condensation of high-velocity steam within a tube.* NASA TN D-3953, 1967. Table I. [ntrs.nasa.gov](https://ntrs.nasa.gov/citations/19670015131)"}
---
## Choosing

| Case | Class |
| --- | --- |
| The coefficient of the film alone | `alpha_Shah_Condensation` |
| Your own model, with walls that can be warmer or colder than saturation | `alpha_CondensingWall`, with the coefficient of the film as an input |

In a pipe you need neither: the [models for a boiling or condensing fluid](../../../../../../Fluid/ClosureRelations/HeatTransfer/Models/DistributedPipe_1D_MultiTransferSurface/Alphas_TwoPhase_4Region.html) call both.

## Equations

`alpha_Shah_Condensation` multiplies the coefficient of the whole flow as liquid by a factor for the quality $x$ and the reduced pressure $p_r$, the pressure over the critical pressure [Shah1979] [Shah2022]:

$$\alpha_c = 0.023 \left(\frac{G\, D}{\mu_l}\right)^{0.8} Pr_l^{0.4}\, \frac{\lambda_l}{D} \left[(1 - x)^{0.8} + \frac{3.8\, x^{0.76} (1 - x)^{0.04}}{p_r^{0.38}}\right]$$

$G$ is the mass flux, $D$ the inner diameter, $\mu_l$, $\lambda_l$ and $Pr_l$ are the viscosity, the conductivity and the Prandtl number of saturated liquid. The coefficient belongs to the difference between the saturation temperature $T_{sat}$ and the wall temperature $T_w$.

`alpha_CondensingWall` gives a coefficient for the difference between the fluid temperature $T$ and $T_w$. At a wall colder than saturation the film passes the heat of condensation, and superheated vapor adds its own part with the vapor coefficient $\alpha_v$:

$$\alpha = \frac{\alpha_c\,(T_{sat} - T_w) + \alpha_v\,(T - T_{sat})}{T - T_w}$$

While the wall falls from 0 to 2 K below saturation, the result changes from the coefficient of the warm wall to this one along a [smooth curve](../../../../../../Fluid/ClosureRelations/HeatTransfer/Models/DistributedPipe_1D_MultiTransferSurface/Nus_SinglePhase_2Region.html#equations).

## Assumptions and limits

| Quantity | Range of the data | Outside |
| --- | --- | --- |
| Reduced pressure | 0.002 to 0.44, for water up to about 97 bar | Used without a warning. In `alpha_CondensingWall` condensation fades out from 0.96 to 1 |
| Diameter | 7 to 40 mm | Used without a warning |
| Vapor velocity | 3 to 300 m/s | Used without a warning. The coefficient goes to 0 with the flow |
| Quality | 0 to 1 | Held at 0.0001 and at 0.99, because the formula has infinite slopes at 0 and 1 |

- **Pure vapor.** Another gas such as air collects at the film and lowers the heat transfer. The functions do not know about it.
- **Below a quality of about 0.1** a single value can be off by a factor of 2 or more: the calculated heat flux at the end of 58 measured runs is 0.19 to 1.52 times the measured one.
- **Slow flow:** at low velocity gravity moves the film, not the vapor, and the coefficient is too low. For a plate there is [Nusselt's theory](alpha_NusseltTheory_Condensation.html).
- **At the start of a tube that is cooled hard** the heat flux is too low: with more than 1.4 MW/m² measured it is 0.73 times that on average. Over all 363 places of the 58 runs it is 16 % off on average, and the total steam condensed is 0.87 to 1.07 times the measured amount.

## Use

- **Properties:** take them for saturated liquid at the pressure of the fluid.
- **Heat flow with `alpha_Shah_Condensation`:** multiply by the area and by $T_{sat} - T_w$, also in superheated vapor.
- **Heat flow with `alpha_CondensingWall`:** multiply by the area and by $T - T_w$.
- **Liquid below saturation:** `alpha_CondensingWall` returns `alpha_condensation` unchanged there. Give it the coefficient of the liquid.

## Example

Wet steam at 10 bar with a quality of 0.5 flows at 150 kg/(m²·s) through a tube of 20 mm, whose wall is at 170 °C.

{{code condensation-tube.mo}}

The coefficient is 16 225 W/(m²·K) and the heat flux 160.4 kW/m². For steam 50 K above saturation with given coefficients of 20 000 for the film and 300 for the vapor the result is 3552 W/(m²·K), because it belongs to the larger difference of 59.9 K.
