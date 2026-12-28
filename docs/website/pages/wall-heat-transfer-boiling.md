---
title: Wall heat transfer of a boiling fluid in pipes
class: TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas_TwoPhase_4Region
kind: correlation
summary: These models calculate the heat transfer between a pipe wall and a fluid that boils, condenses or dries out along the pipe. Each uses its own coefficients for liquid, boiling, condensation and vapor, with smooth changes between them.
limit: The place where the wall dries out is an input. The heat flux of the wall does not move it, except in `Alphas_TwoPhase_3Region_CHFtransition`.
scope:
  code: Each region and change, 1 to 190 bar, both flow directions
  validation: Rod bundle after dryout, 44 to 134 bar; steam that condenses, 0.2 to 2.6 bar
adverse:
  validation: Large errors for single levels, and rods come out too hot
not_applicable:
  calculation: Each segment is a formula. The error from dividing a pipe into volumes is shown on the page of the pipe.
checks:
- kind: code
  what: "Coefficient with 4 regions, quality 0.5 to 1.25, given coefficients in each region"
  reference: The changes between the regions, by hand
  test: TRANSFORMTest.Fluid.ClosureRelations.PostCHF_FourRegions
  vars: ["unitTests.x[1]", "unitTests.x[10]", "unitTests.x[11]"]
  page: wall-heat-transfer-models
- kind: code
  what: "Coefficient with 4 regions, water at 70 bar and a quality of 0.6: wall 250 K above saturation and at 1150 K, after dryout, and a wall 20 K below saturation, where steam condenses"
  reference: The equations below, calculated outside Modelica
  test: TRANSFORMTest.Fluid.ClosureRelations.PostCHF_FourRegions
  vars: ["unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]"]
  page: wall-heat-transfer-models
- kind: code
  what: "Start of boiling, thermodynamic quality −0.05 to 0 and on to a void fraction of 0.05, 1 to 70 bar: 3, 4 and 5 regions"
  reference: The equations below, calculated outside Modelica
  test: TRANSFORMTest.Fluid.ClosureRelations.BoilingStart_Regions
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[7]"]
  page: wall-heat-transfer-models
- kind: code
  what: "The same for the models of a pipe with one wall surface, 2 and 155 bar"
  reference: The equations below, calculated outside Modelica
  test: TRANSFORMTest.Fluid.ClosureRelations.BoilingStart_Regions
  vars: ["unitTests.x[5]", "unitTests.x[6]"]
  page: wall-heat-transfer-models
- kind: code
  what: "Quality 0.05 to 1.25 with the default coefficients: 3 regions at 70 bar with a hot and a cold wall, 5 regions at 10 bar"
  reference: The equations below, calculated outside Modelica
  test: TRANSFORMTest.Fluid.ClosureRelations.Dryout_Regions
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[4]"]
  page: wall-heat-transfer-models
- kind: code
  what: "The same with 4 regions, 70 bar, wall 200 K above the fluid"
  reference: The equations below, calculated outside Modelica
  test: TRANSFORMTest.Fluid.ClosureRelations.Dryout_Regions
  vars: ["unitTests.x[3]"]
  page: wall-heat-transfer-models
- kind: code
  what: "The same for the models of a pipe with one wall surface, 1 and 155 bar, hot walls"
  reference: The equations below, calculated outside Modelica
  test: TRANSFORMTest.Fluid.ClosureRelations.Dryout_Regions
  vars: ["unitTests.x[5]", "unitTests.x[6]"]
  page: wall-heat-transfer-models
- kind: code
  what: "The same six cases with your own coefficient after dryout: saturated vapor with 3 and 5 regions, Groeneveld's formula with 4"
  reference: The equations below, calculated outside Modelica
  test: TRANSFORMTest.Fluid.ClosureRelations.Dryout_OwnCoefficient
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  page: wall-heat-transfer-models
- kind: code
  what: "Start of boiling in water at rest, 5 regions"
  reference: The equations below, calculated outside Modelica
  test: TRANSFORMTest.Fluid.ClosureRelations.BoilingStart_LiquidAtRest
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: wall-heat-transfer-models
- kind: code
  what: "Coefficient at walls below and above the critical heat flux, two walls in each segment, 70 bar, superheated steam beside a wall 40 K above saturation, and start of boiling at 1 bar"
  reference: The equations below and the look-up table [Groeneveld2007], calculated outside Modelica
  test: TRANSFORMTest.Fluid.ClosureRelations.CriticalHeatFlux_EachSurface
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]"]
  page: wall-heat-transfer-models
