---
title: Wall heat transfer of a liquid or a gas in pipes
class: TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Nus_SinglePhase_2Region
kind: correlation
summary: These models calculate the heat transfer between a pipe wall and a liquid or a gas from the Reynolds and Prandtl numbers in each segment. The main one joins a laminar and a turbulent Nusselt number.
limit: For developed flow in a tube, without boiling or condensation. In a rod bundle cooled by steam at Reynolds numbers below 2700, the rods come out 255 to 618 K too hot with the defaults.
scope:
  code: Laminar, turbulent and reversed flow of water and air
  validation: Rod bundle cooled by steam
adverse:
  validation: Defaults far off for steam at low flow
not_applicable:
  calculation: Each segment is a formula. The error from dividing a pipe into volumes is shown on the page of the pipe.
checks:
- kind: code
  what: "Heat flow and Nusselt number of the laminar and turbulent model, pipe with one wall surface, warm and cool wall, air, forward and backward"
  reference: The equations below, by hand
  test: TRANSFORMTest.Fluid.ClosureRelations.WallHeat_OneSurface
  vars: ["unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]"]
  page: wall-heat-transfer-models
- kind: code
  what: "Nusselt number and heat flow of Dittus-Boelter with a factor and exponents of its own and in the model with a list, water at 20 and 25 bar, warm and cool walls, forward and backward; the model with a list also at rest"
  reference: The published equation, calculated outside Modelica
  test: TRANSFORMTest.Fluid.ClosureRelations.WallHeat_TurbulentCorrelations
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]"]
  page: wall-heat-transfer-models
- kind: code
  what: "The same with Sieder-Tate, factor 0.023"
  reference: The published equation, calculated outside Modelica
  test: TRANSFORMTest.Fluid.ClosureRelations.WallHeat_TurbulentCorrelations
  vars: ["unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]"]
  page: wall-heat-transfer-models
- kind: code
  what: "Heat flow with Dittus-Boelter and with Gnielinski, each with an added resistance, air, forward, at rest and backward"
  reference: The published equations and two resistances in series, by hand
  test: TRANSFORMTest.Fluid.ClosureRelations.WallHeat_ZeroFlow
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  note: At rest, Dittus-Boelter gives zero within 10⁻⁶ W and the model with Gnielinski the laminar value.
  page: wall-heat-transfer-models
- kind: code
  what: "Nusselt number and heat flow of McCarthy-Wolf in both models, gas at 300 and 350 K, walls at 320 to 1200 K"
  reference: The published equation, by hand
  test: TRANSFORMTest.Fluid.ClosureRelations.McCarthyWolf_HotWall
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  page: wall-heat-transfer-models
- kind: code
  what: "Viscosity at the wall temperature for Sieder-Tate, 2 and 20 % hydrogen by mass in nitrogen, wall up to 100 K warmer"
  reference: Formula of Wilke with tabulated viscosities, outside Modelica
  test: TRANSFORMTest.Fluid.ClosureRelations.WallState_GasMixture
  result: "Within 5 %. Equal to the viscosity of the gas where the wall has its temperature."
  page: wall-heat-transfer-models
- kind: code
  what: "Rod temperature in steam, with a Nusselt number at the wall temperature set as input, and radiation"
  reference: The same formula, by hand
  test: TRANSFORMTest.Experiments.RodBundle_SteamCooling_WallProperties
  vars: ["rods_I.T_rod", "rods_J.T_rod", "rods_K.T_rod", "rods_L.T_rod", "rods_M.T_rod", "rods_N.T_rod"]
  unit: K
  page: experiments/rod-bundle-steam
- kind: validation
  what: "Rod temperature in a bundle cooled by steam, 4 to 7.5 MPa, 13 to 30 kg/(m² s), Reynolds number 5000 to 17 700, defaults"
  reference: Measured rod temperatures [Anklam1982]
  test: TRANSFORMTest.Experiments.RodBundle_SteamCooling
  result: "Mean −42 to +66 K, single points −133 to +116 K"
  page: experiments/rod-bundle-steam
