---
title: Heat transfer after dryout
class: TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.PostCHF.alpha_Groeneveld
kind: correlation
summary: These functions calculate the heat transfer coefficient of a wall that has dried out, cooled by steam that carries water drops. One accounts for steam that is hotter than the drops, the other takes both as equally hot.
limit: The functions do not know whether the wall is dry. Before dryout the real coefficient is many times higher.
scope:
  code: Both functions, 5 to 190 bar, alone and in pipe models
  validation: Rod bundle, 44 to 134 bar
adverse:
  validation: Single levels are far off, and rods come out too hot
not_applicable:
  calculation: The functions evaluate a formula. Nothing is divided in space or time.
checks:
- kind: code
  what: "`alpha_GroeneveldDelorme`: coefficient of water at 5, 70 and 160 bar with a wall 20 to 500 K above saturation, at the limits of quality, flow and wall temperature, and of R134a at 10 bar"
  reference: The formula of [NRC2011], solved outside Modelica with the properties of another code
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.FilmBoiling_GroeneveldDelorme
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]"]
  page: wall-heat-transfer-models
- kind: code
  what: "`alpha_GroeneveldDelorme` in `Alphas_TwoPhase_4Region`, water at 70 bar, wall 250 K above saturation and at 1150 K"
  reference: The formula of [NRC2011], solved outside Modelica with the properties of another code
  test: TRANSFORMTest.Fluid.ClosureRelations.PostCHF_FourRegions
  vars: ["unitTests.x[2]", "unitTests.x[4]"]
  page: wall-heat-transfer-models
- kind: code
  what: "`alpha_GroeneveldDelorme` at 19 levels of a rod bundle, 44 to 134 bar, quality 0.47 to 0.89"
  reference: The same formula calculated in the report of the experiment [Yoder1982]
  test: TRANSFORMTest.Experiments.RodBundle_FilmBoiling
  vars: ["alpha_default"]
  page: experiments/rod-bundle-film-boiling
- kind: code
  what: "`alpha_Groeneveld` with given properties of water at 70 bar (quality 0.6, reversed flow) and at 5 bar (quality 0.2)"
  reference: The formula, by hand
  test: TRANSFORMTest.Fluid.ClosureRelations.PostCHF_FourRegions
  vars: ["unitTests.x[5]", "unitTests.x[6]"]
  page: wall-heat-transfer-models
- kind: code
  what: "`alpha_Groeneveld` with given properties of water at 70 bar, quality 0 to 0.2, 1000 kg/(m²·s)"
  reference: The formula, calculated outside Modelica
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.CriticalQuality_Limits
  result: Within 0.02 %
  page: heat-transfer-correlations
- kind: code
  what: "`alpha_Groeneveld` in the rod bundle, the same 19 levels"
  reference: The same formula calculated in the report of the experiment [Yoder1982]
  test: TRANSFORMTest.Experiments.RodBundle_FilmBoiling
  vars: ["alpha_4Region"]
  page: experiments/rod-bundle-film-boiling
- kind: code
  what: "`alpha_GroeneveldDelorme` in `Alphas_TwoPhase_4Region`, divided by the value of a look-up table, 70, 100 and 150 bar"
  reference: Look-up table for film boiling in tubes [IAEA2001]
  test: TRANSFORMTest.Fluid.ClosureRelations.Dryout_Regions
  vars: ["unitTests.x[7]", "unitTests.x[8]", "unitTests.x[9]"]
  show: value
  unit: " "
  note: 1.09 at 70 bar, 1.01 at 100 bar and 1.16 at 150 bar.
  page: wall-heat-transfer-models
- kind: validation
  what: "`alpha_GroeneveldDelorme` in a rod bundle, quality 0.47 to 0.9, 226 to 806 kg/(m²·s), 19 levels, calculated over measured"
  reference: Measured rod temperatures and heat fluxes [Yoder1982]
  test: TRANSFORMTest.Experiments.RodBundle_FilmBoiling
  result: "Mean 0.77, single levels 0.53 to 1.01"
  note: The measured wall temperature is given.
  page: experiments/rod-bundle-film-boiling
- kind: validation
  what: "`alpha_Groeneveld` at the same levels"
  reference: Measured rod temperatures and heat fluxes [Yoder1982]
  test: TRANSFORMTest.Experiments.RodBundle_FilmBoiling
  result: "Mean 0.88, single levels 0.63 to 1.07"
  note: The measured wall temperature is given. At 11 of the levels the mass flux is below the range of the correlation.
  page: experiments/rod-bundle-film-boiling
