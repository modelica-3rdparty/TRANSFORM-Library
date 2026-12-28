---
title: Heat transfer models for a convection resistance
class: TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Nus_SinglePhase_2Region
kind: correlation
summary: These models calculate the heat transfer coefficient between a surface and a fluid whose state and flow you give. You choose one of them in a convection resistance, which connects a wall to a fluid without a pipe model.
limit: Made for flow inside round tubes. For flow over a plate or across a tube, give your own Nusselt number.
scope:
  code: Coefficients of water and gas, film temperature, five regions
not_applicable:
  calculation: Each segment is a formula. Nothing is divided in time.
none:
  validation: No measurement has been compared yet. The page on heat transfer in pipes has comparisons for related correlations.
checks:
- kind: code
  what: "Coefficient in turbulent flow at 70 bar: liquid water at 530 K with a wall up to 680 K, and steam at 610 K with a wall down to 440 K"
  reference: The equation for smooth walls at the film temperature, calculated outside Modelica
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Film_Saturation
  vars: ["unitTests.x[2]", "unitTests.x[4]"]
  page: heat-transfer-correlations
- kind: code
  what: Density of the film of a gas mixture, moist air and water, and heat capacity of the film of the gas mixture
  reference: Ideal gas law and an independent property code
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Film_Composition
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]"]
  page: heat-transfer-correlations
- kind: code
  what: "Density of the film where the mean temperature passes saturation, water at 70 bar and above the critical pressure, and R134a"
  reference: "The rule under Assumptions and limits, calculated outside Modelica"
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Film_Saturation
  vars: ["unitTests.x[1]", "unitTests.x[3]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]", "unitTests.x[11]", "unitTests.x[12]", "unitTests.x[15]"]
  page: heat-transfer-correlations
- kind: code
  what: "Temperature of the film of boiling R134a at 8 bar, with a wall 3 K below to 3 K above saturation"
  reference: "The rule under Assumptions and limits"
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.PropertyTemperature_R134a
  vars: ["unitTests.x[5]"]
  unit: K
  page: wall-heat-transfer-models
- kind: code
  what: "The same near the critical pressure, water at 200 to 220.5 bar"
  reference: "The rule under Assumptions and limits, calculated outside Modelica"
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Film_Saturation
  vars: ["unitTests.x[14]"]
  page: heat-transfer-correlations
- kind: code
  what: "Five regions with water at 70 bar: hot wall, quality 0 to 0.95, and cold wall, quality 0.5 to 1.1"
  reference: The correlations of the regions and their changes, calculated outside Modelica
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Film_Saturation
  vars: ["unitTests.x[8]", "unitTests.x[9]"]
  page: heat-transfer-correlations
- kind: code
  what: "The same with a hot wall at a mass flux of 100 kg/(m²·s), quality 0.5 to 1.1"
  reference: The correlations of the regions and their changes, calculated outside Modelica
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Film_Saturation
  vars: ["unitTests.x[10]"]
  page: heat-transfer-correlations
- kind: code
  what: "Five regions with R134a at 10 bar, given boiling coefficient and quality at dryout; after dryout first a given coefficient, then the default"
  reference: The changes between the regions, calculated outside Modelica
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Film_Saturation
  vars: ["unitTests.x[13]", "unitTests.x[16]"]
  page: heat-transfer-correlations
- kind: code
  what: "Five regions with given coefficients, quality −0.1 to 1.1"
  reference: The changes between the regions, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.CriticalQuality
  vars: ["unitTests.x[4]", "unitTests.x[5]"]
  page: heat-transfer-correlations
- kind: code
  what: Heat flow with a given coefficient
  reference: Coefficient times area times temperature difference, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.Resistances.ConvectionMedia_Defaults
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: given-coefficients
- kind: code
  what: Wall temperature and heat flow without resistance
  reference: Heat balance, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.Resistances.Convection_GivenCoefficients
  vars: ["unitTests.x[8]", "unitTests.x[9]"]
  page: given-coefficients
not_covered: |
  - The laminar default with its inlet effect and the equation for rough walls inside these models.
  - `Nus`.
  - Measurements.
references:
- {key: VDI2010, text: "*VDI Heat Atlas*, 2nd edition, 2010, section G1."}
- {key: Nellis2009, text: "G. Nellis, S. Klein. *Heat Transfer*, 2009."}
- {key: Lienhard2024, text: "J. H. Lienhard IV, J. H. Lienhard V. *A Heat Transfer Textbook*, 6th edition, Phlogiston Press, 2024. [ahtt.mit.edu](https://ahtt.mit.edu)"}
---
## Choosing

| Case | Class |
| --- | --- |
| Liquid or gas in a tube; also with a Nusselt number of your own | `Nus_SinglePhase_2Region` |
| Fluid that boils or condenses in a tube | `Alphas_TwoPhase_5Region` |
| You know the heat transfer coefficient | `Alphas` |
| You know the Nusselt number | `Nus` |
| The resistance does not matter. This is the default | `Ideal` |

They are the choices of `HeatTransferCoeff` in [ConvectionMedia](../../../Resistances/Heat/ConvectionMedia.html) and `ConvectionMedia_singleNode`. A pipe model has its [own set](../../../../Fluid/ClosureRelations/HeatTransfer/Models/DistributedPipe_1D_MultiTransferSurface/Nus_SinglePhase_2Region.html), with other correlations.

## Equations