- kind: code
  what: "Coefficient after dryout with 4 regions, divided by the value of a look-up table, 70, 100 and 150 bar"
  reference: Look-up table for film boiling in tubes [IAEA2001]
  test: TRANSFORMTest.Fluid.ClosureRelations.Dryout_Regions
  vars: ["unitTests.x[7]", "unitTests.x[8]", "unitTests.x[9]"]
  show: value
  unit: " "
  note: 1.09 at 70 bar, 1.01 at 100 bar and 1.16 at 150 bar.
  page: wall-heat-transfer-models
- kind: code
  what: "Cooled pipe in which superheated steam becomes water, constant inputs: outlet flow over inlet flow from 160 s on, and wall temperatures at the end"
  reference: Steady flow, and the equations below with the heat balance of the pipe, calculated outside Modelica
  test: TRANSFORMTest.Fluid.Pipes.Condensing_ConstantInputs
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  unit: " "
  note: The first error is a flow ratio, the others are in K.
  page: wall-heat-transfer-models
- kind: code
  what: "Coefficient with the critical heat flux model at a wall 12 K below saturation, 70 bar, quality 0.95 to 0.05"
  reference: The equations below, calculated outside Modelica
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Condensation_Tube
  vars: ["unitTests.x[6]"]
  page: wall-heat-transfer-models
- kind: code
  what: "Coefficient at walls 10 to 80 K below saturation: R134a at 8 bar, water at 70 bar without flow, liquid just below saturation, superheated steam"
  reference: The equations below, calculated outside Modelica
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Condensation_Regions
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  page: wall-heat-transfer-models
- kind: code
  what: "Coefficient at a wall 15 K below saturation with 5 regions, divided by the value of the correlation"
  reference: Shah's correlation for condensation in tubes [Shah2022]
  test: TRANSFORMTest.Fluid.ClosureRelations.Dryout_Regions
  vars: ["unitTests.x[10]"]
  show: value
  unit: " "
  page: wall-heat-transfer-models
- kind: validation
  what: "Heat flux where steam condenses in a vertical tube of 7.4 mm, five of ten runs, at the start and at 25, 50 and 75 % of the measured length"
  reference: Measured heat fluxes [Goodykoontz1967]
  test: TRANSFORMTest.Experiments.CondensingTube_Steam
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[6]"]
  note: The measured pressure and wall temperature are given. Calculated with 4 and 5 regions.
  page: experiments/condensing-tube
- kind: validation
  what: "Default coefficient after dryout in a rod bundle, quality 0.47 to 0.9, 19 levels, calculated over measured"
  reference: Measured rod temperatures and heat fluxes [Yoder1982]
  test: TRANSFORMTest.Experiments.RodBundle_FilmBoiling
  result: "Mean 0.77, single levels 0.53 to 1.01. Rods −5 to +359 K"
  note: Calculated with 5 regions. The change to vapor at a quality of 1 to 1.2 was chosen with these measurements. Dryout and the wall temperature in the correlation are given. The rod temperature follows from the measured heat flux and the calculated coefficient.
  page: experiments/rod-bundle-film-boiling
- kind: validation
  what: "The same at a quality of 0.9 to 0.99, 7 levels"
  reference: Measured rod temperatures and heat fluxes [Yoder1982]
  test: TRANSFORMTest.Experiments.RodBundle_FilmBoiling
  result: "Mean 0.86, single levels 0.71 to 1.06. Rods −24 to +158 K"
  page: experiments/rod-bundle-film-boiling
- kind: validation
  what: "The same at a quality of 1.01 to 1.17, 14 levels"
  reference: Measured rod temperatures and heat fluxes [Yoder1982]
  test: TRANSFORMTest.Experiments.RodBundle_FilmBoiling
  result: "Mean 1.17, single levels 0.86 to 1.58. Rods −99 to +43 K"
  page: experiments/rod-bundle-film-boiling
- kind: validation
  what: "The coefficient of saturated vapor given as your own, 5 regions, 26 levels at a quality of 0.47 to 0.99"
  reference: Measured rod temperatures and heat fluxes [Yoder1982]
  test: TRANSFORMTest.Experiments.RodBundle_FilmBoiling
  result: "Mean 2.13, single levels 1.35 to 2.79. Rods −245 to −103 K"
  page: experiments/rod-bundle-film-boiling
not_covered: |
  - Measurements of wall temperatures before dryout and in subcooled boiling, and of condensation above 2.6 bar.
  - The place of dryout. The comparison with the rod bundle starts after it.
  - Wall temperatures that the model calculates by itself after dryout, in tubes and in bundles.
  - Fluids other than water.