- kind: validation
  what: "The same at 3 and 5 kg/(m² s), Reynolds number 1100 to 2700, defaults"
  reference: Measured rod temperatures [Anklam1982]
  test: TRANSFORMTest.Experiments.RodBundle_SteamCooling
  result: "Mean +316 and +498 K, single points +255 to +618 K"
  page: experiments/rod-bundle-steam
- kind: validation
  what: "All six states, with the formula at the wall temperature and radiation described under Use, and the steam temperature of the report"
  reference: Measured rod temperatures [Anklam1982]
  test: TRANSFORMTest.Experiments.RodBundle_SteamCooling_WallProperties
  result: "Mean −3 to +66 K, single points −19 to +130 K"
  page: experiments/rod-bundle-steam
not_covered: |
  - Laminar flow in a round tube against measurements, and the joining curve on its own.
  - Water in turbulent flow against measurements.
  - The Nusselt number of Sieder-Tate in a gas mixture. The viscosity at the wall is checked.
references:
- {key: Lienhard2024, text: "J. H. Lienhard IV, J. H. Lienhard V. *A Heat Transfer Textbook*, 6th edition, Phlogiston Press, 2024. [ahtt.mit.edu](https://ahtt.mit.edu)"}
- {key: McCarthy1960, text: "J. R. McCarthy, H. Wolf. *The Heat Transfer Characteristics of Gaseous Hydrogen and Helium.* Report RR-60-12, 1960. [osti.gov/biblio/4842792](https://www.osti.gov/biblio/4842792)"}
- {key: Anklam1982, text: "T. M. Anklam et al. *Experimental Investigations of Uncovered-Bundle Heat Transfer and Two-Phase Mixture-Level Swell under High-Pressure Low Heat-Flux Conditions.* NUREG/CR-2456, ORNL-5848, 1982."}
---
## Choosing

| Case | Class |
| --- | --- |
| Liquid or gas in a pipe; also with a Nusselt number of your own | `Nus_SinglePhase_2Region` |
| Correlation picked from a list: Gnielinski, Sieder-Tate, McCarthy-Wolf, Dittus-Boelter, a power law with a constant, four for liquid metal along rod bundles | `Nus_SinglePhase_2Region_modelBased` |
| Always turbulent, with a factor and exponents of your own | `Nus_DittusBoelter_Simple` |
| The same for a gas at a much hotter wall | `Nus_McCartyWolf_Simple` |

The first class also exists in `DistributedPipe_1D`, for `GenericPipe` with one wall surface, kept for existing models. It has no `states_wall`, no added resistance and no radiation. If the fluid can boil or condense, use the [boiling models](Alphas_TwoPhase_4Region.html).

## Equations

Heat transfer coefficient of one segment, with the thermal conductivity $\lambda$ and the hydraulic diameter $D$:

$$\alpha = Nu\, \frac{\lambda}{D}, \qquad Re = \frac{\rho\, D\, |v|}{\mu}, \qquad Pr = \frac{\mu\, c_p}{\lambda}$$

Laminar up to $Re$ 2300 and turbulent from 4000:

$$Nu_{lam} = 4.36, \qquad Nu_{turb} = 0.023\,Re^{0.8} Pr^{0.4}$$

In between, a smooth curve joins them:

$$Nu = Nu_{lam} + \frac{Nu_{turb} - Nu_{lam}}{2}\left[1 + \tanh\left(\tan\left(\frac{\pi}{2}\,\frac{Re - 3150}{850}\right)\right)\right]$$

With `Nus_SinglePhase_2Region_modelBased` you pick each of the two. For Gnielinski's choice, with $r$ the larger of $Re$ and 1000 [Lienhard2024]:

$$Nu = \frac{(f/8)\,(r - 1000)\,Pr}{1 + 12.7\sqrt{f/8}\,(Pr^{2/3} - 1)}, \qquad f = (0.79 \ln r - 1.64)^{-2}$$