$$\dot Q = \alpha\, A\, (T_w - T_f), \qquad \alpha = Nu\, \frac{\lambda}{D}, \qquad Re = \frac{4\,|\dot m|}{\pi D\, \mu}$$

The formula for $Re$ is for a round tube; the models use the velocity and the flow area that you give. $\lambda$, $\mu$ and the Prandtl number $Pr$ are those at the **film temperature**, the mean of wall and fluid.

Laminar, at the distance $x$ from the start of heating or cooling, for a uniform wall temperature [VDI2010]:

$$Nu_{lam} = \left[3.66^3 + 0.7^3 + \left(1.077\left(Re\, Pr\, \frac{D}{x}\right)^{1/3} - 0.7\right)^3\right]^{1/3}$$

Turbulent, for smooth walls [VDI2010]:

$$Nu_{turb} = \frac{(\xi/8)\,Re\,Pr}{1 + 12.7\sqrt{\xi/8}\,(Pr^{2/3} - 1)} \left[1 + \frac{1}{3}\left(\frac{D}{x}\right)^{2/3}\right], \qquad \xi = (1.8\,\log_{10} Re - 1.5)^{-2}$$

From a roughness of 0.11 mm on, an [equation with the roughness](../Functions/SinglePhase/InternalFlow/Nu_Overall_Local_Developed_Circular.html#equations) takes its place [Nellis2009]. It has the same factor for the inlet, the bracket. Between $Re$ 2300 and 4000 a smooth curve joins laminar and turbulent.

`Alphas_TwoPhase_5Region` has the regions and changes of the [pipe model of the same name](../../../../Fluid/ClosureRelations/HeatTransfer/Models/DistributedPipe_1D_MultiTransferSurface/Alphas_TwoPhase_4Region.html#equations). Its liquid and vapor coefficients are the ones above. For wet steam, the vapor coefficient takes the Reynolds number of vapor at the velocity of the mixture. After dryout it has the same default, `alphas_PostCHF`.

{{figure entrance-nusselt | Local Nusselt number of `Nus_SinglePhase_2Region` along a tube of 20 mm. The figure uses the equations of the class.}}

## Assumptions and limits

| Quantity | Range | Outside |
| --- | --- | --- |
| Laminar equation | $Re$ up to 2300, $Pr$ 0.1 to 1000, round tube [VDI2010] | Between parallel plates the value far from the inlet is 7.54 [Lienhard2024]. Set `Nus_lam` |
| Turbulent equation, smooth wall | $Re$ 2300 to 10⁶, $Pr$ 0.1 to 1000 | Used without a warning. Not for liquid metals |
| Roughness | Two equations, divided at 0.09 to 0.11 mm | Below 0.09 mm the roughness has no effect. The equation for rough walls is for $Pr$ 0.5 to 2000 |

- **Film near saturation:** if the mean temperature lies on the other side of saturation than the fluid, the film stays liquid or vapor, like the fluid, 0.1 to 1.05 K from saturation. Close to the critical pressure this rule fades out, for water between about 215 and 219 bar, and the coefficient can jump there.
- **R134a** of the Modelica Standard Library has no state within 1 K of saturation. The film is then 1.001 K from saturation, on its own side. Another medium with such a range stops the run when the mean of wall and fluid temperature enters it.
- **Boiling:** `x_CHF`, the quality at dryout, is one value for all segments. By default it is the lowest that Kon'kov's equation gives for a heat flux `q_CHF` of 500 kW/m², at most 0.9; set `q_CHF` to the heat flux of your wall. The coefficient after dryout is made for water; for other fluids it is an estimate.

## Use

- **Give the state and the flow.** The heat ports carry only temperature and heat flow. Set `states`, `m_flows`, `dimensions`, `dlengths` and, for a channel that is not round, `crossAreas` and `surfaceAreas` in `ConvectionMedia`. The default flow is zero, the default dimension 1 m and the default state is at 1 bar. Give each state the temperature of its `port_b`, the fluid side: the heat flow follows from the ports.
- **Order of the segments:** segment 1 is at the inlet when the flow is positive. The distance $x$ is counted from the inlet to the middle of each segment, also for reversed flow. Each `ConvectionMedia_singleNode` starts at zero again, so use one `ConvectionMedia` for a continuous tube.
- **Your own correlation:** set `Nus_turb` and `Nus_lam` with `Res_film`, `Prs_film` and `xs`. For a correlation with properties of the bulk fluid use `Res` and `Prs`, and set `lambda` to `mediums.lambda`. The change from laminar to turbulent still follows `Res_film`.
- **`Alphas` and `Nus`:** set `alpha0`, which is zero by default, or `Nu0`, whose default 7.54 is for wide parallel plates. In `Nus`, the length must be the one that the Nusselt number was defined with. With `use_DefaultDimension = false` or `use_LambdaState = false`, also give the length or the conductivity; both are zero by default.
- **`Ideal`:** wall and fluid share one temperature, so its initial value can be prescribed only once.

## Example

Air at 1 bar and 300 K enters a tube of 20 mm with 4·10⁻⁴ kg/s. The wall is at 350 K. The first 0.4 m are divided into 4 segments, all with air at 300 K.

{{code surface-heat-transfer.mo}}

At a film temperature of 325 K the Reynolds number is 1289. The Nusselt number falls from 7.32 in the first segment to 4.42 in the fourth, and the heat flow from 3.22 to 1.94 W.