not_covered: |
  - Measurements in a single tube, and the quality at which the wall dries out.
  - The temperature of the steam. Only the coefficient at the wall is compared.
  - Downward and horizontal flow. The code checks with reversed flow only show that the sign has no effect.
references:
- {key: Groeneveld1976, text: "D. C. Groeneveld, G. G. J. Delorme. *Prediction of thermal non-equilibrium in the post-dryout regime.* Nuclear Engineering and Design 36, 17-26, 1976."}
- {key: NRC2011, text: "*FRAPTRAN 1.4: A Computer Code for the Transient Analysis of Oxide Fuel Rods.* NUREG/CR-7023, Vol. 1, Appendix D, equations D.88, D.89 and D.93 to D.98. U.S. Nuclear Regulatory Commission, 2011."}
- {key: VDI2010, text: "*VDI Heat Atlas*, 2nd edition, 2010. Section H3.6."}
- {key: IAEA2001, text: "*Thermohydraulic Relationships for Advanced Water Cooled Reactors.* IAEA-TECDOC-1203, International Atomic Energy Agency, 2001. Equation 25 and Table 4.7. [PDF](https://www-pub.iaea.org/MTCD/publications/PDF/te_1203_prn.pdf)"}
- {key: Groeneveld2003, text: "D. C. Groeneveld, L. K. H. Leung, A. Z. Vasić, Y. J. Guo, S. C. Cheng. *A look-up table for fully developed film-boiling heat transfer.* Nuclear Engineering and Design 225, 83-97, 2003. [doi:10.1016/S0029-5493(03)00149-3](https://doi.org/10.1016/S0029-5493(03)00149-3)"}
- {key: Yoder1982, text: "G. L. Yoder, D. G. Morris, C. B. Mullins, L. J. Ott, D. A. Reed. *Dispersed Flow Film Boiling in Rod Bundle Geometry: Steady State Heat Transfer Data and Correlation Comparisons.* NUREG/CR-2435, ORNL-5822, 1982."}
---
## Choosing

| Case | Function |
| --- | --- |
| Wall after dryout in general, and below 34 bar; the default of the boiling models of pipes | `alpha_GroeneveldDelorme` |
| 34 to 215 bar and more than 700 kg/(m²·s), or a comparison with results of this widespread formula | `alpha_Groeneveld` |

## Equations

$G$ is the mass flux, $D$ the hydraulic diameter, $x$ the steam quality at equilibrium and $T_{wall}$ the wall temperature. $\lambda$, $\mu$, $\rho$, $c_p$, $h$ and $Pr$ are the conductivity, viscosity, density, heat capacity, enthalpy and Prandtl number, with the index $v$ for saturated vapor and $l$ for saturated liquid. Both functions give the coefficient for the difference to saturation:

$$q = \alpha\, (T_{wall} - T_{sat})$$

### Groeneveld and Delorme

Steam takes up heat faster than the drops can evaporate. Its enthalpy $h_a$ is therefore above saturation, and less water has evaporated than at equilibrium [Groeneveld1976] [NRC2011]:

$$\frac{h_a - h_v}{h_v - h_l} = \exp(-\tan\psi)\, \exp\left(-\frac{1}{(3 a)^{4}}\right), \qquad x_a = \frac{x\,(h_v - h_l)}{h_a - h_l}, \qquad a = \frac{x}{x + \frac{\rho_v}{\rho_l}(1 - x)}$$

$$\psi = 0.13864\, Pr_v^{0.2031} \left(\frac{|G|\, D\, x}{\mu_v\, a}\right)^{0.20006} \left(\frac{q\, D\, c_{p,v}}{\lambda_v\,(h_v - h_l)}\right)^{-0.09232} (1.3072 - 1.0833\, x + 0.8455\, x^2)$$

The heat goes from the wall to this steam, at its temperature $T_a$, and $\rho_a$ is its density. The index $f$ means vapor at the mean of wall and saturation temperature:

$$q = 0.008348\, \frac{\lambda_f}{D} \left[\frac{|G|\, D}{\mu_f} \left(x_a + \frac{\rho_a}{\rho_l} (1 - x_a)\right)\right]^{0.8774} Pr_f^{0.6112}\, (T_{wall} - T_a)$$

The heat flux $q$ stands on both sides. The function solves for it, for a given wall temperature.

### Groeneveld

Steam and drops are equally hot [VDI2010] [IAEA2001]:

$$\alpha = 0.00327\, \frac{\lambda_v}{D} \left[\frac{|G|\, D}{\mu_v} \left(x + \frac{\rho_v}{\rho_l} (1 - x)\right)\right]^{0.9} Pr_{w}^{1.32}\; Y^{-1.5}$$