The choice of Sieder and Tate is $A\,Re^{0.8} Pr^{1/3} (\mu/\mu_w)^{0.14}$, with the viscosity $\mu_w$ at the wall temperature.

The two simple models use one formula at every Reynolds number. The one of McCarthy and Wolf multiplies it by a power of the temperature ratio of wall and fluid:

$$Nu = 0.025\,Re^{0.8} Pr^{0.4} \left(\frac{T_w}{T_f}\right)^{-0.55}$$

The heat flow follows from $\alpha$ as described for a [given coefficient](Alphas.html#equations), with the same options for a correction factor, an added resistance and radiation.

{{figure two-region-nusselt | Nusselt number of `Nus_SinglePhase_2Region` (Dittus-Boelter) or of the model with a list (Gnielinski above 4000). The gray band is the joining curve. The figure uses the equations of the classes.}}

## Assumptions and limits

| Quantity | Range | Outside |
| --- | --- | --- |
| Laminar value | Developed flow, round tube, uniform heat flux | 3.66 at a uniform wall temperature [Lienhard2024]. Higher near the inlet. Set `Nus_lam` |
| Dittus-Boelter | $Re$ above about 10 000, $Pr$ 0.67 to 100, heated fluid [Lienhard2024] | Used from $Re$ 4000 on, without a warning. For a cooled fluid set the exponent of $Pr$ to 0.3; it does not change by itself |
| Gnielinski | $Re$ 2300 to 5·10⁶, $Pr$ 0.6 to 10⁵, smooth tube [Lienhard2024] | Used without a warning |
| McCarthy-Wolf | Hydrogen and helium, $Re$ 4000 to 1.5·10⁶, $T_w/T_f$ 1.6 to 11.1 [McCarthy1960] | Used without a warning |
| Joining curve | None | It is not a correlation |

- Lienhard gives errors of +25 % to −40 % for the Dittus-Boelter formula [Lienhard2024].
- Fluid properties are those at the mean temperature of the fluid. Only Sieder-Tate and McCarthy-Wolf correct for the wall temperature. The fluid at the wall has the composition of the fluid in the segment.
- No model here includes natural convection, spacer grids or the roughness of the wall.
- Liquid metals have a Prandtl number far below these ranges. Set `Nus_turb` and `Nus_lam` to a correlation for them.

## Use

- **In the pipe,** set `use_HeatTransfer = true` and choose the model as `HeatTransfer`.
- **Your own correlation:** set `Nus_turb`, `Nus_lam` or both, one value for each segment and surface. They are inputs and can be expressions of `Res[i]`, `Prs[i]` and `states_wall[i,j]`.
- **Model with a list:** `Nus_region1` is used below $Re$ 2300, `Nus_region2` above 4000. Both are calculated at every Reynolds number, also outside their range.
- **Sieder-Tate:** the default factor is 0.027. The textbook cited here gives 0.023 [Lienhard2024]; set `A` in the choice.
- **Flow that can stop:** the two simple models give no convection at zero flow. The models with two regions keep the laminar value.
- **Hot rods or tubes in steam:** the report on the rod bundle recommends properties at the wall temperature, for $Re_w$ of 2000 to 10 000 [Anklam1982]:

$$Nu_w = 0.021\,Re_w^{0.8} Pr_w^{0.4}, \qquad Re_w = \frac{\rho_w\, D\, |v|}{\mu_w}$$

  Set `Nus_turb` and `Nus_lam` to $Nu_w$, `lambda` to the conductivity at the wall temperature, and `use_RadHT = true`. An `epsilon` of 0.35 fits this bundle, where part of the radiation goes to unheated rods.

## Example

Water at 0.3 kg/s and 20 °C flows through a tube of 20 mm and 5 m with a wall at 80 °C. Gnielinski replaces the default for turbulent flow.

{{code single-phase-heat-transfer.mo}}

At a Reynolds number of 19 099 the Nusselt number is 142.4 and the coefficient 4258 W/(m²·K). The water leaves at 58.2 °C. With `Nus_SinglePhase_2Region` instead, the Nusselt number is 133.2 and the outlet 56.8 °C.