references:
- {key: Chen1966, text: "J. C. Chen. *Correlation for Boiling Heat Transfer to Saturated Fluids in Convective Flow.* Industrial & Engineering Chemistry Process Design and Development 5(3), 322-329, 1966. [doi:10.1021/i260019a023](https://doi.org/10.1021/i260019a023)"}
- {key: NRC2011, text: "*FRAPTRAN 1.4: A Computer Code for the Transient Analysis of Oxide Fuel Rods.* NUREG/CR-7023, Vol. 1, Appendix D. U.S. Nuclear Regulatory Commission, 2011."}
- {key: IAEA2001, text: "*Thermohydraulic Relationships for Advanced Water Cooled Reactors.* IAEA-TECDOC-1203, International Atomic Energy Agency, 2001."}
- {key: Groeneveld2007, text: "D. C. Groeneveld et al. *The 2006 CHF look-up table.* Nuclear Engineering and Design 237, 1909-1922, 2007. [doi:10.1016/j.nucengdes.2007.02.014](https://doi.org/10.1016/j.nucengdes.2007.02.014)"}
- {key: Shah2022, text: "M. M. Shah. Inventions 7(4), 114, 2022, equation 1. [doi:10.3390/inventions7040114](https://doi.org/10.3390/inventions7040114)"}
- {key: Goodykoontz1967, text: "J. H. Goodykoontz, R. G. Dorsch. *Local heat-transfer coefficients and static pressures for condensation of high-velocity steam within a tube.* NASA TN D-3953, 1967. Table I. [ntrs.nasa.gov](https://ntrs.nasa.gov/citations/19670015131)"}
- {key: Yoder1982, text: "G. L. Yoder, D. G. Morris, C. B. Mullins, L. J. Ott, D. A. Reed. *Dispersed Flow Film Boiling in Rod Bundle Geometry: Steady State Heat Transfer Data and Correlation Comparisons.* NUREG/CR-2435, ORNL-5822, 1982."}
---
## Choosing

| Case | Class |
| --- | --- |
| The flow can be laminar or stop | `Alphas_TwoPhase_5Region` |
| Turbulent flow | `Alphas_TwoPhase_3Region` or `Alphas_TwoPhase_4Region`: with their defaults they differ only for a dryout above a quality of 0.8 |
| The heat flux decides where boiling ends: water in a vertical tube of about 8 mm | `Alphas_TwoPhase_3Region_CHFtransition` |

`Alphas_TwoPhase_3Region` and `Alphas_TwoPhase_5Region` also exist in `DistributedPipe_1D`, for `GenericPipe` with one wall surface, kept for existing models.

## Equations