$$Y = 1 - 0.1 \left[\left(\frac{\rho_l}{\rho_v} - 1\right) (1 - x)\right]^{0.4}$$

$Pr_w$ is the Prandtl number of vapor at the wall temperature.

## Assumptions and limits

| Function | Range | Outside |
| --- | --- | --- |
| `alpha_GroeneveldDelorme` | Water in vertical tubes, annular gaps and rod bundles. The film is dry over some length | The formula goes on, without a warning. The quality counts as at least 0.05 and at most 1, the wall as at least 2 K above saturation and at most `T_max` |
| `alpha_Groeneveld` | Water flowing upward in vertical tubes and annular gaps, 34 to 215 bar, 700 to 5300 kg/(m²·s), quality 0.1 to 0.9 [IAEA2001] | The formula goes on, without a warning. At low pressure $Y$ is held at 0.25 |

Compared with a look-up table for tubes of 8 mm [Groeneveld2003], function over table:

| Pressure | Mean, `alpha_GroeneveldDelorme` | 90 % of the results |
| --- | --- | --- |
| 1 to 5 bar | 1.41 | 0.77 to 2.96 |
| 10 to 34 bar | 0.92 | 0.52 to 1.34 |
| 50 to 90 bar | 0.97 | 0.59 to 1.20 |
| 130 to 170 bar | 1.13 | 0.69 to 1.54 |

- At 50 to 200 bar, 1000 to 5000 kg/(m²·s), quality 0.1 to 0.8 and a wall 100 to 500 K above saturation (1200 points), `alpha_GroeneveldDelorme` gives 0.98 times the table on average, 90 % between 0.64 and 1.33. `alpha_Groeneveld` gives 1.16, 90 % between 0.78 and 1.73. All of this was calculated outside Modelica, with the water properties of CoolProp.
- **Close behind the dryout front** the real coefficient is higher than both, because the steam is not yet hot.
- **Vapor temperature and density:** `alpha_GroeneveldDelorme` finds $T_a$ and $\rho_a$ from vapor at saturation, at the wall and halfway between instead of calling the medium in each step. The coefficient of water is within 5.6 % of the solution with exact properties at 640 points from 1 to 200 bar, 1.2 % as the root mean square.
- **Radiation** and drops that touch the wall have no term of their own.

The output `status` of `alpha_Groeneveld` shows where the vapor may be hotter than the drops, so that the real coefficient is lower [VDI2010]:

| `status` | Meaning |
| --- | --- |
| 0 | Both limits kept. The range above is not checked |
| 1 | Density ratio $\rho_l/\rho_v$ above 6. For water this is below about 150 bar |
| 10 | Mass flux below 2000 kg/(m²·s) |
| 11 | Both |

## Use

{{figure film-coefficient | Heat transfer coefficient after dryout in a tube of 8 mm. The dots are values of the look-up table [Groeneveld2003]. The dashed line is Dittus-Boelter with the properties of saturated vapor, at the speed of the mixture.}}

- **Decide first whether the wall is dry.** The quality at dryout comes from the [functions for the critical heat flux](../CHF/EPRI_flux.html) or from a measurement.
- **Rod bundles:** both functions give too little heat transfer on average, so the rods come out too hot. At single levels the coefficient is half the measured one.
- **Medium:** `alpha_GroeneveldDelorme` needs `Medium`, because it calculates vapor at the wall temperature. Where the properties of the medium end below 1073 K, set `T_max`.
- **Prandtl number at the wall** for `alpha_Groeneveld`: take it for vapor at the pressure of the fluid and the wall temperature, not below saturation. All other properties of the vapor are those at saturation.
- **When the heat flux is given,** the wall temperature is the solution of an equation, as in the example. Start it well above saturation.
- **In a pipe,** the [boiling models](../../../../../../Fluid/ClosureRelations/HeatTransfer/Models/DistributedPipe_1D_MultiTransferSurface/Alphas_TwoPhase_4Region.html) use `alpha_GroeneveldDelorme` between dryout and a quality of 1.2 (1 without wet steam in the pipe), on walls that are not colder than saturation. For a wall that is dry from a known quality on, set `x_CHF` to that quality less `dx_CHF` (0.1). Set to the quality itself, a wall just past dryout is calculated much too cold.

## Example

A tube of 10 mm carries water at 70 bar with 1000 kg/(m²·s). It has dried out, the quality is 0.7 and the wall is heated with 500 kW/m².

{{code film-boiling.mo}}

The coefficient is 2466 W/(m²·K) and the wall is at 489 °C, 203 K above saturation.