| Region | Coefficient |
| --- | --- |
| Liquid | Dittus-Boelter with all of the flow as liquid |
| Boiling | Chen's correlation [Chen1966] |
| Condensation, on a wall colder than saturation at every quality | [Shah's correlation](../../../../../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/TwoPhase/Condensation/alpha_Shah_Condensation.html#equations) [Shah2022] |
| After dryout | The correlation of [Groeneveld and Delorme](../../../../../HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/TwoPhase/PostCHF/alpha_Groeneveld.html#equations) [NRC2011] |
| Vapor | Dittus-Boelter for saturated vapor at the speed of the mixture; for superheated vapor with its own properties |

With 5 regions, liquid and vapor have the laminar value $4.36\,\lambda/D$ below a Reynolds number of 2300 and change to the turbulent one up to 4000. The coefficients of boiling and condensation are at least the laminar one of the liquid, for condensation at least that of saturated liquid.

A smooth curve leads from one coefficient to the next, as [between laminar and turbulent flow](Nus_SinglePhase_2Region.html#equations):

| Change | Middle | Half width |
| --- | --- | --- |
| Liquid to boiling | Quality −0.02 | 0.02 |
| Boiling to after dryout | `x_CHF` | `dx_CHF`, 0.1 |
| After dryout to vapor | Quality 1.1 | 0.1 |
| The same in a pipe without wet steam | Quality 0.95 | 0.05 |
| Warm wall to condensation | Wall 1 K below saturation | 1 K |
| Boiling to vapor in the model with the critical heat flux | Heat flux of the wall equal to the table value | 100 W/m² |
| The same in superheated vapor, at every heat flux | Quality 1.02 | 0.02 |

- The default of `x_CHF` is Kon'kov's quality for a heat flux `q_CHF` of 500 kW/m², at most 0.9.
- A wall colder than saturation does not dry out. Superheated vapor next to it gives its own part of the heat with the vapor coefficient.
- `x_CHF` acts as at least `dx_CHF` and at most 1 − `dx_CHF`, so boiling has ended at a quality of 1.
- Beyond a quality of 1 the vapor next to a hot wall is hotter than at equilibrium and still carries drops. This needs wet steam in the same pipe: `x_low`, by default the lower quality of the first and the last segment, is below 0.95 (half width of this change 0.05). Set `x_low = 0` where the steam comes from boiling that these two do not show: behind another component, in a pipe wet only in the middle, or with only one or a few segments. Otherwise the wall comes out too cold.

The heat flow follows from the coefficient and the difference between the wall and the mean temperature of the fluid, as described for a [given coefficient](Alphas.html#equations).

{{figure boiling-regions | Wall temperature along a tube of 10 mm with water at 70 bar and 1000 kg/(m²·s). The figure uses the equations of the classes; liquid below saturation has the properties of saturated liquid.}}

## Assumptions and limits

| Quantity | Range | Outside |
| --- | --- | --- |
| Chen's correlation | Vertical flow below the critical heat flux, quality about 0.01 to 0.7, not for liquid metals [Chen1966] | Used up to dryout, without a warning |
| Correlation for condensation | Pure vapor in tubes of 7 to 40 mm, water up to about 97 bar | Used without a warning. It fades out from 0.96 to 1 of the critical pressure |
| Correlation after dryout | Water in vertical tubes, annular gaps and rod bundles [NRC2011] | Used without a warning. The wall counts as at least 2 K above saturation and at most `T_wall_max`, 1073 K |
| Default of `x_CHF` | Water in tubes of 4 to 32 mm, 4.9 to 196 bar, 200 to 5000 kg/(m²·s), below 1200 kW/m² | Used without a warning |
| Table of the critical heat flux | Water in a vertical tube of 8 mm [Groeneveld2007] | No correction for diameter or shape. At the edge of the table the value is held |
| Wall temperature | Properties of the medium up to `T_wall_max` | The coefficient after dryout stays that of a wall at `T_wall_max` |

- **After dryout in a rod bundle** the coefficient is 0.77 times the measured one on average below a quality of 0.9, and half of it at single levels [Yoder1982]: the rods come out too hot. Around a quality of 1 it is closer: 0.86 times the measured one on average at 0.9 to 0.99, 1.17 times at 1.01 to 1.17. The one level at 1.32, where the vapor coefficient acts, gives 1.3 times.
- **The model with the critical heat flux** has saturated vapor after dryout. In the rod bundle such a coefficient is 1.4 to 2.8 times the measured one, and the wall comes out too cold.
- **Liquid well below saturation:** no boiling at the wall. Below a quality of −0.04 a wall above saturation has the liquid coefficient and comes out too hot. The change up to 0 is a joining curve, not a correlation.
- **Departure from nucleate boiling** at low quality is only in the model with the critical heat flux.
- **Zero flow:** all coefficients go to zero except with 5 regions.

## Use

- **In the pipe,** set `use_HeatTransfer = true` and choose the model as `HeatTransfer`. The medium must have two phases.
- **Set the end of boiling.** For a tube give `q_CHF`, the heat flux of your wall. For a rod bundle or another fluid give `x_CHF`.
- **If the dryout quality is known:** the change spreads over `x_CHF` ± `dx_CHF`. Set `x_CHF` to the dryout quality less `dx_CHF`, or the wall comes out too cold just after dryout. If the dryout quality is below twice `dx_CHF`, also reduce `dx_CHF`.
- **Moving dryout front:** a small `dx_CHF` costs solver time. Its range is 0.001 to 0.5.
- **Your own coefficients:** every region has an input, for example `alphas_NucleateBoiling` with 4 regions and `alpha_TwoPhaseSaturated` in the others. After dryout it is `alphas_PostCHF` in all of them; your own vapor coefficient acts only from a quality of 1 on. On a wall colder than saturation it is `alphas_Condensation`, which belongs to the difference between saturation and wall; your own coefficient for boiling does not act there. Use `Res_liquid`, `Prs_liquid`, `lambdas_liquid` and the same names with `vapor`. `Res` and `Prs` of a mixture have no physical meaning.
- **The model with the critical heat flux** needs the library SDF, which reads the table.

## Example

Water at 0.08 kg/s, 275 °C and 70 bar boils in a tube of 10 mm and 4 m, heated with 800 kW/m². `q_CHF` is set to the same value.

{{code boiling-tube.mo}}

Dryout is centered at a quality of 0.59. In segment 5, at a quality of 0.17, the coefficient is 49 150 W/(m²·K) and the wall is at 303 °C. In segment 18, at a quality of 0.71, the coefficient is 2488 W/(m²·K) and the wall is at 607 °C.
